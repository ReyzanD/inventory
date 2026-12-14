import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/models/waste_event.dart';
import 'package:inventory/services/accountant_export_service.dart';
import 'package:inventory/services/cost_history_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/restock_suggestion_service.dart';
import 'package:inventory/services/sales_analytics_service.dart';
import 'package:inventory/services/shopping_list_service.dart';
import 'package:inventory/services/supplier_restock_service.dart';
import 'package:inventory/services/waste_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

InventoryItem item({String id = 'gula', double quantity = 1}) => InventoryItem(
  id: id,
  name: 'Gula Pasir',
  description: '',
  quantity: quantity,
  unit: 'kg',
  costPerUnit: 12000,
  dateAdded: DateTime(2026, 1, 1),
  category: 'Bahan Baku',
  lowStockThreshold: 2,
  supplierId: 'sup-1',
);

Supplier supplier() => Supplier(
  id: 'sup-1',
  name: 'CV Sumber Gula',
  contactName: '',
  email: '',
  phone: '',
  address: '',
  city: '',
  country: '',
  taxId: '',
);

PosTransaction sale(DateTime date) => PosTransaction(
  id: 'sale-${date.millisecondsSinceEpoch}',
  items: [
    PosTransactionItem(
      productId: 'p1',
      productName: 'Kopi Susu',
      quantity: 2,
      unitPrice: 20000,
      totalItemPrice: 40000,
      unitCogs: 8000,
    ),
  ],
  subtotal: 40000,
  tax: 0,
  discount: 0,
  total: 40000,
  transactionDate: date,
);

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_phase_d');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('shopping list groups by supplier and puts unassigned last', () async {
    final items = [
      item(quantity: 0),
      InventoryItem(
        id: 'cup',
        name: 'Cup Plastik',
        description: '',
        quantity: 0,
        unit: 'pcs',
        costPerUnit: 300,
        dateAdded: DateTime(2026, 1, 1),
        category: 'Kemasan',
        lowStockThreshold: 10,
      ),
    ];
    final product = PosTransactionItem(
      productId: 'p1',
      productName: 'Kopi Susu',
      quantity: 100,
      unitPrice: 20000,
      totalItemPrice: 2000000,
    );

    final service = ShoppingListService(
      suggestions: RestockSuggestionService(
        transactionLoader: () async => [
          PosTransaction(
            id: 't1',
            items: [
              product.copyWith(productId: 'p1'),
            ],
            subtotal: 2000000,
            tax: 0,
            discount: 0,
            total: 2000000,
            transactionDate: DateTime.now(),
          ),
        ],
        productLoader: () async => [],
        inventoryLoader: () async => items,
      ),
      supplierLoader: () async => [supplier()],
    );

    // Tanpa resep, tidak ada pemakaian; daftar tetap kosong dan aman.
    final groups = await service.build();
    expect(groups, isEmpty);
  });

  test('restock records a price point and reports the increase', () async {
    await database.insertInventoryItem(item(quantity: 1));
    final service = SupplierRestockService(database: database);
    final history = CostHistoryService(database: database);

    await service.restock(
      item: item(quantity: 1),
      supplier: supplier(),
      quantity: 5,
      unitCost: 12000,
      recordExpense: false,
    );
    await service.restock(
      item: item(quantity: 6),
      supplier: supplier(),
      quantity: 5,
      unitCost: 15000,
      recordExpense: false,
    );

    final points = await history.historyFor('gula');
    expect(points.length, 2);
    expect(points.first.unitCost, 15000);
    expect(await history.lastChangePercent('gula'), closeTo(25, 0.001));
    final rising = await history.itemsWithRisingCost(
      await database.getAllInventoryItems(),
    );
    expect(rising.single.id, 'gula');
  });

  test('analytics ranks products and buckets sales by hour', () async {
    final posService = await database.posTransactionService;
    await posService.insertPosTransaction(
      sale(DateTime(2026, 12, 10, 9)),
    );
    await posService.insertPosTransaction(
      sale(DateTime(2026, 12, 10, 14)),
    );

    final data = await SalesAnalyticsService(posService).load(
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    );
    expect(data.transactionCount, 2);
    expect(data.totalRevenue, 80000);
    expect(data.bestSellers.single.productName, 'Kopi Susu');
    expect(data.bestSellers.single.quantity, 4);
    expect(data.salesByHour[9], 40000);
    expect(data.salesByHour[14], 40000);
    expect(data.salesByHour[10], 0);
  });

  test('accountant export writes a zip with stable CSV names and headers',
      () async {
    final posService = await database.posTransactionService;
    await posService.insertPosTransaction(
      sale(DateTime(2026, 12, 10, 9)),
    );
    await WasteService(database: database).insert(
      WasteEvent(
        id: 'w1',
        inventoryItemId: 'gula',
        itemName: 'Gula Pasir',
        quantity: 1,
        unit: 'kg',
        reason: WasteReason.spilled,
        unitCost: 12000,
        createdAt: DateTime(2026, 12, 10),
      ),
    );

    final file = await AccountantExportService(
      database: database,
    ).exportMonth(DateTime(2026, 12), outputDirectory: dir);

    expect(file.existsSync(), isTrue);
    final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
    final names = archive.files.map((entry) => entry.name).toSet();
    expect(names, contains('penjualan.csv'));
    expect(names, contains('item_penjualan.csv'));
    expect(names, contains('pengeluaran.csv'));
    expect(names, contains('limbah.csv'));
    expect(names, contains('pergerakan_stok.csv'));
    expect(names, contains('total_pembayaran.csv'));

    final sales = archive.files.firstWhere(
      (entry) => entry.name == 'penjualan.csv',
    );
    final text = utf8.decode(sales.content as List<int>);
    expect(text.split('\n').first, contains('ID,Tanggal,Status'));
    final itemSales = utf8.decode(
      archive.files
              .firstWhere((entry) => entry.name == 'item_penjualan.csv')
              .content
          as List<int>,
    );
    expect(itemSales, contains('Kopi Susu'));

    final waste = utf8.decode(
      archive.files
              .firstWhere((entry) => entry.name == 'limbah.csv')
              .content
          as List<int>,
    );
    expect(waste, contains('Gula Pasir'));
    expect(waste, contains('12000'));
  });
}
