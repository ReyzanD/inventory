import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/restock_suggestion_service.dart';

void main() {
  test('suggests the missing ingredient quantity from recent sales', () async {
    final product = Product(
      id: 'p1',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 20000,
      components: [
        ProductComponent(inventoryItemId: 'i1', quantityNeeded: 50, unit: 'g'),
      ],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    final ingredient = InventoryItem(
      id: 'i1',
      name: 'Biji Kopi',
      description: '',
      quantity: 40,
      unit: 'g',
      costPerUnit: 2,
      dateAdded: DateTime(2026, 1, 1),
      category: 'Bahan',
      lowStockThreshold: 100,
      supplierId: 's1',
    );
    final transaction = PosTransaction(
      id: 't1',
      items: [
        PosTransactionItem(
          productId: 'p1',
          productName: 'Kopi Susu',
          quantity: 2,
          unitPrice: 20000,
          totalItemPrice: 40000,
        ),
      ],
      subtotal: 40000,
      tax: 0,
      discount: 0,
      total: 40000,
      transactionDate: DateTime(2026, 12, 1),
    );

    final service = RestockSuggestionService(
      transactionLoader: () async => [transaction],
      productLoader: () async => [product],
      inventoryLoader: () async => [ingredient],
    );

    final suggestions = await service.load(now: DateTime(2026, 12, 12));

    expect(suggestions, hasLength(1));
    expect(suggestions.single.name, 'Biji Kopi');
    expect(suggestions.single.used, 100);
    expect(suggestions.single.currentStock, 40);
    expect(suggestions.single.suggestedQuantity, 60);
    expect(suggestions.single.estimatedCost, 120);
    expect(suggestions.single.supplierId, 's1');
  });

  test('does not suggest ingredients whose stock covers usage', () async {
    final product = Product(
      id: 'p1',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 20000,
      components: [
        ProductComponent(inventoryItemId: 'i1', quantityNeeded: 10, unit: 'g'),
      ],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    final ingredient = InventoryItem(
      id: 'i1',
      name: 'Biji Kopi',
      description: '',
      quantity: 500,
      unit: 'g',
      costPerUnit: 2,
      dateAdded: DateTime(2026, 1, 1),
      category: 'Bahan',
    );
    final transaction = PosTransaction(
      id: 't1',
      items: [
        PosTransactionItem(
          productId: 'p1',
          productName: 'Kopi Susu',
          quantity: 1,
          unitPrice: 20000,
          totalItemPrice: 20000,
        ),
      ],
      subtotal: 20000,
      tax: 0,
      discount: 0,
      total: 20000,
      transactionDate: DateTime(2026, 12, 1),
    );

    final suggestions = await RestockSuggestionService(
      transactionLoader: () async => [transaction],
      productLoader: () async => [product],
      inventoryLoader: () async => [ingredient],
    ).load(now: DateTime(2026, 12, 12));

    expect(suggestions, isEmpty);
  });
}
