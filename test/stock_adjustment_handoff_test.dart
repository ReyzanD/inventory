import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/models/stock_adjustment.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/stock_adjustment_service.dart';
import 'package:inventory/services/store_handoff_service.dart';
import 'package:inventory/services/supplier_restock_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

InventoryItem _item({double quantity = 5}) => InventoryItem(
  id: 'item-gula',
  name: 'Gula Pasir',
  description: 'Gula untuk kopi',
  quantity: quantity,
  unit: 'kg',
  costPerUnit: 12000,
  dateAdded: DateTime(2026, 1, 1),
  category: 'Bahan Baku',
  lowStockThreshold: 2,
);

void main() {
  sqfliteFfiInit();

  final handoff = StoreHandoffService();
  late LocalDatabaseService database;
  late Directory dir;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_handoff');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('perubahan stok pemilik diterapkan sekali saat impor berulang',
      () async {
    await database.insertInventoryItem(_item(quantity: 5));

    final events = [
      StockAdjustment(
        id: 'adj-1',
        inventoryItemId: 'item-gula',
        quantityDelta: 10,
        reason: 'Restock dari CV Sumber Gula',
        createdAt: DateTime(2026, 3, 1),
      ),
    ];
    final json = handoff.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: [_item(quantity: 15)],
      products: const [],
      stockAdjustments: events,
    );

    final first = await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect(first.stockAdjustmentsApplied, 1);
    expect(first.stockAdjustmentsSkipped, 0);
    expect((await database.getInventoryItemById('item-gula'))!.quantity, 15);

    // Impor kedua tidak boleh menambah stok lagi.
    final second = await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect(second.stockAdjustmentsApplied, 0);
    expect(second.stockAdjustmentsSkipped, 1);
    expect((await database.getInventoryItemById('item-gula'))!.quantity, 15);
  });

  test('file data toko format lama tetap bisa diimpor', () async {
    await database.insertInventoryItem(_item(quantity: 5));

    final oldFormat = jsonEncode({
      'type': StoreHandoffService.catalogType,
      'version': 1,
      'storeName': 'Kopi Senja',
      'exportedAt': DateTime(2026, 2, 1).millisecondsSinceEpoch,
      'inventoryItems': [_item(quantity: 20).toMap()],
      'products': const <Map<String, dynamic>>[],
    });

    final payload = handoff.tryParseCatalog(oldFormat);
    expect(payload, isNotNull);
    expect(payload!.stockAdjustments, isEmpty);

    final result = await handoff.importCatalog(payload);
    expect(result.stockAdjustmentsApplied, 0);
    // Stok kasir tetap, tidak ditimpa angka katalog.
    expect((await database.getInventoryItemById('item-gula'))!.quantity, 5);
  });

  test('restock lalu penjualan lalu impor ulang tetap benar', () async {
    await database.insertInventoryItem(_item(quantity: 5));

    final events = [
      StockAdjustment(
        id: 'adj-2',
        inventoryItemId: 'item-gula',
        quantityDelta: 10,
        reason: 'Restock dari CV Sumber Gula',
        createdAt: DateTime(2026, 3, 2),
      ),
    ];
    final json = handoff.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: [_item(quantity: 15)],
      products: const [],
      stockAdjustments: events,
    );

    await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect((await database.getInventoryItemById('item-gula'))!.quantity, 15);

    // Kasir menjual sebagian stok.
    await database.updateInventoryItem(_item(quantity: 12));

    // File yang sama diimpor lagi; penjualan tidak boleh dibatalkan.
    await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect((await database.getInventoryItemById('item-gula'))!.quantity, 12);
  });

  test('perubahan harga di tengah shift ikut ke kasir dan impor ulang aman',
      () async {
    final product = Product(
      id: 'product-kopi',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 18000,
      components: const [],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    await database.insertProduct(product);

    final raised = Product(
      id: 'product-kopi',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 20000,
      components: const [],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    final json = handoff.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: const [],
      products: [raised],
    );

    await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect((await database.getProductById('product-kopi'))!.sellingPrice, 20000);

    // Impor ulang file yang sama tidak mengubah apa pun.
    await handoff.importCatalog(handoff.tryParseCatalog(json)!);
    expect((await database.getProductById('product-kopi'))!.sellingPrice, 20000);
  });

  test('produk yang diarsipkan pemilik ikut terarsip di kasir', () async {
    final product = Product(
      id: 'product-teh',
      name: 'Teh Manis',
      description: '',
      sellingPrice: 10000,
      components: const [],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    await database.insertProduct(product);

    final archived = product.withArchivedAt(DateTime(2026, 12, 1));
    final json = handoff.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: const [],
      products: [archived],
    );
    await handoff.importCatalog(handoff.tryParseCatalog(json)!);

    expect((await database.getProductById('product-teh'))!.isArchived, isTrue);
  });

  test('restock supplier mencatat peristiwa stok yang menunggu dikirim',
      () async {
    await database.insertInventoryItem(_item(quantity: 2));
    final supplier = Supplier(
      name: 'CV Sumber Gula',
      contactName: '',
      email: '',
      phone: '',
      address: '',
      city: '',
      country: '',
      taxId: '',
    );

    await SupplierRestockService(database: database).restock(
      item: _item(quantity: 2),
      supplier: supplier,
      quantity: 5,
      unitCost: 12000,
      recordExpense: false,
    );

    final pending = await StockAdjustmentService(database: database).getPending();
    expect(pending, hasLength(1));
    expect(pending.single.inventoryItemId, 'item-gula');
    expect(pending.single.quantityDelta, 5);
    expect(pending.single.reason, contains('CV Sumber Gula'));
  });
}
