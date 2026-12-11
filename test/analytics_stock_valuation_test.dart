import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/analytics_service.dart';

InventoryItem _item({
  required String id,
  required double quantity,
  required double cost,
  double? sellingPrice,
  String unit = 'ml',
  double lowStockThreshold = 5,
}) {
  return InventoryItem(
    id: id,
    name: id,
    description: '',
    quantity: quantity,
    unit: unit,
    costPerUnit: cost,
    sellingPricePerUnit: sellingPrice,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
    lowStockThreshold: lowStockThreshold,
  );
}

Product _product({
  required String id,
  required double price,
  required List<ProductComponent> components,
  DateTime? archivedAt,
}) {
  return Product(
    id: id,
    name: id,
    description: '',
    sellingPrice: price,
    components: components,
    dateCreated: DateTime(2026, 1, 1),
    category: 'Minuman',
    archivedAt: archivedAt,
  );
}

void main() {
  group('Hybrid recipe-based potentialProfit', () {
    test('1. shared ingredient with 60/40 sales-mix uses <= 1000 ml milk', () {
      final items = [_item(id: 'susu', quantity: 1000, cost: 20)];
      final products = [
        _product(
          id: 'latte',
          price: 15000, // HPP = 200 * 20 = 4000 -> laba 11000/unit
          components: [
            ProductComponent(
              inventoryItemId: 'susu',
              quantityNeeded: 200,
              unit: 'ml',
            ),
          ],
        ),
        _product(
          id: 'cappuccino',
          price: 12000, // HPP = 150 * 20 = 3000 -> laba 9000/unit
          components: [
            ProductComponent(
              inventoryItemId: 'susu',
              quantityNeeded: 150,
              unit: 'ml',
            ),
          ],
        ),
      ];

      final result = AnalyticsService.calculatePotentialProfit(
        inventoryItems: items,
        products: products,
        salesMix: {'latte': 60, 'cappuccino': 40},
      );

      // Latte: floor(600 / 200) = 3 unit (600 ml) -> 3 * 11000 = 33000
      // Cappuccino: floor(400 / 150) = 2 unit (300 ml) -> 2 * 9000 = 18000
      // Total susu terpakai = 900 ml <= 1000 ml.
      expect(result.potentialProfit, 51000);
      expect(result.activeProductCount, 2);
      expect(result.usedGreedyFallback, isFalse);
    });

    test(
      '2. without sales history falls back to greedy highest margin/unit',
      () {
        final items = [_item(id: 'susu', quantity: 1000, cost: 20)];
        final products = [
          _product(
            id: 'latte',
            price: 14000, // HPP 4000 -> laba 10000 / 200 ml = 50/ml
            components: [
              ProductComponent(
                inventoryItemId: 'susu',
                quantityNeeded: 200,
                unit: 'ml',
              ),
            ],
          ),
          _product(
            id: 'cappuccino',
            price:
                12000, // HPP 3000 -> laba 9000 / 150 ml = 60/ml (lebih tinggi)
            components: [
              ProductComponent(
                inventoryItemId: 'susu',
                quantityNeeded: 150,
                unit: 'ml',
              ),
            ],
          ),
        ];

        final result = AnalyticsService.calculatePotentialProfit(
          inventoryItems: items,
          products: products,
          salesMix: const {},
        );

        // Greedy pilih cappuccino dulu: floor(1000 / 150) = 6 unit (900 ml),
        // sisa 100 ml tidak cukup untuk latte (200 ml).
        expect(result.potentialProfit, 6 * 9000);
        expect(result.usedGreedyFallback, isTrue);
      },
    );

    test(
      '3. partial leftover is ignored (250 ml stock, 200 ml recipe = 1 unit)',
      () {
        final items = [_item(id: 'susu', quantity: 250, cost: 20)];
        final products = [
          _product(
            id: 'latte',
            price: 14000, // HPP 4000 -> laba 10000
            components: [
              ProductComponent(
                inventoryItemId: 'susu',
                quantityNeeded: 200,
                unit: 'ml',
              ),
            ],
          ),
        ];

        final result = AnalyticsService.calculatePotentialProfit(
          inventoryItems: items,
          products: products,
        );

        expect(result.potentialProfit, 10000);
      },
    );

    test(
      '4. archiving a product reallocates ingredient to remaining product',
      () {
        final items = [_item(id: 'susu', quantity: 1000, cost: 20)];
        final latte = _product(
          id: 'latte',
          price: 15000, // laba 11000
          components: [
            ProductComponent(
              inventoryItemId: 'susu',
              quantityNeeded: 200,
              unit: 'ml',
            ),
          ],
        );
        final cappuccinoArchived = _product(
          id: 'cappuccino',
          price: 12000,
          archivedAt: DateTime(2026, 1, 2),
          components: [
            ProductComponent(
              inventoryItemId: 'susu',
              quantityNeeded: 150,
              unit: 'ml',
            ),
          ],
        );

        final result = AnalyticsService.calculatePotentialProfit(
          inventoryItems: items,
          products: [latte, cappuccinoArchived],
          salesMix: {'latte': 60, 'cappuccino': 40},
        );

        // Karena cappuccino diarsipkan, seluruh 1000 ml dialokasikan ke latte = 5 unit.
        expect(result.potentialProfit, 5 * 11000);
        expect(result.activeProductCount, 1);
      },
    );

    test(
      '5. pure retail item uses quantity * sellingPricePerUnit - totalCost',
      () {
        final items = [
          _item(
            id: 'botol',
            quantity: 10,
            cost: 5000,
            sellingPrice: 8000,
            unit: 'pcs',
          ),
        ];

        final data = AnalyticsService.calculateDashboardData(
          inventoryItems: items,
          products: const [],
        );

        // 10 * 8000 - 10 * 5000 = 30000
        expect(data['potentialProfit'], 30000);
        expect(data['totalSellingPrice'], 80000);
        expect(data['totalInventoryValue'], 50000);
      },
    );

    test(
      '6. hybrid item allocates recipe first, remainder sold directly without double counting',
      () {
        // Susu 1000 ml, cost 20/ml (totalCost = 20000), harga jual langsung 30/ml.
        final items = [
          _item(id: 'susu', quantity: 1000, cost: 20, sellingPrice: 30),
        ];
        final products = [
          _product(
            id: 'latte',
            price: 15000, // HPP = 400 * 20 = 8000 -> laba produk = 7000/unit
            components: [
              ProductComponent(
                inventoryItemId: 'susu',
                quantityNeeded: 400,
                unit: 'ml',
              ),
            ],
          ),
        ];

        final data = AnalyticsService.calculateDashboardData(
          inventoryItems: items,
          products: products,
        );

        // 2 unit latte (800 ml) -> laba produk = 2 * 7000 = 14000
        // Sisa 200 ml dijual langsung -> laba sisa = 200 * (30 - 20) = 2000
        // Total laba = 16000; potentialRevenue = 16000 + 20000 = 36000
        expect(data['potentialProfit'], 16000);
        expect(data['totalInventoryValue'], 20000);
        expect(data['totalSellingPrice'], 36000);
      },
    );

    test('7. non-recipe item without sellingPricePerUnit contributes 0', () {
      final items = [_item(id: 'gula', quantity: 1000, cost: 15)];

      final data = AnalyticsService.calculateDashboardData(
        inventoryItems: items,
        products: const [],
      );

      expect(data['potentialProfit'], 0);
      expect(data['totalInventoryValue'], 15000);
      expect(data['totalSellingPrice'], 15000);
    });

    test(
      '8. invariant: potentialRevenue - totalInventoryCost == potentialProfit',
      () {
        final items = [
          _item(id: 'susu', quantity: 550, cost: 20, sellingPrice: 30),
          _item(id: 'kopi', quantity: 100, cost: 100),
          _item(
            id: 'air',
            quantity: 10,
            cost: 3000,
            sellingPrice: 5000,
            unit: 'pcs',
          ),
        ];
        final products = [
          _product(
            id: 'latte',
            price: 18000,
            components: [
              ProductComponent(
                inventoryItemId: 'susu',
                quantityNeeded: 200,
                unit: 'ml',
              ),
              ProductComponent(
                inventoryItemId: 'kopi',
                quantityNeeded: 20,
                unit: 'ml',
              ),
            ],
          ),
        ];

        final data = AnalyticsService.calculateDashboardData(
          inventoryItems: items,
          products: products,
        );

        final potentialRevenue = data['totalSellingPrice'] as double;
        final totalInventoryCost = data['totalInventoryValue'] as double;
        final potentialProfit = data['potentialProfit'] as double;

        expect(
          potentialRevenue - totalInventoryCost,
          closeTo(potentialProfit, 1e-9),
        );
      },
    );

    test(
      '9. invalid data (deleted component item, negative stock, null price, zero qty) does not crash',
      () {
        final items = [
          _item(id: 'neg', quantity: -50, cost: 100, sellingPrice: null),
          _item(id: 'ok', quantity: 500, cost: 20),
        ];
        final products = [
          _product(
            id: 'deleted_ref',
            price: 15000,
            components: [
              ProductComponent(
                inventoryItemId: 'tidak_ada',
                quantityNeeded: 100,
                unit: 'ml',
              ),
            ],
          ),
          _product(
            id: 'zero_need',
            price: 15000,
            components: [
              ProductComponent(
                inventoryItemId: 'ok',
                quantityNeeded: 0,
                unit: 'ml',
              ),
            ],
          ),
          _product(
            id: 'uses_neg',
            price: 15000,
            components: [
              ProductComponent(
                inventoryItemId: 'neg',
                quantityNeeded: 10,
                unit: 'ml',
              ),
            ],
          ),
        ];

        final result = AnalyticsService.calculatePotentialProfit(
          inventoryItems: items,
          products: products,
        );

        expect(result.potentialProfit, 0);
      },
    );

    test('low stock count uses each item threshold', () {
      final data = AnalyticsService.calculateDashboardData(
        inventoryItems: [
          // Tepat di batas bukan stok rendah.
          _item(id: 'pas', quantity: 5, cost: 1000, lowStockThreshold: 5),
          // Di bawah batas milik item ini.
          _item(id: 'rendah', quantity: 4, cost: 1000, lowStockThreshold: 5),
          // Batas item ini lebih kecil, jadi stoknya masih aman.
          _item(id: 'aman', quantity: 3, cost: 1000, lowStockThreshold: 2),
        ],
        products: const [],
      );

      expect(data['lowStockItems'], 1);
    });
  });
}
