import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/utils/validation_utils.dart';
import 'package:inventory/utils/currency_utils.dart';

void main() {
  group('ValidationUtils.validatePrice', () {
    test('rejects null or empty', () {
      expect(ValidationUtils.validatePrice(null), 'Harga wajib diisi');
      expect(ValidationUtils.validatePrice('   '), 'Harga wajib diisi');
    });

    test('rejects non-numeric input', () {
      expect(ValidationUtils.validatePrice('abc'), 'Masukkan angka yang valid');
    });

    test('rejects negative values', () {
      expect(ValidationUtils.validatePrice('-5'), 'Harga tidak boleh negatif');
    });

    test('rejects overly large values', () {
      expect(ValidationUtils.validatePrice('1000000'), 'Harga terlalu besar');
    });

    test('accepts valid price', () {
      expect(ValidationUtils.validatePrice('9999.99'), isNull);
    });
  });

  group('ValidationUtils.validateQuantity', () {
    test('rejects null or empty', () {
      expect(ValidationUtils.validateQuantity(null), 'Jumlah wajib diisi');
      expect(ValidationUtils.validateQuantity('   '), 'Jumlah wajib diisi');
    });

    test('rejects non-numeric input', () {
      expect(
        ValidationUtils.validateQuantity('abc'),
        'Masukkan angka yang valid',
      );
    });

    test('rejects zero or negative', () {
      expect(
        ValidationUtils.validateQuantity('0'),
        'Jumlah harus lebih dari 0',
      );
      expect(
        ValidationUtils.validateQuantity('-1'),
        'Jumlah harus lebih dari 0',
      );
    });

    test('rejects overly large values', () {
      expect(
        ValidationUtils.validateQuantity('1000000'),
        'Jumlah terlalu besar',
      );
    });

    test('accepts valid quantity', () {
      expect(ValidationUtils.validateQuantity('42.5'), isNull);
    });
  });

  group('ValidationUtils.validatePositiveNumber', () {
    test('rejects invalid input with field name', () {
      expect(
        ValidationUtils.validatePositiveNumber('abc', 'Batas Stok Rendah'),
        'Masukkan angka yang valid untuk Batas Stok Rendah',
      );
    });

    test('rejects empty and non-positive values', () {
      expect(
        ValidationUtils.validatePositiveNumber('', 'Batas Stok Rendah'),
        'Batas Stok Rendah wajib diisi',
      );
      expect(
        ValidationUtils.validatePositiveNumber('0', 'Batas Stok Rendah'),
        'Batas Stok Rendah harus lebih dari 0',
      );
    });

    test('accepts valid input', () {
      expect(
        ValidationUtils.validatePositiveNumber('10', 'Batas Stok Rendah'),
        isNull,
      );
    });
  });

  group('ValidationUtils name, description, and barcode', () {
    test('validates names in Bahasa Indonesia', () {
      expect(ValidationUtils.validateName(null), 'Nama wajib diisi');
      expect(ValidationUtils.validateName('A'), 'Nama minimal 2 karakter');
      expect(
        ValidationUtils.validateName('A' * 101),
        'Nama maksimal 100 karakter',
      );
      expect(ValidationUtils.validateName('Kopi Arabika'), isNull);
    });

    test('validates descriptions in Bahasa Indonesia', () {
      expect(
        ValidationUtils.validateDescription('A' * 501),
        'Deskripsi maksimal 500 karakter',
      );
      expect(ValidationUtils.validateDescription(''), isNull);
    });

    test('validates barcodes in Bahasa Indonesia', () {
      expect(
        ValidationUtils.validateBarcode('ab'),
        'Barcode minimal 3 karakter',
      );
      expect(
        ValidationUtils.validateBarcode('ABC 123'),
        'Barcode hanya boleh berisi huruf, angka, tanda hubung, dan garis bawah',
      );
      expect(ValidationUtils.validateBarcode('ABC-123_45'), isNull);
    });
  });

  group('CurrencyUtils formatting', () {
    test('formatNumber does not include currency symbol', () {
      final formatted = CurrencyUtils.formatNumber(1234.5);
      expect(formatted.contains('Rp'), isFalse);
    });

    test('formatNumber handles zero and large numbers', () {
      expect(CurrencyUtils.formatNumber(0), '0');
      // Indonesian locale uses dot as thousand separator
      expect(CurrencyUtils.formatNumber(1000000), '1.000.000');
    });

    test('formatRupiah includes currency symbol', () {
      final formatted = CurrencyUtils.formatRupiah(5000);
      expect(formatted.contains('Rp'), isTrue);
    });

    test('formatRupiahWithDecimals keeps two decimals', () {
      final formatted = CurrencyUtils.formatRupiahWithDecimals(1234.5);
      expect(formatted.contains('Rp'), isTrue);
      // Indonesian locale uses comma as decimal separator
      expect(formatted.endsWith('1.234,50'), isTrue);
    });

    test('formatQuantity keeps small deductions visible', () {
      // 3 kg dikurangi 1 g tidak boleh tampil kembali sebagai "3.00".
      expect(CurrencyUtils.formatQuantity(2.999), '2.999');
      expect(CurrencyUtils.formatQuantity(2.982), '2.982');
      expect(CurrencyUtils.formatQuantity(3), '3.00');
      expect(CurrencyUtils.formatQuantity(12.5), '12.50');
      expect(CurrencyUtils.formatQuantity(0.018), '0.018');
    });
  });
}
