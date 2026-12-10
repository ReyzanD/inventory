import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/open_bill.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/models/product_addon.dart';
import 'package:inventory/models/product_variant.dart';

InventoryItem _inventory(String id, double cost) {
  return InventoryItem(
    id: id,
    name: id,
    description: '',
    quantity: 100,
    unit: 'pcs',
    costPerUnit: cost,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Umum',
  );
}

void main() {
  group('Product.calculateCogsWithOptions', () {
    test('adds base, variant, and add-on component costs', () {
      final product = Product(
        id: 'p1',
        name: 'Kopi',
        description: '',
        sellingPrice: 30000,
        components: [
          ProductComponent(
            inventoryItemId: 'beans',
            quantityNeeded: 2,
            unit: 'pcs',
          ),
        ],
        dateCreated: DateTime(2026, 1, 1),
        category: 'Minuman',
        variants: [
          ProductVariant(
            id: 'v1',
            productId: 'p1',
            name: 'Large',
            priceModifier: 5000,
            components: [
              ProductComponent(
                inventoryItemId: 'beans',
                quantityNeeded: 1,
                unit: 'pcs',
              ),
            ],
          ),
        ],
        addOns: [
          ProductAddOn(
            id: 'a1',
            productId: 'p1',
            name: 'Extra Shot',
            price: 5000,
            components: [
              ProductComponent(
                inventoryItemId: 'beans',
                quantityNeeded: 3,
                unit: 'pcs',
              ),
            ],
          ),
        ],
      );

      final inventory = {'beans': _inventory('beans', 1000)};

      expect(product.calculateCogs(inventory), 2000);
      expect(
        product.calculateCogsWithOptions(
          inventory: inventory,
          variantId: 'v1',
          addOnIds: ['a1'],
        ),
        6000,
      );
    });
  });

  group('OpenBill', () {
    test('round-trips items and totals through the database map', () {
      final createdAt = DateTime(2026, 12, 10, 9, 30);
      final bill = OpenBill(
        id: 'b1',
        label: 'Meja 3',
        items: [
          PosTransactionItem(
            productId: 'p1',
            productName: 'Kopi Susu',
            quantity: 2,
            unitPrice: 20000,
            totalItemPrice: 40000,
            variantId: 'v1',
            variantName: 'Iced',
            addOnIds: const ['a1'],
            addOnNames: const ['Extra Shot'],
          ),
        ],
        taxRate: 10,
        discount: 5000,
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(bill.subtotal, 40000);
      expect(bill.total, 39000);
      expect(bill.unitCount, 2);

      final restored = OpenBill.fromMap(bill.toMap());

      expect(restored.label, 'Meja 3');
      expect(restored.items, hasLength(1));
      expect(restored.items.single.productName, 'Kopi Susu');
      expect(restored.items.single.quantity, 2);
      expect(restored.items.single.variantName, 'Iced');
      expect(restored.items.single.addOnIds, ['a1']);
      expect(restored.taxRate, 10);
      expect(restored.discount, 5000);
      expect(restored.total, bill.total);
      expect(restored.createdAt, createdAt);
    });
  });
}
