import 'package:flutter/services.dart';

/// Memformat nominal Rupiah saat diketik.
///
/// Mode bawaan hanya menerima digit (Rupiah tanpa sen) dan menambahkan titik
/// pemisah ribuan. Mode [allowDecimal] mempertahankan satu koma desimal, dan
/// [allowNegative] mempertahankan tanda minus di depan (dipakai untuk selisih
/// harga varian).
class RupiahInputFormatter extends TextInputFormatter {
  final bool allowDecimal;
  final bool allowNegative;

  const RupiahInputFormatter({
    this.allowDecimal = false,
    this.allowNegative = false,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = formatRupiahInput(
      newValue.text,
      allowDecimal: allowDecimal,
      allowNegative: allowNegative,
    );

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Memformat nominal Rupiah untuk nilai awal field input, mis. 25000 menjadi
/// `25.000`. Nilai pecahan memakai koma desimal (`1,5`).
String editableRupiah(
  double value, {
  bool allowNegative = false,
  bool allowDecimal = true,
}) {
  if (allowDecimal && value != value.roundToDouble()) {
    return formatRupiahInput(
      value.toStringAsFixed(2).replaceAll('.', ','),
      allowDecimal: true,
      allowNegative: allowNegative,
    );
  }
  return formatRupiahInput(
    value.toStringAsFixed(0),
    allowNegative: allowNegative,
  );
}

/// Fungsi murni di balik [RupiahInputFormatter], agar mudah diuji.
String formatRupiahInput(
  String input, {
  bool allowDecimal = false,
  bool allowNegative = false,
}) {
  final trimmed = input.trimLeft();
  final negative = allowNegative && trimmed.startsWith('-');

  final withoutPrefix = input
      .replaceAll(RegExp(r'[Rr][Pp]\.?'), '')
      .replaceAll(RegExp(r'\s+'), '');
  final cleaned = withoutPrefix.replaceAll(RegExp(r'[^0-9,]'), '');
  if (cleaned.isEmpty) return '';

  if (allowDecimal) {
    final commaIndex = cleaned.indexOf(',');
    final integerDigits =
        (commaIndex >= 0 ? cleaned.substring(0, commaIndex) : cleaned)
            .replaceAll(RegExp(r'[^0-9]'), '');
    final allFractionDigits = commaIndex >= 0
        ? cleaned.substring(commaIndex + 1).replaceAll(RegExp(r'[^0-9]'), '')
        : '';
    final fractionDigits = allFractionDigits.length > 2
        ? allFractionDigits.substring(0, 2)
        : allFractionDigits;

    final grouped = _groupThousands(integerDigits);
    final separated = commaIndex >= 0
        ? '$grouped${fractionDigits.isEmpty && !input.trimRight().endsWith(',') ? '' : ','}$fractionDigits'
        : grouped;

    if (separated.isEmpty) return '';
    return negative ? '-$separated' : separated;
  }

  final grouped = _groupThousands(cleaned);
  if (grouped.isEmpty) return '';
  return negative ? '-$grouped' : grouped;
}

String _groupThousands(String digits) {
  final normalized = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  if (normalized.isEmpty) return '';
  if (normalized == '0') return '0';

  final buffer = StringBuffer();
  for (var i = 0; i < normalized.length; i++) {
    if (i > 0 && (normalized.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(normalized[i]);
  }
  return buffer.toString();
}
