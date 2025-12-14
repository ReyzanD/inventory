import '../inventory_item.dart';
import '../../utils/currency_utils.dart';

extension InventoryItemExtensions on InventoryItem {
  /// Check if the item is low on stock
  bool get isLowStock => quantity < lowStockThreshold;

  /// Get formatted total cost as currency string
  String get formattedCost => CurrencyUtils.formatRupiah(totalCost);

  /// Get formatted cost per unit as currency string
  String get formattedCostPerUnit => CurrencyUtils.formatRupiah(costPerUnit);

  /// Get formatted selling price per unit as currency string
  String get formattedSellingPricePerUnit {
    if (sellingPricePerUnit == null) return 'N/A';
    return CurrencyUtils.formatRupiah(sellingPricePerUnit!);
  }

  /// Check if the item has expired
  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }

  /// Check if the item is expiring soon (within 7 days)
  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final daysUntilExpiry = expiryDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiry >= 0 && daysUntilExpiry <= 7;
  }

  /// Get days until expiry (negative if expired)
  int get daysUntilExpiry {
    if (expiryDate == null) return -1;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  /// Get stock status as a human-readable string
  String get stockStatus {
    if (isLowStock) return 'Low Stock';
    if (quantity == 0) return 'Out of Stock';
    return 'In Stock';
  }
}

