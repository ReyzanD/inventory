import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/cache_service.dart';
import 'package:inventory/services/inventory_service_interface.dart';

/// Benchmark sederhana (bukan pengukuran perangkat). Angka dipakai di
/// docs/PERF_NOTES.md untuk membandingkan biaya muat inventori dan hitung
/// peringatan sebelum/sesudah perapian.
class _FakeService implements IInventoryService {
  _FakeService(this.items, this.products);

  final List<InventoryItem> items;
  final List<Product> products;

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => items;

  @override
  Future<List<Product>> getAllProducts() async => products;

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async => null;

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<void> addInventoryItem(InventoryItem item) async {}

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> updateProduct(Product product) async {}
}

List<InventoryItem> _items(int count) => List.generate(
  count,
  (i) => InventoryItem(
    id: 'i$i',
    name: 'Bahan $i',
    description: '',
    quantity: i.isEven ? 3 : 40,
    unit: 'pcs',
    costPerUnit: 1000,
    sellingPricePerUnit: 1500,
    dateAdded: DateTime(2025, 1, 1),
    category: 'Bahan',
  ),
);

Product _product(String id, double price) => Product(
  id: id,
  name: 'Produk $id',
  description: '',
  sellingPrice: price,
  components: [
    ProductComponent(inventoryItemId: 'i0', quantityNeeded: 2, unit: 'pcs'),
  ],
  dateCreated: DateTime(2025, 1, 2),
  category: 'Produk',
);

void main() {
  test('benchmark: muat inventori dan hitung peringatan', () async {
    const itemCount = 500;
    const productCount = 100;
    CacheService().clearAll();

    final service = _FakeService(
      _items(itemCount),
      List.generate(productCount, (i) => _product('p$i', 1500)),
    );

    final provider = InventoryProvider.forTesting(service);
    final cold = Stopwatch()..start();
    await provider.loadInventoryItems(forceRefresh: true);
    await provider.loadProducts(forceRefresh: true);
    cold.stop();

    final cached = Stopwatch()..start();
    await provider.loadInventoryItems();
    await provider.loadProducts();
    cached.stop();

    final notify = Stopwatch()..start();
    await provider.checkNotifications();
    notify.stop();

    // ignore: avoid_print
    print(
      'PERF items=$itemCount products=$productCount '
      'coldLoadMs=${cold.elapsedMilliseconds} '
      'cachedLoadMs=${cached.elapsedMilliseconds} '
      'checkNotificationsMs=${notify.elapsedMilliseconds} '
      'notifications=${provider.notifications.length}',
    );

    expect(provider.inventoryItems.length, itemCount);
    expect(cold.elapsedMilliseconds >= 0, isTrue);
  });
}
