import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/supplier_restock_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Supplier _supplier({String name = 'CV Sumber Gula'}) => Supplier(
  name: name,
  contactName: 'Pak Andi',
  email: 'andi@sumbergula.co.id',
  phone: '08123456789',
  address: 'Jl. Pasar Baru 12',
  city: 'Bandung',
  country: 'Indonesia',
  taxId: '',
);

InventoryItem _item({double quantity = 2, double cost = 12000}) =>
    InventoryItem(
      id: 'item-gula',
      name: 'Gula Pasir',
      description: 'Gula untuk kopi',
      quantity: quantity,
      unit: 'kg',
      costPerUnit: cost,
      dateAdded: DateTime(2026, 1, 1),
      category: 'Bahan Baku',
      lowStockThreshold: 3,
    );

void main() {
  sqfliteFfiInit();

  late LocalDatabaseService database;
  late Directory dir;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_supplier');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('supplier tersimpan, bisa diubah, dan bisa dihapus', () async {
    final supplier = _supplier();
    await database.insertSupplier(supplier);

    var stored = await database.getAllSuppliers();
    expect(stored, hasLength(1));
    expect(stored.single.name, 'CV Sumber Gula');
    expect(stored.single.phone, '08123456789');
    expect(stored.single.isActive, isTrue);

    await database.updateSupplier(
      supplier.copyWith(name: 'CV Sumber Gula Jaya', isActive: false),
    );
    stored = await database.getAllSuppliers();
    expect(stored.single.name, 'CV Sumber Gula Jaya');
    expect(stored.single.isActive, isFalse);

    await database.deleteSupplier(supplier.id);
    expect(await database.getAllSuppliers(), isEmpty);
  });

  test('restock menambah stok, memperbarui HPP, dan mengaitkan supplier',
      () async {
    final supplier = _supplier();
    await database.insertSupplier(supplier);
    await database.insertInventoryItem(_item());

    final result = await SupplierRestockService(database: database).restock(
      item: _item(),
      supplier: supplier,
      quantity: 10,
      unitCost: 15000,
    );

    expect(result.item.quantity, 12);
    expect(result.item.costPerUnit, 15000);
    expect(result.item.supplierId, supplier.id);

    final stored = await database.getInventoryItemById('item-gula');
    expect(stored!.quantity, 12);
    expect(stored.costPerUnit, 15000);
    expect(stored.supplierId, supplier.id);

    // Pengeluaran pembelian ikut tercatat dan menunjuk item inventori.
    final expenseService = await database.expenseService;
    final expenses = await expenseService.getAllExpenses();
    expect(expenses, hasLength(1));
    expect(expenses.single.amount, 150000);
    expect(expenses.single.inventoryItemId, 'item-gula');
    expect(expenses.single.description, contains('Gula Pasir'));
    expect(expenses.single.description, contains('CV Sumber Gula'));
    expect(result.expense?.id, expenses.single.id);

    // Jejak audit bertipe penambahan stok dengan alasan restock.
    final transactionService = await database.transactionService;
    final transactions = await transactionService
        .getTransactionsByItemId('item-gula');
    expect(transactions, hasLength(1));
    expect(transactions.single.quantity, 10);
    expect(transactions.single.reason, contains('Restock dari'));
  });

  test('restock tanpa centang pengeluaran tidak membuat baris expense',
      () async {
    final supplier = _supplier();
    await database.insertSupplier(supplier);
    await database.insertInventoryItem(_item());

    final result = await SupplierRestockService(database: database).restock(
      item: _item(),
      supplier: supplier,
      quantity: 3,
      unitCost: 13000,
      recordExpense: false,
    );

    expect(result.expense, isNull);
    final expenseService = await database.expenseService;
    expect(await expenseService.getAllExpenses(), isEmpty);
  });

  test('menghapus supplier melepas kaitan item tanpa menghapus stok',
      () async {
    final supplier = _supplier();
    await database.insertSupplier(supplier);
    await database.insertInventoryItem(_item());

    await SupplierRestockService(database: database).restock(
      item: _item(),
      supplier: supplier,
      quantity: 1,
      unitCost: 12000,
      recordExpense: false,
    );

    await database.deleteSupplier(supplier.id);

    final stored = await database.getInventoryItemById('item-gula');
    expect(stored, isNotNull);
    expect(stored!.supplierId, isNull);
    expect(stored.quantity, 3);
  });

  test('jumlah restock nol ditolak', () async {
    final supplier = _supplier();
    await database.insertSupplier(supplier);
    await database.insertInventoryItem(_item());

    expect(
      () => SupplierRestockService(database: database).restock(
        item: _item(),
        supplier: supplier,
        quantity: 0,
        unitCost: 12000,
      ),
      throwsArgumentError,
    );
  });
}
