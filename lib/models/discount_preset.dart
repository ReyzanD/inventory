import 'dart:convert';

/// Preset diskon yang dibuat pemilik, supaya kasir tidak perlu mengetik angka.
class DiscountPreset {
  final String name;

  /// 'percent' atau 'amount'.
  final String type;
  final double value;
  final bool requiresPin;

  const DiscountPreset({
    required this.name,
    required this.type,
    required this.value,
    this.requiresPin = false,
  });

  bool get isPercent => type == 'percent';

  /// Nilai diskon dalam rupiah untuk [subtotal].
  double amountFor(double subtotal) {
    return isPercent ? subtotal * value / 100 : value;
  }

  String get label => isPercent ? '$name (${value.toStringAsFixed(0)}%)' : name;

  Map<String, dynamic> toMap() => {
    'name': name,
    'type': type,
    'value': value,
    'requiresPin': requiresPin,
  };

  factory DiscountPreset.fromMap(Map<String, dynamic> map) => DiscountPreset(
    name: map['name']?.toString() ?? '',
    type: map['type']?.toString() == 'amount' ? 'amount' : 'percent',
    value: (map['value'] as num?)?.toDouble() ?? 0,
    requiresPin: map['requiresPin'] == true,
  );

  static List<DiscountPreset> decode(String raw) {
    if (raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((map) => DiscountPreset.fromMap(Map<String, dynamic>.from(map)))
          .where((preset) => preset.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encode(List<DiscountPreset> presets) =>
      jsonEncode(presets.map((preset) => preset.toMap()).toList());
}
