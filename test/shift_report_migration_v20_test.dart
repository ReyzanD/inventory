import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/shift_report.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v19 database gains shift_reports.paymentBreakdown', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v20');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 19,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE shift_reports (
              id TEXT PRIMARY KEY,
              startedAt INTEGER NOT NULL,
              closedAt INTEGER NOT NULL,
              cashierName TEXT,
              storeName TEXT,
              transactionCount INTEGER NOT NULL DEFAULT 0,
              totalSales REAL NOT NULL DEFAULT 0,
              cashSales REAL NOT NULL DEFAULT 0,
              drawerExpenses REAL NOT NULL DEFAULT 0,
              openingCash REAL NOT NULL DEFAULT 0,
              expectedCash REAL NOT NULL DEFAULT 0,
              countedCash REAL NOT NULL DEFAULT 0,
              cogs REAL NOT NULL DEFAULT 0,
              grossProfit REAL NOT NULL DEFAULT 0
            )
          ''');
        },
      ),
    );
    await legacy.insert('shift_reports', {
      'id': 'shift_old',
      'startedAt': DateTime(2026, 12, 10, 8).millisecondsSinceEpoch,
      'closedAt': DateTime(2026, 12, 10, 17).millisecondsSinceEpoch,
      'cashierName': 'Sari',
      'storeName': 'Toko Sari',
      'transactionCount': 4,
      'totalSales': 400000.0,
      'cashSales': 250000.0,
      'drawerExpenses': 0.0,
      'openingCash': 100000.0,
      'expectedCash': 350000.0,
      'countedCash': 350000.0,
      'cogs': 150000.0,
      'grossProfit': 250000.0,
    });
    await legacy.close();

    // Membuka lewat service menjalankan onUpgrade 19 → 20.
    final service = LocalDatabaseService();
    final reportService = await service.shiftReportService;

    final reports = await reportService.getAllShiftReports();
    expect(reports, hasLength(1));
    expect(reports.single.cashierName, 'Sari');
    // Baris lama tidak punya rincian metode pembayaran.
    expect(reports.single.paymentBreakdown, isEmpty);
    expect(reports.single.hasPaymentBreakdown, isFalse);

    // Kolom baru bisa diisi dan dibaca kembali.
    await reportService.insertShiftReport(
      ShiftReport(
        id: 'shift_new',
        startedAt: DateTime(2026, 12, 12, 8),
        closedAt: DateTime(2026, 12, 12, 17),
        cashierName: 'Budi',
        storeName: 'Toko Sari',
        transactionCount: 2,
        totalSales: 150000,
        cashSales: 100000,
        drawerExpenses: 0,
        openingCash: 50000,
        expectedCash: 150000,
        countedCash: 150000,
        cogs: 50000,
        grossProfit: 100000,
        paymentBreakdown: const {'cash': 100000, 'transfer': 50000},
      ),
    );
    final reread = await reportService.getAllShiftReports();
    final saved = reread.firstWhere((report) => report.id == 'shift_new');

    expect(saved.paymentBreakdown, {'cash': 100000, 'transfer': 50000});
    expect(saved.hasPaymentBreakdown, isTrue);

    await (await service.database).close();
  });
}
