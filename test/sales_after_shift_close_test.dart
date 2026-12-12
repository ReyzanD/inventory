import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/shift_report.dart';
import 'package:inventory/services/expense_database_service.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/pos_transaction_database_service.dart';
import 'package:inventory/services/shift_report_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;
  late PosTransactionDatabaseService posService;
  late ExpenseDatabaseService expenseService;
  late ShiftReportService shiftReportService;
  late FinancialService financialService;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_sales_after_close');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    final db = await database.database;
    posService = PosTransactionDatabaseService(db);
    expenseService = ExpenseDatabaseService(db);
    shiftReportService = ShiftReportService(db);
    financialService = FinancialService(
      posTransactionService: posService,
      expenseService: expenseService,
    );
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('penjualan tetap terhitung di laporan keuangan setelah shift ditutup', () async {
    final shiftStart = DateTime(2026, 12, 12, 8, 0);
    final saleTime = DateTime(2026, 12, 12, 10, 30);
    final shiftEnd = DateTime(2026, 12, 12, 16, 0);

    final firstSale = PosTransaction(
      id: 'tx-shift-1',
      items: [
        PosTransactionItem(
          productId: 'p1',
          productName: 'Kopi Susu',
          quantity: 2,
          unitPrice: 25000,
          totalItemPrice: 50000,
          unitCogs: 10000,
        ),
      ],
      subtotal: 50000,
      tax: 0,
      discount: 0,
      total: 50000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: saleTime,
    );
    await posService.insertPosTransaction(firstSale);

    // Tutup shift pertama dan simpan rekap shift.
    await shiftReportService.insertShiftReport(
      ShiftReport(
        id: 'shift-1',
        startedAt: shiftStart,
        closedAt: shiftEnd,
        cashierName: 'Kasir A',
        storeName: 'Toko Test',
        transactionCount: 1,
        totalSales: 50000,
        cashSales: 50000,
        drawerExpenses: 0,
        openingCash: 100000,
        expectedCash: 150000,
        countedCash: 150000,
        cogs: 20000,
        grossProfit: 30000,
        paymentBreakdown: {'cash': 50000},
      ),
    );

    final dayStart = DateTime(2026, 12, 12, 0, 0);
    final dayEnd = DateTime(2026, 12, 12, 23, 59, 59, 999);

    final summaryAfterClose = await financialService.getFinancialSummary(
      startDate: dayStart,
      endDate: dayEnd,
    );
    expect(summaryAfterClose['revenue'], 50000.0);
    expect(summaryAfterClose['transactionCount'], 1);
    expect(
      (summaryAfterClose['revenueByPaymentMethod']
          as Map<PaymentMethod, double>)[PaymentMethod.cash],
      50000.0,
    );

    // Penjualan di shift berikutnya juga tetap terakumulasi bersama shift lalu.
    final secondSale = PosTransaction(
      id: 'tx-shift-2',
      items: [
        PosTransactionItem(
          productId: 'manual_123',
          productName: 'Jasa Bungkus Kustom',
          quantity: 1,
          unitPrice: 15000,
          totalItemPrice: 15000,
          unitCogs: 0,
        ),
      ],
      subtotal: 15000,
      tax: 0,
      discount: 0,
      total: 15000,
      paymentMethod: PaymentMethod.eWallet,
      transactionDate: DateTime(2026, 12, 12, 18, 0),
    );
    await posService.insertPosTransaction(secondSale);

    final summaryAfterSecondShift = await financialService.getFinancialSummary(
      startDate: dayStart,
      endDate: dayEnd,
    );
    expect(summaryAfterSecondShift['revenue'], 65000.0);
    expect(summaryAfterSecondShift['transactionCount'], 2);
    final byMethod =
        summaryAfterSecondShift['revenueByPaymentMethod']
            as Map<PaymentMethod, double>;
    expect(byMethod[PaymentMethod.cash], 50000.0);
    expect(byMethod[PaymentMethod.eWallet], 15000.0);

    final allReports = await shiftReportService.getAllShiftReports();
    expect(allReports.length, 1);
    expect(allReports.first.totalSales, 50000.0);
  });
}
