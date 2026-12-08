import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/analytics_service.dart';
import 'package:inventory/services/cache_service.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/utils/filter_helper.dart';
import 'package:inventory/widgets/product_components_widget.dart';

class _InMemoryInventoryService implements IInventoryService {
  final List<InventoryItem> items;

  _InMemoryInventoryService(this.items);

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => List.of(items);

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  @override
  Future<void> addInventoryItem(InventoryItem item) async => items.add(item);

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {
    items.removeWhere((i) => i.id == id);
  }

  @override
  Future<List<Product>> getAllProducts() async => const [];

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}
}

InventoryItem _makeItem(String id, String name, double qty, double cost) {
  return InventoryItem(
    id: id,
    name: name,
    description: '',
    quantity: qty,
    unit: 'kg',
    costPerUnit: cost,
    sellingPricePerUnit: cost * 1.5,
    dateAdded: DateTime(2026, 3, 1),
    category: 'General',
  );
}

void main() {
  test('CacheService.invalidateInventoryItem removes item from list cache', () {
    final cache = CacheService();
    cache.clearAll();

    final a = _makeItem('a', 'Gula', 10, 10000);
    final b = _makeItem('b', 'Kopi', 5, 20000);
    cache.cacheInventoryList([a, b]);

    expect(cache.getCachedInventoryList()?.length, 2);

    cache.invalidateInventoryItem('a');

    final remaining = cache.getCachedInventoryList();
    expect(remaining, isNotNull);
    expect(remaining!.map((e) => e.id), ['b']);
    expect(cache.getInventoryItem('a'), isNull);
  });

  testWidgets(
    'Deleting an inventory item removes it from ProductComponentsWidget and reduces Dashboard totalInventoryValue',
    (tester) async {
      CacheService().clearAll();
      final service = _InMemoryInventoryService([
        _makeItem('id-1', 'Bahan Dihapus', 10, 15000), // 150.000
        _makeItem('id-2', 'Bahan Tetap', 5, 20000), // 100.000
      ]);
      final provider = InventoryProvider.forTesting(service);
      await provider.loadInventoryItems(forceRefresh: true);

      await tester.pumpWidget(
        ChangeNotifierProvider<InventoryProvider>.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(
              body: ProductComponentsWidget(
                components: const [],
                onComponentsChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Before delete: both items in picker and total value = 250.000
      expect(find.textContaining('Bahan Dihapus'), findsOneWidget);
      final beforeData = AnalyticsService.calculateDashboardData(
        inventoryItems: provider.inventoryItems,
        products: provider.products,
      );
      expect(beforeData['totalInventoryValue'], 250000.0);
      expect(beforeData['totalInventoryItems'], 2);

      // Delete id-1
      await provider.deleteInventoryItem('id-1');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // After delete: Bahan Dihapus is gone from picker and Dashboard value is 100.000
      expect(find.textContaining('Bahan Dihapus'), findsNothing);
      expect(find.textContaining('Bahan Tetap'), findsOneWidget);

      final afterData = AnalyticsService.calculateDashboardData(
        inventoryItems: provider.inventoryItems,
        products: provider.products,
      );
      expect(afterData['totalInventoryValue'], 100000.0);
      expect(afterData['totalInventoryItems'], 1);

      // Subsequent non-forced load (like switching tabs) must not resurrect from cache
      await provider.loadInventoryItems(forceRefresh: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(provider.inventoryItems.map((e) => e.id), ['id-2']);
    },
  );

  test(
    'FilterHelper does not hide items with quantity > 10000 when stock range is unset',
    () {
      final items = [
        _makeItem('normal', 'Gula', 10, 15000),
        _makeItem('large', 'Kopi Bubuk', 15000, 200), // > 10.000 gram
      ];

      final filtered = FilterHelper.applyInventoryFilters(
        items: items,
        minStock: null,
        maxStock: null,
      );

      expect(filtered.map((e) => e.id), ['normal', 'large']);
    },
  );
}
