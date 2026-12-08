import '../models/inventory_item.dart';
import '../models/product.dart';
import '../utils/unit_converter.dart';
import '../utils/list_extensions.dart';
import '../constants.dart';

class AnalyticsService {
  static Map<String, dynamic> calculateDashboardData({
    required List<InventoryItem> inventoryItems,
    required List<Product> products,
  }) {
    final totalInventoryValue = inventoryItems.fold(
      0.0,
      (sum, item) => sum + item.totalCost,
    );

    // Calculate total cost of all items ever added (all time)
    final totalCostAllTime = inventoryItems.fold(
      0.0,
      (sum, item) => sum + item.totalCost,
    );

    // Nilai jual stok yang ada sekarang. Dihitung dari stok (bukan dari daftar
    // produk) supaya menghapus atau mengarsipkan produk tidak mengubah angka
    // ini; yang mengubahnya hanya perubahan jumlah/harga stok.
    double totalSellingPrice = 0.0;
    for (final item in inventoryItems) {
      final sellingPrice = (item.sellingPricePerUnit ?? 0) > 0
          ? item.sellingPricePerUnit!
          : item.costPerUnit;
      totalSellingPrice += item.quantity * sellingPrice;
    }
    final totalProducts = products.length;
    final totalInventoryItems = inventoryItems.length;
    final lowStockItems = inventoryItems
        .where(
          (item) => item.quantity < AppConstants.defaultLowStockItemsThreshold,
        )
        .length;

    return {
      'totalInventoryValue': totalInventoryValue,
      'totalCostAllTime': totalCostAllTime,
      'totalSellingPrice': totalSellingPrice,
      'totalProducts': totalProducts,
      'totalInventoryItems': totalInventoryItems,
      'lowStockItems': lowStockItems,
    };
  }

  static double calculateProductCogs(
    Product product,
    List<InventoryItem> items,
  ) {
    double totalCogs = 0.0;

    // Create a map of inventory items for quick lookup
    final inventoryMap = items.toMapById();

    for (final component in product.components) {
      final inventoryItem = inventoryMap[component.inventoryItemId];
      if (inventoryItem != null) {
        // Need to handle unit conversions here
        double conversionFactor = getConversionFactor(
          inventoryItem.unit,
          component.unit,
        );
        double costForThisComponent =
            (component.quantityNeeded / conversionFactor) *
            inventoryItem.costPerUnit;
        totalCogs += costForThisComponent;
      }
    }

    return totalCogs;
  }

  // Use centralized unit conversion utility
  static double getConversionFactor(
    String inventoryUnit,
    String componentUnit,
  ) {
    return UnitConverter.getConversionFactor(inventoryUnit, componentUnit);
  }

  static Map<String, double> getCategoryValues(List<InventoryItem> items) {
    Map<String, double> categoryValues = {};

    for (final item in items) {
      categoryValues[item.category] =
          (categoryValues[item.category] ?? 0) + item.totalCost;
    }

    return categoryValues;
  }

  static List<InventoryItem> getTopInventoryItems(
    List<InventoryItem> items,
    int limit,
  ) {
    final sortedItems = [...items]
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
    return sortedItems.take(limit).toList();
  }

  static List<Product> getTopProducts(List<Product> products, int limit) {
    return products.take(limit).toList();
  }

  /// Get profit margin data for items (selling price vs cost)
  static List<Map<String, dynamic>> getProfitMarginData(
    List<InventoryItem> items,
  ) {
    return items
        .where(
          (item) =>
              item.sellingPricePerUnit != null &&
              item.sellingPricePerUnit! > 0 &&
              item.costPerUnit > 0,
        )
        .map(
          (item) => {
            'item': item,
            'cost': item.costPerUnit,
            'sellingPrice': item.sellingPricePerUnit!,
            'margin': item.sellingPricePerUnit! - item.costPerUnit,
            'marginPercent':
                ((item.sellingPricePerUnit! - item.costPerUnit) /
                        item.costPerUnit *
                        100)
                    .round(),
          },
        )
        .toList()
      ..sort(
        (a, b) => (b['margin'] as double).compareTo(a['margin'] as double),
      );
  }

  /// Get top value items by total inventory value
  static List<InventoryItem> getTopValueItems(
    List<InventoryItem> items,
    int limit,
  ) {
    final sortedItems = [...items]
      ..sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return sortedItems.take(limit).toList();
  }

  /// Get items expiring soon (within specified days)
  static List<Map<String, dynamic>> getExpiringItems(
    List<InventoryItem> items,
    int daysAhead,
  ) {
    final now = DateTime.now();
    final thresholdDate = now.add(Duration(days: daysAhead));

    return items
        .where((item) => item.expiryDate != null)
        .map(
          (item) => {
            'item': item,
            'expiryDate': item.expiryDate!,
            'daysUntilExpiry': item.expiryDate!.difference(now).inDays,
          },
        )
        .where(
          (data) =>
              (data['expiryDate'] as DateTime).isBefore(thresholdDate) &&
              (data['daysUntilExpiry'] as int) >= 0,
        )
        .toList()
      ..sort(
        (a, b) => (a['daysUntilExpiry'] as int).compareTo(
          b['daysUntilExpiry'] as int,
        ),
      );
  }
}
