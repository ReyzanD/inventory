import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/utils/currency_utils.dart';
import 'package:inventory/utils/rupiah_input_formatter.dart';

void main() {
  group('CurrencyUtils.tryParseRupiah', () {
    test('membaca titik sebagai pemisah ribuan', () {
      expect(CurrencyUtils.tryParseRupiah('15.000'), 15000);
      expect(CurrencyUtils.tryParseRupiah('1.000.000'), 1000000);
    });

    test('membaca awalan Rp dan spasi', () {
      expect(CurrencyUtils.tryParseRupiah('Rp 15.000'), 15000);
      expect(CurrencyUtils.tryParseRupiah('rp15.000'), 15000);
      expect(CurrencyUtils.tryParseRupiah(' 1.500 '), 1500);
    });

    test('membaca koma sebagai desimal', () {
      expect(CurrencyUtils.tryParseRupiah('1,5'), 1.5);
      expect(CurrencyUtils.tryParseRupiah('0,125'), 0.125);
      expect(CurrencyUtils.tryParseRupiah('15.000,50'), 15000.5);
    });

    test('membaca angka polos dan menolak input kosong', () {
      expect(CurrencyUtils.tryParseRupiah('15000'), 15000);
      expect(CurrencyUtils.tryParseRupiah('0'), 0);
      expect(CurrencyUtils.tryParseRupiah(''), isNull);
      expect(CurrencyUtils.tryParseRupiah(null), isNull);
      expect(CurrencyUtils.tryParseRupiah('abc'), isNull);
    });

    test('membaca angka negatif bila ada tanda minus', () {
      expect(CurrencyUtils.tryParseRupiah('-2.500'), -2500);
      expect(CurrencyUtils.tryParseRupiah('Rp -1.500'), -1500);
    });
  });

  group('formatRupiahInput', () {
    test('menambahkan pemisah ribuan saat mengetik', () {
      expect(formatRupiahInput('15000'), '15.000');
      expect(formatRupiahInput('1000000'), '1.000.000');
      expect(formatRupiahInput('0'), '0');
    });

    test('membersihkan awalan Rp dan pemisah yang sudah ada', () {
      expect(formatRupiahInput('Rp 15.000'), '15.000');
      expect(formatRupiahInput('15.000'), '15.000');
    });

    test('mode desimal mempertahankan satu koma', () {
      expect(formatRupiahInput('1,5', allowDecimal: true), '1,5');
      expect(formatRupiahInput('15000,50', allowDecimal: true), '15.000,50');
      expect(formatRupiahInput('1,2,3', allowDecimal: true), '1,23');
    });

    test('mode negatif mempertahankan tanda minus di depan', () {
      expect(
        formatRupiahInput('-2500', allowNegative: true),
        '-2.500',
      );
      expect(formatRupiahInput('2500', allowNegative: true), '2.500');
    });
  });

  group('editableRupiah', () {
    test('memformat nilai awal field dengan pemisah ribuan', () {
      expect(editableRupiah(25000), '25.000');
      expect(editableRupiah(0), '0');
    });

    test('mempertahankan pecahan dengan koma desimal', () {
      expect(editableRupiah(25000.5), '25.000,50');
    });

    test('mempertahankan tanda minus bila diizinkan', () {
      expect(editableRupiah(-2500, allowNegative: true), '-2.500');
    });
  });

  group('RupiahInputFormatter', () {
    test('memformat nilai yang diketik', () {
      const formatter = RupiahInputFormatter();
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '15000'),
      );

      expect(result.text, '15.000');
      expect(result.selection.baseOffset, result.text.length);
    });
  });
}
