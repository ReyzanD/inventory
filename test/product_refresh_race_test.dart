import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/inventory_service_interface.dart';

class _GatedInventoryService implements IInventoryService {
  final List<InventoryItem> items = [];
  final List<Product> products = [];
  Completer<void>? gate;
  int productLoads = 0;

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => List.of(items);

  @override
  Future<List<Product>> getAllProducts() async {
    productLoads++;
    if (gate != null) await gate!.future;
    return List.of(products);
  }

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async => null;

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<void> addInventoryItem(InventoryItem item) async => items.add(item);

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<void> addProduct(Product product) async => products.add(product);

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}
}

Product _product(String id) => Product(
  id: id,
  name: id,
  description: '',
  sellingPrice: 10000,
  components: const [],
  dateCreated: DateTime(2026, 1, 1),
  category: 'Minuman',
);

void main() {
  test('a refresh requested while loading is not dropped', () async {
    final service = _GatedInventoryService();
    service.products.add(_product('p1'));
    final provider = InventoryProvider.forTesting(service);

    // Start a load and hold it open.
    final gate = Completer<void>();
    service.gate = gate;
    final firstLoad = provider.loadProducts(forceRefresh: true);
    await Future<void>.delayed(Duration.zero);

    // A product is saved while that load is still running. Previously this
    // second refresh (and therefore the new product) was silently discarded.
    service.products.add(_product('p2'));
    await provider.loadProducts(forceRefresh: true);

    service.gate = null;
    gate.complete();
    await firstLoad;

    // Wait for the queued follow-up load to finish.
    for (var i = 0; i < 20 && provider.products.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    expect(provider.products.map((p) => p.id), containsAll(['p1', 'p2']));
    expect(service.productLoads, greaterThanOrEqualTo(2));
  });
}
