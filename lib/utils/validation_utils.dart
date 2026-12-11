import 'currency_utils.dart';

/// Validation utilities for inventory app
class ValidationUtils {
  /// Validate item name
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }
    if (value.trim().length < 2) {
      return 'Nama minimal 2 karakter';
    }
    if (value.trim().length > 100) {
      return 'Nama maksimal 100 karakter';
    }
    return null;
  }

  /// Validate description
  static String? validateDescription(String? value) {
    if (value != null && value.trim().length > 500) {
      return 'Deskripsi maksimal 500 karakter';
    }
    return null;
  }

  /// Validate quantity (positive numbers only)
  static String? validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jumlah wajib diisi';
    }

    final numValue = double.tryParse(value.trim().replaceAll(',', '.'));
    if (numValue == null) {
      return 'Masukkan angka yang valid';
    }

    if (numValue <= 0) {
      return 'Jumlah harus lebih dari 0';
    }

    if (numValue > 999999) {
      // Reasonable upper limit
      return 'Jumlah terlalu besar';
    }

    return null;
  }

  /// Validate price (positive numbers only)
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi';
    }

    final numValue = CurrencyUtils.tryParseRupiah(value);
    if (numValue == null) {
      return 'Masukkan angka yang valid';
    }

    if (numValue < 0) {
      return 'Harga tidak boleh negatif';
    }

    if (numValue > 999999) {
      // Reasonable upper limit
      return 'Harga terlalu besar';
    }

    return null;
  }

  /// Validate positive number
  static String? validatePositiveNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }

    final numValue = double.tryParse(value.trim().replaceAll(',', '.'));
    if (numValue == null) {
      return 'Masukkan angka yang valid untuk $fieldName';
    }

    if (numValue <= 0) {
      return '$fieldName harus lebih dari 0';
    }

    return null;
  }

  /// Validate barcode
  static String? validateBarcode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Barcode is optional
    }

    final barcode = value.trim();

    // Check length (typical barcodes are 8-13 digits, but allow longer for custom codes)
    if (barcode.length < 3) {
      return 'Barcode minimal 3 karakter';
    }

    if (barcode.length > 50) {
      return 'Barcode maksimal 50 karakter';
    }

    // Allow alphanumeric and common barcode characters
    final validPattern = RegExp(r'^[A-Za-z0-9\-_]+$');
    if (!validPattern.hasMatch(barcode)) {
      return 'Barcode hanya boleh berisi huruf, angka, tanda hubung, dan garis bawah';
    }

    return null;
  }

  /// Sanitize string input by trimming whitespace
  static String sanitizeString(String input) {
    return input.trim();
  }
}
