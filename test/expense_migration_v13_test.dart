import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v12 database is upgraded and gains expenses.inventoryItemId', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    // Database lama: versi 12, tabel expenses belum punya inventoryItemId.
    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 12,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE expenses (
              id TEXT PRIMARY KEY,
              description TEXT NOT NULL,
              amount REAL NOT NULL,
              category INTEGER NOT NULL,
              expenseDate INTEGER NOT NULL,
              notes TEXT,
              dateCreated INTEGER NOT NULL
            )
          ''');
        },
      ),
    );
    await legacy.insert('expenses', {
      'id': 'e1',
      'description': 'Pembelian Inventori: Gula',
      'amount': 50000.0,
      'category': 3, // ExpenseCategory.supplies
      'expenseDate': DateTime(2026, 1, 2).millisecondsSinceEpoch,
      'notes': 'Pembelian awal: 5 kg',
      'dateCreated': DateTime(2026, 1, 2, 10).millisecondsSinceEpoch,
    });
    await legacy.close();

    // Membuka lewat service menjalankan onUpgrade 12 → 13.
    final service = LocalDatabaseService();
    final expenseService = await service.expenseService;
    final upgraded = await expenseService.getAllExpenses();

    expect(upgraded, hasLength(1));
    expect(upgraded.single.description, 'Pembelian Inventori: Gula');
    // Baris lama tetap utuh dan belum punya kaitan eksplisit.
    expect(upgraded.single.inventoryItemId, isNull);

    // Kolom baru benar-benar ada dan bisa diisi.
    await expenseService.updateExpense(
      upgraded.single.copyWith(inventoryItemId: 'item-7'),
    );
    final reread = await expenseService.getAllExpenses();

    expect(reread.single.inventoryItemId, 'item-7');
    expect(reread.single.amount, 50000.0);

    await (await service.database).close();
  });
}
