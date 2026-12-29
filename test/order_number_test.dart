import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

PosTransaction sale({
  required String id,
  required DateTime date,
  int? orderNumber,
}) {
  return PosTransaction(
    id: id,
    orderNumber: orderNumber,
    items: [
      PosTransactionItem(
        productId: 'kopi',
        productName: 'Kopi Susu',
        quantity: 1,
        unitPrice: 20000,
        totalItemPrice: 20000,
      ),
    ],
    subtotal: 20000,
    tax: 0,
    discount: 0,
    total: 20000,
    transactionDate: date,
  );
}

void main() {
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_order_number');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('daily order numbers increment per local day and persist', () async {
    final posService = await database.posTransactionService;
    final morning = DateTime(2026, 12, 24, 9, 15);

    expect(await posService.nextOrderNumberForDate(morning), 1);

    await posService.insertPosTransaction(
      sale(id: 'sale-1', date: morning, orderNumber: 1),
    );
    expect(await posService.nextOrderNumberForDate(morning), 2);

    await posService.insertPosTransaction(
      sale(id: 'sale-2', date: DateTime(2026, 12, 24, 10), orderNumber: 2),
    );
    expect(await posService.nextOrderNumberForDate(morning), 3);
    expect(
      await posService.nextOrderNumberForDate(DateTime(2026, 12, 25, 8)),
      1,
    );
    expect(
      await posService.nextOrderNumberForDate(DateTime(2026, 12, 23, 23, 59)),
      1,
    );

    final loaded = await posService.getPosTransactionById('sale-2');
    expect(loaded!.orderNumber, 2);
    expect(loaded.receiptNumber, '#002');
  });

  test('order number survives shift handoff maps', () {
    final original = sale(
      id: 'sale-9',
      date: DateTime(2026, 12, 24, 9),
      orderNumber: 12,
    );
    final copy = PosTransaction.fromHandoffMap(original.toHandoffMap());

    expect(copy.orderNumber, 12);
    expect(copy.receiptNumber, '#012');
  });

  test('legacy transaction without order number gets a short fallback', () {
    final legacy = sale(id: 'old-tr-991122', date: DateTime(2026, 12, 1));

    expect(legacy.orderNumber, isNull);
    expect(legacy.receiptNumber, '#991122');
  });

  test('editing totals keeps the assigned order number', () {
    final original = sale(
      id: 'sale-10',
      date: DateTime(2026, 12, 24, 9),
      orderNumber: 10,
    );
    final edited = original.copyWith(total: 25000);

    expect(edited.orderNumber, 10);
    expect(edited.receiptNumber, '#010');
  });
}
