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
    final magnitude = quantity.abs();
    // For very small values (< 0.01), show more decimals to avoid showing 0.00
    if (magnitude < 0.01 && magnitude > 0) {
      // Show up to 6 decimal places for very small values
      return quantity.toStringAsFixed(6);
    }
    // For small values (< 1), show 3 decimal places to show precision
    if (magnitude < 1) {
      return quantity.toStringAsFixed(3);
    }
    // Nilai >= 1 tetap menampilkan dua desimal seperti sebelumnya, tetapi
    // desimal tambahan dipertahankan bila ada. Tanpa ini pengurangan kecil
    // (mis. 1,5 g dari 3 kg) dibulatkan kembali menjadi "3.00" sehingga stok
    // tampak tidak berkurang padahal nilainya sudah benar.
    final fixed = quantity.toStringAsFixed(4);
    return fixed.replaceFirst(RegExp(r'0{1,2}$'), '');
  }
}
