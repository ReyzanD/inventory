import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/widgets/product_components_widget.dart';
import 'package:provider/provider.dart';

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

InventoryItem _item(String id, String name) => InventoryItem(
  id: id,
  name: name,
  description: '',
  quantity: 5,
  unit: 'kg',
  costPerUnit: 1000,
  sellingPricePerUnit: 1500,
  dateAdded: DateTime(2026, 1, 1),
  category: 'Bahan Baku',
);

void main() {
  testWidgets('adds the shown inventory item without opening the dropdown', (
    tester,
  ) async {
    final service = _FakeInventoryService(
      items: [_item('i1', 'Kopi Arabika'), _item('i2', 'Susu')],
      products: const [],
    );
    final provider = InventoryProvider.forTesting(service);
    await provider.loadInventoryItems(forceRefresh: true);

    var components = <ProductComponent>[];
    await tester.pumpWidget(
      ChangeNotifierProvider<InventoryProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: ProductComponentsWidget(
                  components: components,
                  onComponentsChanged: (next) =>
                      setState(() => components = next),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Let the deferred notification check timers fire before asserting.
    await tester.pump(const Duration(milliseconds: 300));

    // The dropdown already shows the first item; pressing the button must use
    // it instead of failing with "Silakan pilih item inventori".
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(find.text('Silakan pilih item inventori'), findsNothing);
    expect(components, hasLength(1));
    expect(components.single.inventoryItemId, 'i1');
  });

  testWidgets('selected components list shows every component', (tester) async {
    final service = _FakeInventoryService(
      items: [
        _item('i1', 'Kopi Arabika'),
        _item('i2', 'Susu'),
        _item('i3', 'Gula'),
      ],
      products: const [],
    );
    final provider = InventoryProvider.forTesting(service);
    await provider.loadInventoryItems(forceRefresh: true);

    final components = [
      ProductComponent(inventoryItemId: 'i1', quantityNeeded: 1, unit: 'g'),
      ProductComponent(inventoryItemId: 'i2', quantityNeeded: 2, unit: 'g'),
      ProductComponent(inventoryItemId: 'i3', quantityNeeded: 3, unit: 'g'),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider<InventoryProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProductComponentsList(
                components: components,
                onComponentUpdated: (_, _) {},
                onComponentRemoved: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // Previously the list was locked to 200px, so a third component existed in
    // the widget tree but was clipped out of view.
    expect(find.text('Kopi Arabika'), findsOneWidget);
    expect(find.text('Susu'), findsOneWidget);
    expect(find.text('Gula'), findsOneWidget);

    // Drain the provider's deferred notification check timer.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  });
}
