import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/pos_transaction_database_service.dart';
import 'package:inventory/services/store_handoff_service.dart';
import 'package:inventory/services/transaction_adjustment_service.dart';
import 'package:inventory/services/waste_service.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

PosTransaction _sale({String id = 'sale-1', DateTime? date}) {
  final items = [
    PosTransactionItem(
      productId: 'kopi',
      productName: 'Kopi Susu',
      quantity: 3,
      unitPrice: 20000,
      totalItemPrice: 60000,
      unitCogs: 8000,
    ),
    PosTransactionItem(
      productId: 'teh',
      productName: 'Teh Manis',
      quantity: 1,
      unitPrice: 10000,
      totalItemPrice: 10000,
      unitCogs: 3000,
    ),
  ];
  return PosTransaction(
    id: id,
    items: items,
    subtotal: 70000,
    tax: 0,
    discount: 0,
    total: 70000,
    transactionDate: date ?? DateTime(2026, 12, 10, 9),
  );
}

void main() {
  sqfliteFfiInit();

  late LocalDatabaseService database;
  late PosTransactionDatabaseService posService;
  late Directory dir;
  late List<({String productId, int quantity})> restored;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_void_refund');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    posService = await database.posTransactionService;
    restored = [];
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  TransactionAdjustmentService buildService() {
    return TransactionAdjustmentService(
      posService: posService,
      restoreStock: (item, quantity) async {
        restored.add((productId: item.productId, quantity: quantity));
      },
    );
  }

  test('void keeps the sale, restores stock once and zeroes revenue',
      () async {
    final sale = _sale();
    await posService.insertPosTransaction(sale);

    final result = await buildService().voidSale(
      sale,
      reason: 'Salah input',
      performedBy: 'Sari',
    );

    expect(result.transaction.isVoided, isTrue);
    expect(result.transaction.voidReason, 'Salah input');
    expect(result.transaction.voidBy, 'Sari');
    expect(result.transaction.netTotal, 0);
    expect(result.transaction.effectiveItems, isEmpty);
    expect(restored, hasLength(2));
    expect(restored.first.productId, 'kopi');
    expect(restored.first.quantity, 3);

    final stored = await posService.getPosTransactionById('sale-1');
    expect(stored, isNotNull);
    expect(stored!.isVoided, isTrue);
    expect(stored.voidReason, 'Salah input');
    expect(stored.items, hasLength(2)); // Item asli tetap ada.

    // Void kedua ditolak, jadi stok tidak dikembalikan dua kali.
    expect(
      () => buildService().voidSale(
        stored,
        reason: 'Lagi',
        performedBy: 'Sari',
      ),
      throwsStateError,
    );
  });

  test('partial refund restores only the returned quantity', () async {
    final sale = _sale();
    await posService.insertPosTransaction(sale);

    final result = await buildService().refundItems(
      sale,
      [
        const RefundLine(
          productId: 'kopi',
          productName: 'Kopi Susu',
          quantity: 2,
          amount: 40000,
        ),
      ],
      reason: 'Pembeli batal',
      performedBy: 'Sari',
    );

    expect(result.transaction.status, TransactionStatus.refunded);
    expect(result.transaction.refundAmount, 40000);
    expect(result.transaction.netTotal, 30000);
    expect(restored.single.quantity, 2);
    expect(restored.single.productId, 'kopi');

    final remaining = TransactionAdjustmentService.remainingQuantities(
      result.transaction,
    );
    expect(remaining['kopi|'], 1);
    expect(remaining['teh|'], 1);

    // Refund melebihi sisa ditolak.
    expect(
      () => buildService().refundItems(
        result.transaction,
        [
          const RefundLine(
            productId: 'kopi',
            productName: 'Kopi Susu',
            quantity: 5,
            amount: 100000,
          ),
        ],
        reason: 'Lagi',
        performedBy: 'Sari',
      ),
      throwsArgumentError,
    );
  });

  test('refund after day rollover keeps the original sale date', () async {
    final sale = _sale(date: DateTime(2026, 12, 1, 9));
    await posService.insertPosTransaction(sale);

    final result = await buildService().refundItems(
      sale,
      [
        const RefundLine(
          productId: 'teh',
          productName: 'Teh Manis',
          quantity: 1,
          amount: 10000,
        ),
      ],
      reason: 'Barang rusak',
      performedBy: 'Budi',
      now: DateTime(2026, 12, 5, 14),
    );

    expect(result.transaction.transactionDate, DateTime(2026, 12, 1, 9));
    expect(result.transaction.refundAt, DateTime(2026, 12, 5, 14));
    final stored = await posService.getPosTransactionById('sale-1');
    expect(stored!.transactionDate, DateTime(2026, 12, 1, 9));
    expect(stored.netTotal, 60000);
  });

  test('refund of every line ends as a void and blocks more refunds', () async {
    final sale = _sale();
    final result = await buildService().refundItems(
      sale,
      [
        const RefundLine(
          productId: 'kopi',
          productName: 'Kopi Susu',
          quantity: 3,
          amount: 60000,
        ),
        const RefundLine(
          productId: 'teh',
          productName: 'Teh Manis',
          quantity: 1,
          amount: 10000,
        ),
      ],
      reason: 'Batal semua',
      performedBy: 'Sari',
    );

    expect(result.transaction.isVoided, isTrue);
    expect(result.transaction.netTotal, 0);
    expect(
      () => buildService().refundItems(
        result.transaction,
        [
          const RefundLine(
            productId: 'kopi',
            productName: 'Kopi Susu',
            quantity: 1,
            amount: 20000,
          ),
        ],
        reason: 'Lagi',
        performedBy: 'Sari',
      ),
      throwsStateError,
    );
  });

  test('reports net out voids and refunds', () async {
    await posService.insertPosTransaction(_sale(id: 'sale-1'));
    final refunded = _sale(id: 'sale-2');
    await posService.insertPosTransaction(refunded);
    final voided = _sale(id: 'sale-3');
    await posService.insertPosTransaction(voided);

    await buildService().refundItems(
      refunded,
      [
        const RefundLine(
          productId: 'kopi',
          productName: 'Kopi Susu',
          quantity: 1,
          amount: 20000,
        ),
      ],
      reason: 'Batal satu',
      performedBy: 'Sari',
    );
    await buildService().voidSale(
      voided,
      reason: 'Salah input',
      performedBy: 'Sari',
    );

    final financial = FinancialService(
      posTransactionService: posService,
      expenseService: await database.expenseService,
      wasteLoader: () => WasteService().getAll(),
    );

    // 70.000 + 50.000 + 0
    expect(await financial.getTotalRevenue(), 120000);
    expect(await financial.getSoldUnitCount(), 7);
    final summary = await financial.getFinancialSummary();
    expect(summary['revenue'], 120000);
    expect(summary['transactionCount'], 2);
    expect(summary['waste'], 0);
  });

  test('shift file carries status and refunds, and old files still parse',
      () async {
    final handoff = StoreHandoffService();
    final sale = _sale();
    final result = await buildService().refundItems(
      sale,
      [
        const RefundLine(
          productId: 'kopi',
          productName: 'Kopi Susu',
          quantity: 1,
          amount: 20000,
        ),
      ],
      reason: 'Pembeli batal',
      performedBy: 'Sari',
    );

    final json = handoff.buildShiftJson(
      storeName: 'Kopi Senja',
      cashierName: 'Sari',
      shiftStartedAt: DateTime(2026, 12, 10, 8),
      transactions: [result.transaction],
    );
    final payload = handoff.tryParseShift(json)!;
    expect(payload.total, 50000);
    expect(payload.transactions.single.status, TransactionStatus.refunded);
    expect(payload.transactions.single.refundLines.single.quantity, 1);
    expect(payload.transactions.single.netTotal, 50000);

    // File lama tanpa status/refund tetap terbaca sebagai transaksi selesai.
    final legacy = handoff.buildShiftJson(
      storeName: 'Kopi Senja',
      cashierName: 'Sari',
      shiftStartedAt: null,
      transactions: [_sale(id: 'legacy')],
    );
    expect(handoff.tryParseShift(legacy)!.transactions.single.isVoided, isFalse);
  });
}
