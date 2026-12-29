import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database versi 27 harus naik ke 28 dengan kolom orderNumber tanpa
/// menghilangkan transaksi lama; transaksi lama memakai nomor cadangan.
void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v27 database gains pos_transactions.orderNumber', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v28');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 27,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE pos_transactions (
              id TEXT PRIMARY KEY,
              subtotal REAL NOT NULL,
              tax REAL NOT NULL,
              discount REAL NOT NULL,
              total REAL NOT NULL,
              paymentMethod INTEGER NOT NULL DEFAULT 0,
              transactionDate INTEGER NOT NULL,
              status TEXT NOT NULL DEFAULT 'completed',
              voidReason TEXT,
              voidAt INTEGER,
              voidBy TEXT,
              refundLines TEXT,
              refundReason TEXT,
              refundAt INTEGER,
              refundBy TEXT,
              refundAmount REAL NOT NULL DEFAULT 0,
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
              variantId TEXT,
              variantName TEXT,
              addonIds TEXT,
              addonNames TEXT,
              unitCogs REAL
            )
          ''');
        },
      ),
    );

    final legacyDate = DateTime(2026, 12, 1, 9);
    await legacy.insert('pos_transactions', {
      'id': '991122',
      'subtotal': 20000.0,
      'tax': 0.0,
      'discount': 0.0,
      'total': 20000.0,
      'paymentMethod': 0,
      'transactionDate': legacyDate.millisecondsSinceEpoch,
      'status': TransactionStatus.completed.name,
      'refundAmount': 0.0,
    });
    await legacy.insert('pos_transaction_items', {
      'transactionId': '991122',
      'productId': 'kopi',
      'productName': 'Kopi Susu',
      'quantity': 1,
      'unitPrice': 20000.0,
      'totalItemPrice': 20000.0,
    });
    await legacy.close();

    final service = LocalDatabaseService();
    final posService = await service.posTransactionService;

    final legacySale = await posService.getPosTransactionById('991122');
    expect(legacySale, isNotNull);
    expect(legacySale!.items, hasLength(1));
    expect(legacySale.orderNumber, isNull);
    expect(legacySale.receiptNumber, '#991122');

    await posService.insertPosTransaction(
      PosTransaction(
        id: 'new-1',
        orderNumber: 1,
        items: const [],
        subtotal: 15000,
        tax: 0,
        discount: 0,
        total: 15000,
        transactionDate: DateTime(2026, 12, 24, 9),
      ),
    );
    final saved = await posService.getPosTransactionById('new-1');
    expect(saved!.orderNumber, 1);
    expect(
      await posService.nextOrderNumberForDate(DateTime(2026, 12, 24, 10)),
      2,
    );

    await (await service.database).close();
  });
}
