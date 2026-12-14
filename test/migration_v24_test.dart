import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v21 database gains void/refund columns and the waste table',
      () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v24');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 21,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE pos_transactions (
              id TEXT PRIMARY KEY,
              subtotal REAL NOT NULL,
              tax REAL NOT NULL,
              discount REAL NOT NULL,
              total REAL NOT NULL,
              transactionDate INTEGER NOT NULL,
              paymentMethod INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE pos_transaction_items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              transactionId TEXT NOT NULL,
              productId TEXT NOT NULL,
              productName TEXT NOT NULL,
              quantity INTEGER NOT NULL,
              unitPrice REAL NOT NULL,
              totalItemPrice REAL NOT NULL,
              unitCogs REAL
            )
          ''');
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
              grossProfit REAL NOT NULL DEFAULT 0,
              paymentBreakdown TEXT
            )
          ''');
        },
      ),
    );
    await legacy.insert('pos_transactions', {
      'id': 'old-sale',
      'subtotal': 20000.0,
      'tax': 0.0,
      'discount': 0.0,
      'total': 20000.0,
      'transactionDate': DateTime(2026, 11, 1).millisecondsSinceEpoch,
      'paymentMethod': 0,
    });
    await legacy.insert('shift_reports', {
      'id': 'shift_old',
      'startedAt': DateTime(2026, 11, 1, 8).millisecondsSinceEpoch,
      'closedAt': DateTime(2026, 11, 1, 17).millisecondsSinceEpoch,
      'transactionCount': 1,
      'totalSales': 20000.0,
      'cashSales': 20000.0,
      'drawerExpenses': 0.0,
      'openingCash': 0.0,
      'expectedCash': 20000.0,
      'countedCash': 20000.0,
      'cogs': 5000.0,
      'grossProfit': 15000.0,
    });
    await legacy.close();

    final service = LocalDatabaseService();
    final posService = await service.posTransactionService;

    // Baris lama otomatis dianggap transaksi selesai.
    final old = await posService.getPosTransactionById('old-sale');
    expect(old, isNotNull);
    expect(old!.status, TransactionStatus.completed);
    expect(old.refundAmount, 0);
    expect(old.netTotal, 20000);

    // Kolom baru bisa diisi.
    await posService.updateTransactionStatus(
      old.copyWith(
        status: TransactionStatus.voided,
        voidReason: 'Salah input',
        voidAt: DateTime(2026, 11, 2),
        voidBy: 'Pemilik',
      ),
    );
    final reread = await posService.getPosTransactionById('old-sale');
    expect(reread!.isVoided, isTrue);
    expect(reread.voidReason, 'Salah input');

    // Tabel limbah tersedia dan rekap shift punya kolom wasteTotal.
    final reports = await (await service.shiftReportService)
        .getAllShiftReports();
    expect(reports.single.wasteTotal, 0);

    final db = await service.database;
    final wasteTable = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='waste_events'",
    );
    expect(wasteTable, hasLength(1));

    await db.close();
  });
}
