import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/analytics_service.dart';

InventoryItem _item({
  required String id,
  required double quantity,
  required double cost,
  double? sellingPrice,
}) {
  return InventoryItem(
    id: id,
    name: id,
    description: '',
    quantity: quantity,
    unit: 'kg',
    costPerUnit: cost,
    sellingPricePerUnit: sellingPrice,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
  );
}

Product _product({required String id, required double price}) {
  return Product(
    id: id,
    name: id,
    description: '',
    sellingPrice: price,
    components: [
      ProductComponent(
        inventoryItemId: 'kopi',
        quantityNeeded: 0.1,
        unit: 'kg',
      ),
    ],
    dateCreated: DateTime(2026, 1, 1),
    category: 'Minuman',
  );
}

void main() {
  group('Dashboard potential revenue is stock based', () {
    test('uses selling price per unit when available', () {
      final data = AnalyticsService.calculateDashboardData(
        inventoryItems: [
          _item(id: 'kopi', quantity: 10, cost: 1000, sellingPrice: 1500),
        ],
        products: [_product(id: 'p1', price: 50000)],
      );

      // 10 kg × Rp 1.500 — derived from stock, not from the product recipe.
      expect(data['totalSellingPrice'], 15000);
    });

    test('falls back to cost price when no selling price is set', () {
      final data = AnalyticsService.calculateDashboardData(
        inventoryItems: [_item(id: 'susu', quantity: 4, cost: 20000)],
        products: const [],
      );

      expect(data['totalSellingPrice'], 80000);
    });

    test('deleting every product does not change the value', () {
      final items = [
        _item(id: 'kopi', quantity: 10, cost: 1000, sellingPrice: 1500),
        _item(id: 'susu', quantity: 2, cost: 20000, sellingPrice: 25000),
      ];
      final products = [
        _product(id: 'p1', price: 50000),
        _product(id: 'p2', price: 30000),
      ];

      final before = AnalyticsService.calculateDashboardData(
        inventoryItems: items,
        products: products,
      );
      final after = AnalyticsService.calculateDashboardData(
        inventoryItems: items,
        products: const [],
      );

      expect(after['totalSellingPrice'], before['totalSellingPrice']);
      expect(after['totalInventoryValue'], before['totalInventoryValue']);
      // Only the product count changes.
      expect(before['totalProducts'], 2);
      expect(after['totalProducts'], 0);
    });

    test('potential profit stays consistent with stock value', () {
      final data = AnalyticsService.calculateDashboardData(
        inventoryItems: [
          _item(id: 'kopi', quantity: 10, cost: 1000, sellingPrice: 1500),
        ],
        products: const [],
      );

      final profit =
          (data['totalSellingPrice'] as double) -
          (data['totalInventoryValue'] as double);
      expect(profit, 5000);
    });
  });
}
