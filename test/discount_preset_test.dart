import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/discount_preset.dart';

void main() {
  test('percent and amount presets compute rupiah correctly', () {
    const percent = DiscountPreset(name: 'Promo 10', type: 'percent', value: 10);
    const amount = DiscountPreset(name: 'Potongan 5rb', type: 'amount', value: 5000);

    expect(percent.amountFor(80000), 8000);
    expect(amount.amountFor(80000), 5000);
    expect(percent.isPercent, isTrue);
    expect(amount.isPercent, isFalse);
  });

  test('presets survive a settings round-trip', () {
    const presets = [
      DiscountPreset(name: 'Promo 10', type: 'percent', value: 10),
      DiscountPreset(
        name: 'Potongan 5rb',
        type: 'amount',
        value: 5000,
        requiresPin: true,
      ),
    ];

    final decoded = DiscountPreset.decode(DiscountPreset.encode(presets));
    expect(decoded, hasLength(2));
    expect(decoded.first.name, 'Promo 10');
    expect(decoded.last.requiresPin, isTrue);
    expect(decoded.last.value, 5000);
  });

  test('broken or empty settings do not crash', () {
    expect(DiscountPreset.decode(''), isEmpty);
    expect(DiscountPreset.decode('bukan json'), isEmpty);
    expect(DiscountPreset.decode('{"a":1}'), isEmpty);
  });
}
