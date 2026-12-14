import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/product_database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late ProductDatabaseService service;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        sellingPrice REAL NOT NULL,
        dateCreated INTEGER NOT NULL,
        category TEXT,
        barcode TEXT,
        archivedAt INTEGER,
        photoPath TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE product_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE product_variants (
        id TEXT PRIMARY KEY,
        productId TEXT NOT NULL,
        name TEXT NOT NULL,
        priceModifier REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE product_variant_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        variantId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE product_addons (
        id TEXT PRIMARY KEY,
        productId TEXT NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE product_addon_components (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        addonId TEXT NOT NULL,
        inventoryItemId TEXT NOT NULL,
        quantityNeeded REAL NOT NULL,
        unit TEXT NOT NULL
      )
    ''');
    service = ProductDatabaseService(db);
  });

  tearDown(() async => db.close());

  Product product() => Product(
    id: 'p1',
    name: 'Kopi Susu',
    description: '',
    sellingPrice: 18000,
    components: [
      ProductComponent(
        inventoryItemId: 'kopi',
        quantityNeeded: 0.02,
        unit: 'kg',
      ),
    ],
    dateCreated: DateTime(2026, 1, 1),
    category: 'Minuman',
    photoPath: '/photos/p1.jpg',
  );

  test('archivedAt survives a write/read cycle', () async {
    await service.insertProduct(product());

    var loaded = await service.getAllProducts();
    expect(loaded.single.isArchived, isFalse);

    await service.setProductArchived('p1', DateTime(2026, 12, 8, 10, 30));
    loaded = await service.getAllProducts();
    expect(loaded.single.isArchived, isTrue);
    expect(loaded.single.archivedAt, DateTime(2026, 12, 8, 10, 30));
    // The recipe is untouched by archiving.
    expect(loaded.single.components.single.inventoryItemId, 'kopi');

    await service.setProductArchived('p1', null);
    loaded = await service.getAllProducts();
    expect(loaded.single.isArchived, isFalse);
    expect(loaded.single.components, hasLength(1));
    // Foto ikut tersimpan dan tidak berubah karena arsip.
    expect(loaded.single.photoPath, '/photos/p1.jpg');
  });
}
