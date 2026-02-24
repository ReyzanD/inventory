import 'package:intl/intl.dart';

class CurrencyUtils {
  static String formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID', // Indonesian locale
      symbol: 'Rp ', // Rupiah symbol
      decimalDigits: 0, // No decimal places for rupiah in common usage
    );
    return formatter.format(amount);
  }

  static String formatRupiahWithDecimals(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2, // With decimal places
    );
    return formatter.format(amount);
  }

  // Format number with thousands separator but no currency symbol
  static String formatNumber(double number) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    return formatter.format(number);
  }

  /// Format quantity with appropriate decimal places
  /// Shows enough precision to avoid rounding errors (min 3 decimals for small values)
  static String formatQuantity(double quantity) {
    // For very small values (< 0.01), show more decimals to avoid showing 0.00
    if (quantity < 0.01 && quantity > 0) {
      // Show up to 6 decimal places for very small values
      return quantity.toStringAsFixed(6);
    }
    // For small values (< 1), show 3 decimal places to show precision
    if (quantity < 1) {
      return quantity.toStringAsFixed(3);
    }
    // For larger values, show 2 decimal places
    return quantity.toStringAsFixed(2);
  }
}
