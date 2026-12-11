import 'package:intl/intl.dart';

class CurrencyUtils {
  /// Membaca nominal Rupiah yang diketik pengguna.
  ///
  /// Format Indonesia memakai titik sebagai pemisah ribuan dan koma sebagai
  /// desimal, jadi `double.tryParse('15.000')` (yang menghasilkan 15) tidak
  /// boleh dipakai langsung. Fungsi ini menerima `15.000`, `Rp 15.000`,
  /// `1,5`, maupun `15.000,50`.
  static double? tryParseRupiah(String? input) {
    if (input == null) return null;

    final raw = input.trim();
    if (raw.isEmpty) return null;

    final negative = raw.contains('-');
    final withoutPrefix = raw
        .replaceAll(RegExp(r'[Rr][Pp]\.?'), '')
        .replaceAll(RegExp(r'\s+'), '');
    final text = withoutPrefix.replaceAll(RegExp(r'[^0-9.,]'), '');
    if (text.isEmpty) return null;

    final dots = '.'.allMatches(text).length;
    final commas = ','.allMatches(text).length;

    String normalized;
    if (dots > 0 && commas > 0) {
      // Pemisah yang muncul terakhir adalah desimal.
      if (text.lastIndexOf(',') > text.lastIndexOf('.')) {
        normalized = text.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = text.replaceAll(',', '');
      }
    } else if (commas > 0) {
      if (commas > 1) {
        normalized = text.replaceAll(',', '');
      } else {
        normalized = _normalizeSingleSeparator(text, ',');
      }
    } else if (dots > 0) {
      if (dots > 1) {
        normalized = text.replaceAll('.', '');
      } else {
        normalized = _normalizeSingleSeparator(text, '.');
      }
    } else {
      normalized = text;
    }

    final value = double.tryParse(normalized);
    if (value == null) return null;
    return negative ? -value : value;
  }

  /// Satu pemisah bisa berarti ribuan (`15.000`) atau desimal (`1,5`).
  /// Tiga digit di belakang pemisah dianggap ribuan, kecuali angka depannya 0
  /// (mis. `0,125` tetap desimal).
  static String _normalizeSingleSeparator(String text, String separator) {
    final index = text.indexOf(separator);
    final integerPart = text.substring(0, index);
    final fractionPart = text.substring(index + separator.length);

    if (fractionPart.length == 3 &&
        integerPart != '0' &&
        integerPart.isNotEmpty) {
      return integerPart + fractionPart;
    }
    return '$integerPart.${fractionPart.isEmpty ? '0' : fractionPart}';
  }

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
