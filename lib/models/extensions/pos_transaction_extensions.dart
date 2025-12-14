import '../pos_transaction.dart';
import '../../utils/currency_utils.dart';

extension PosTransactionExtensions on PosTransaction {
  /// Get formatted subtotal as currency string
  String get formattedSubtotal => CurrencyUtils.formatRupiah(subtotal);

  /// Get formatted tax as currency string
  String get formattedTax => CurrencyUtils.formatRupiah(tax);

  /// Get formatted discount as currency string
  String get formattedDiscount => CurrencyUtils.formatRupiah(discount);

  /// Get formatted total as currency string
  String get formattedTotal => CurrencyUtils.formatRupiah(total);

  /// Get number of items in transaction
  int get itemCount => items.length;

  /// Check if transaction has tax
  bool get hasTax => tax > 0;

  /// Check if transaction has discount
  bool get hasDiscount => discount > 0;

  /// Get profit margin percentage (if applicable)
  /// This would need cost data to calculate actual profit
  /// For now, returns null
  double? get profitMargin => null; // Would need cost data to calculate
}

extension PosTransactionItemExtensions on PosTransactionItem {
  /// Get formatted unit price as currency string
  String get formattedUnitPrice => CurrencyUtils.formatRupiah(unitPrice);

  /// Get formatted total item price as currency string
  String get formattedTotalPrice => CurrencyUtils.formatRupiah(totalItemPrice);
}

