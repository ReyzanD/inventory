import '../models/inventory_item.dart';
import '../models/product.dart';
import 'unit_converter.dart';

/// Default categories shown when the database has no categories yet.
const List<String> kDefaultCategoryNames = [
  'Umum',
  'Makanan',
  'Minuman',
  'Elektronik',
  'Pakaian',
  'Lainnya',
];

const Map<String, String> _legacyCategoryLabels = {
  'general': 'Umum',
  'food': 'Makanan',
  'beverages': 'Minuman',
  'electronics': 'Elektronik',
  'clothing': 'Pakaian',
  'other': 'Lainnya',
};

/// Displays legacy English category names in Bahasa Indonesia while keeping
/// the stored value untouched, so existing inventory records stay compatible.
String localizedCategoryName(String category) {
  final trimmed = category.trim();
  return _legacyCategoryLabels[trimmed.toLowerCase()] ?? trimmed;
}

/// Displays the stored `pieces` unit as `buah`.
String localizedUnitName(String unit) {
  return switch (unit.trim().toLowerCase()) {
    'pieces' || 'pcs' => 'buah',
    _ => unit,
  };
}

/// Formats a number for display inside an editable field without adding
/// thousands separators, so it can be parsed back by `double.tryParse`.
String editableNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toString();
}

/// Total purchase value of the stock entered in the inventory form.
double calculateStockValue(double quantity, double costPerUnit) {
  if (quantity <= 0 || costPerUnit <= 0) return 0;
  return quantity * costPerUnit;
}

/// Gross profit margin using cost as the base, matching the margin shown in
/// the product list (`laba / HPP`).
double calculateProfitMarginPercent({
  required double sellingPrice,
  required double cost,
}) {
  if (cost <= 0) return 0;
  return ((sellingPrice - cost) / cost) * 100;
}

/// Recipe cost (HPP) for the selected components, honouring unit conversion.
double calculateRecipeHpp({
  required List<ProductComponent> components,
  required Map<String, InventoryItem> inventoryById,
}) {
  var total = 0.0;

  for (final component in components) {
    final item = inventoryById[component.inventoryItemId];
    if (item == null) continue;

    final factor = UnitConverter.getConversionFactor(item.unit, component.unit);
    if (factor == 0) continue;

    total += (component.quantityNeeded / factor) * item.costPerUnit;
  }

  return total;
}
