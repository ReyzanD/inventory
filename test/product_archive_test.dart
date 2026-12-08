import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/inventory_service_interface.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products;

  _FakeInventoryService({required this.items, required this.products});

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => items;

  @override
  Future<List<Product>> getAllProducts() async => products;

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Product?> getProductById(String id) async {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  @override
  Future<void> addInventoryItem(InventoryItem item) async => items.add(item);

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {
    final index = items.indexWhere((i) => i.id == item.id);
    if (index >= 0) items[index] = item;
  }

  @override
  Future<void> deleteInventoryItem(String id) async {
    items.removeWhere((i) => i.id == id);
  }

  @override
  Future<void> addProduct(Product product) async => products.add(product);

  @override
  Future<void> updateProduct(Product product) async {
    final index = products.indexWhere((p) => p.id == product.id);
    if (index >= 0) products[index] = product;
  }

  @override
  Future<void> deleteProduct(String id) async {
    products.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {
    final index = products.indexWhere((p) => p.id == id);
    if (index >= 0) products[index] = products[index].withArchivedAt(archivedAt);
  }
}

Product _product(String id) {
  return Product(
    id: id,
    name: id,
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
  );
}

void main() {
  test('archiving hides a product but keeps its recipe recoverable', () async {
    final service = _FakeInventoryService(
      items: const [],
      products: [_product('p1'), _product('p2')],
    );
    final provider = InventoryProvider.forTesting(service);

    await provider.loadProducts();
    expect(provider.products.map((p) => p.id), ['p1', 'p2']);
    expect(provider.archivedProducts, isEmpty);

    await provider.archiveProduct('p1');

    expect(provider.products.map((p) => p.id), ['p2']);
    expect(provider.archivedProducts.map((p) => p.id), ['p1']);
    final archived = provider.archivedProducts.single;
    expect(archived.isArchived, isTrue);
    // The recipe survives the archive, so it can be restored intact.
    expect(archived.components, hasLength(1));
    expect(archived.components.single.inventoryItemId, 'kopi');

    await provider.restoreProduct('p1');

    expect(provider.products.map((p) => p.id), ['p1', 'p2']);
    expect(provider.archivedProducts, isEmpty);
    expect(provider.products.first.isArchived, isFalse);
    expect(provider.products.first.components, hasLength(1));
  });

  test('backups still include archived products', () async {
    final service = _FakeInventoryService(
      items: const [],
      products: [_product('p1'), _product('p2')],
    );
    final provider = InventoryProvider.forTesting(service);

    await provider.loadProducts();
    await provider.archiveProduct('p1');

    expect(provider.getExportableProducts().map((p) => p.id), [
      'p2',
      'p1',
    ]);
  });
}
