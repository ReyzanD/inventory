import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/cost_history_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database versi 24 (sudah punya void/refund dan limbah) harus naik ke 25
/// tanpa kehilangan data, dan tabel riwayat harga beli harus langsung bisa
/// dipakai.
void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v24 database gains the ingredient price history table', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v25');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 24,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE pos_transactions (
              id TEXT PRIMARY KEY,
              subtotal REAL NOT NULL,
              tax REAL NOT NULL,
              discount REAL NOT NULL,
              total REAL NOT NULL,
              transactionDate INTEGER NOT NULL,
              paymentMethod INTEGER NOT NULL DEFAULT 0,
              status TEXT NOT NULL DEFAULT 'completed',
              voidReason TEXT,
              voidAt INTEGER,
              voidBy TEXT,
              refundAmount REAL NOT NULL DEFAULT 0,
              refundReason TEXT,
              refundAt INTEGER,
              refundBy TEXT,
              refundLines TEXT,
              paymentReference TEXT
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
              paymentBreakdown TEXT,
              wasteTotal REAL NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE waste_events (
              id TEXT PRIMARY KEY,
              inventoryItemId TEXT NOT NULL,
              itemName TEXT NOT NULL,
              quantity REAL NOT NULL,
              unitCost REAL NOT NULL,
              totalCost REAL NOT NULL,
              reason TEXT NOT NULL,
              note TEXT,
              recordedBy TEXT,
              createdAt INTEGER NOT NULL,
              appliedAt INTEGER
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
      'transactionDate': DateTime(2026, 12, 1).millisecondsSinceEpoch,
      'paymentMethod': 0,
    });
    await legacy.close();

    final service = LocalDatabaseService();
    final posService = await service.posTransactionService;

    // Data lama masih utuh setelah migrasi.
    final old = await posService.getPosTransactionById('old-sale');
    expect(old, isNotNull);
    expect(old!.status, TransactionStatus.completed);

    // Tabel baru ada dan bisa menampung titik harga.
    final history = CostHistoryService(database: service);
    await history.record(
      inventoryItemId: 'item-1',
      unitCost: 12000,
      quantity: 5,
      purchasedAt: DateTime(2026, 12, 2),
    );
    await history.record(
      inventoryItemId: 'item-1',
      unitCost: 15000,
      quantity: 5,
      purchasedAt: DateTime(2026, 12, 3),
    );

    final points = await history.historyFor('item-1');
    expect(points, hasLength(2));
    expect(points.first.unitCost, 15000);
    expect(await history.lastChangePercent('item-1'), closeTo(25, 0.001));

    final db = await service.database;
    final table = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' "
      "AND name='ingredient_price_history'",
    );
    expect(table, hasLength(1));

    await db.close();
  });
}
