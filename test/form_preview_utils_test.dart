import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/utils/form_preview_utils.dart';

InventoryItem _item({
  required String id,
  required String unit,
  required double costPerUnit,
}) {
  return InventoryItem(
    id: id,
    name: 'Bahan $id',
    description: '',
    quantity: 10,
    unit: unit,
    costPerUnit: costPerUnit,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Umum',
  );
}

void main() {
  group('calculateStockValue', () {
    test('multiplies quantity by cost per unit', () {
      expect(calculateStockValue(5, 10000), 50000);
      expect(calculateStockValue(0.25, 40000), 10000);
    });

    test('treats zero or negative input as no value', () {
      expect(calculateStockValue(0, 10000), 0);
      expect(calculateStockValue(-1, 10000), 0);
      expect(calculateStockValue(5, -10000), 0);
    });
  });

  group('calculateProfitMarginPercent', () {
    test('uses cost as the margin base', () {
      expect(
        calculateProfitMarginPercent(sellingPrice: 12500, cost: 10000),
        closeTo(25, 0.0001),
      );
      expect(
        calculateProfitMarginPercent(sellingPrice: 8000, cost: 10000),
        closeTo(-20, 0.0001),
      );
    });

    test('returns zero when cost is not usable', () {
      expect(calculateProfitMarginPercent(sellingPrice: 12500, cost: 0), 0);
      expect(
        calculateProfitMarginPercent(sellingPrice: 0, cost: 10000),
        closeTo(-100, 0.0001),
      );
    });
  });

  group('calculateRecipeHpp', () {
    test('converts component units before applying inventory cost', () {
      final inventory = {
        'coffee': _item(id: 'coffee', unit: 'kg', costPerUnit: 100000),
        'milk': _item(id: 'milk', unit: 'L', costPerUnit: 20000),
      };

      final hpp = calculateRecipeHpp(
        components: [
          ProductComponent(
            inventoryItemId: 'coffee',
            quantityNeeded: 200,
            unit: 'g',
          ),
          ProductComponent(
            inventoryItemId: 'milk',
            quantityNeeded: 100,
            unit: 'ml',
          ),
        ],
        inventoryById: inventory,
      );

      expect(hpp, closeTo(22000, 0.0001));
    });

    test('ignores missing inventory items', () {
      final hpp = calculateRecipeHpp(
        components: [
          ProductComponent(
            inventoryItemId: 'missing',
            quantityNeeded: 1,
            unit: 'kg',
          ),
        ],
        inventoryById: const {},
      );

      expect(hpp, 0);
    });
  });

  group('editableNumber', () {
    test('drops the trailing .0 for whole numbers', () {
      expect(editableNumber(25), '25');
      expect(editableNumber(95000), '95000');
    });

    test('keeps meaningful decimals', () {
      expect(editableNumber(12.5), '12.5');
      expect(editableNumber(0.25), '0.25');
    });
  });

  group('Indonesian display labels', () {
    test('translates legacy default categories', () {
      expect(localizedCategoryName('General'), 'Umum');
      expect(localizedCategoryName('Food'), 'Makanan');
      expect(localizedCategoryName('Beverages'), 'Minuman');
      expect(localizedCategoryName('Electronics'), 'Elektronik');
      expect(localizedCategoryName('Clothing'), 'Pakaian');
      expect(localizedCategoryName('Other'), 'Lainnya');
      expect(localizedCategoryName('Bahan Baku'), 'Bahan Baku');
    });

    test('translates the pieces unit', () {
      expect(localizedUnitName('pieces'), 'buah');
      expect(localizedUnitName('kg'), 'kg');
    });

    test('default category list is Indonesian', () {
      expect(kDefaultCategoryNames, contains('Umum'));
      expect(kDefaultCategoryNames, isNot(contains('General')));
    });
  });
}
