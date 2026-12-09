import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/utils/profit_target.dart';

void main() {
  // Rabu, 14 Januari 2026.
  final now = DateTime(2026, 1, 14, 10, 30);

  test('daily range covers the whole day', () {
    final range = profitTargetRange(ProfitTargetPeriod.daily, now: now);

    expect(range.start, DateTime(2026, 1, 14));
    expect(range.end, DateTime(2026, 1, 14, 23, 59, 59, 999));
  });

  test('weekly range runs Monday to Sunday', () {
    final range = profitTargetRange(ProfitTargetPeriod.weekly, now: now);

    expect(range.start, DateTime(2026, 1, 12)); // Senin
    expect(range.end, DateTime(2026, 1, 18, 23, 59, 59, 999)); // Minggu
  });

  test('weekly range on a Sunday stays in the same week', () {
    final sunday = DateTime(2026, 1, 18, 22);
    final range = profitTargetRange(ProfitTargetPeriod.weekly, now: sunday);

    expect(range.start, DateTime(2026, 1, 12));
    expect(range.end, DateTime(2026, 1, 18, 23, 59, 59, 999));
  });

  test('monthly range covers the whole month', () {
    final range = profitTargetRange(ProfitTargetPeriod.monthly, now: now);

    expect(range.start, DateTime(2026, 1, 1));
    expect(range.end, DateTime(2026, 1, 31, 23, 59, 59, 999));
  });

  test('labels describe the active period', () {
    expect(
      profitTargetRangeLabel(ProfitTargetPeriod.daily, now: now),
      'Hari Ini',
    );
    expect(
      profitTargetRangeLabel(ProfitTargetPeriod.weekly, now: now),
      'Minggu Ini (12/01–18/01)',
    );
    expect(
      profitTargetRangeLabel(ProfitTargetPeriod.monthly, now: now),
      'Januari 2026',
    );
  });

  test('period names round-trip and unknown values fall back to monthly', () {
    for (final period in ProfitTargetPeriod.values) {
      expect(
        profitTargetPeriodFromName(profitTargetPeriodName(period)),
        period,
      );
    }
    expect(profitTargetPeriodFromName(null), ProfitTargetPeriod.monthly);
    expect(profitTargetPeriodFromName('weekly'), ProfitTargetPeriod.weekly);
  });
}
