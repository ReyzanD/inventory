import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('database v14 mendapat tabel suppliers dan kolom supplierId', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v15');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    // Database lama: versi 14, belum ada tabel suppliers dan inventory belum
    // punya kolom supplierId.
    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 14,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE inventory (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              description TEXT,
              quantity REAL NOT NULL,
              unit TEXT NOT NULL,
              costPerUnit REAL NOT NULL,
              sellingPricePerUnit REAL NOT NULL,
              dateAdded INTEGER NOT NULL,
              category TEXT,
              lowStockThreshold REAL NOT NULL DEFAULT 5,
              expiryDate INTEGER
            )
          ''');
        },
      ),
    );
    await legacy.insert('inventory', {
      'id': 'item-1',
      'name': 'Gula',
      'description': 'Gula pasir',
      'quantity': 5.0,
      'unit': 'kg',
      'costPerUnit': 14000.0,
      'sellingPricePerUnit': 0.0,
      'dateAdded': DateTime(2026, 1, 2).millisecondsSinceEpoch,
      'category': 'Bahan Baku',
      'lowStockThreshold': 2.0,
    });
    await legacy.close();

    // Membuka lewat service menjalankan onUpgrade 14 → 15.
    final service = LocalDatabaseService();
    final items = await service.getAllInventoryItems();

    expect(items, hasLength(1));
    expect(items.single.name, 'Gula');
    expect(items.single.supplierId, isNull);

    // Item lama bisa dikaitkan ke supplier baru, artinya kolomnya ada.
    final supplierService = await service.supplierService;
    expect(await supplierService.getAllSuppliers(), isEmpty);

    final existing = items.single;
    await service.updateInventoryItem(
      InventoryItem(
        id: existing.id,
        name: existing.name,
        description: existing.description,
        quantity: existing.quantity,
        unit: existing.unit,
        costPerUnit: existing.costPerUnit,
        sellingPricePerUnit: existing.sellingPricePerUnit,
        dateAdded: existing.dateAdded,
        category: existing.category,
        lowStockThreshold: existing.lowStockThreshold,
        expiryDate: existing.expiryDate,
        supplierId: 'supplier-9',
      ),
    );
    final reread = await service.getInventoryItemById('item-1');

    expect(reread!.supplierId, 'supplier-9');
    expect(reread.quantity, 5.0);

    await (await service.database).close();
  });

  test('database v15 mendapat kolom supplierId dan paidFromDrawer', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v16');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 15,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE expenses (
              id TEXT PRIMARY KEY,
              description TEXT NOT NULL,
              amount REAL NOT NULL,
              category INTEGER NOT NULL,
              expenseDate INTEGER NOT NULL,
              notes TEXT,
              dateCreated INTEGER NOT NULL,
              inventoryItemId TEXT
            )
          ''');
        },
      ),
    );
    await legacy.insert('expenses', {
      'id': 'e1',
      'description': 'Pembelian Gula',
      'amount': 70000.0,
      'category': 3,
      'expenseDate': DateTime(2026, 2, 1).millisecondsSinceEpoch,
      'dateCreated': DateTime(2026, 2, 1, 9).millisecondsSinceEpoch,
      'inventoryItemId': 'item-1',
    });
    await legacy.close();

    final service = LocalDatabaseService();
    final expenseService = await service.expenseService;
    final expenses = await expenseService.getAllExpenses();

    expect(expenses, hasLength(1));
    // Baris lama tetap ada dan belum punya supplier.
    expect(expenses.single.supplierId, isNull);

    await expenseService.updateExpense(
      expenses.single.copyWith(supplierId: 'supplier-3'),
    );
    final reread = await expenseService.getAllExpenses();

    expect(reread.single.supplierId, 'supplier-3');
    expect(reread.single.amount, 70000.0);
    // Baris lama dianggap bukan pengeluaran tunai dari kasir.
    expect(reread.single.paidFromDrawer, isFalse);

    await expenseService.updateExpense(
      reread.single.copyWith(paidFromDrawer: true),
    );
    final drawer = await expenseService.getAllExpenses();

    expect(drawer.single.paidFromDrawer, isTrue);

    await (await service.database).close();
  });
}
