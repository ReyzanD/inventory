import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/utils/date_range_utils.dart';

void main() {
  group('inclusiveDateRange', () {
    test('a one-day range covers the whole day', () {
      final range = inclusiveDateRange(
        DateTime(2026, 12, 8),
        DateTime(2026, 12, 8),
      );

      expect(range.start, DateTime(2026, 12, 8));
      expect(range.end, DateTime(2026, 12, 8, 23, 59, 59, 999));
    });

    test('drops the time part from start and fills the end of the end day', () {
      final range = inclusiveDateRange(
        DateTime(2026, 12, 1, 10, 30),
        DateTime(2026, 12, 5),
      );

      expect(range.start, DateTime(2026, 12, 1));
      expect(range.end, DateTime(2026, 12, 5, 23, 59, 59, 999));
    });
  });

  group('initialPickerDateRange', () {
    final firstDate = DateTime(2020);
    final lastDate = DateTime(2026, 12, 12, 10, 30);

    test('clamps a period that ends beyond today', () {
      final range = initialPickerDateRange(
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 31, 23, 59, 59, 999),
        firstDate: firstDate,
        lastDate: lastDate,
      );

      expect(range!.start, DateTime(2026, 12, 1));
      expect(range.end, DateTime(2026, 12, 12));
    });

    test('clamps a start before the first allowed date', () {
      final range = initialPickerDateRange(
        start: DateTime(2019, 6, 1),
        end: DateTime(2019, 6, 2),
        firstDate: firstDate,
        lastDate: lastDate,
      );

      expect(range!.start, DateTime(2020));
      expect(range.end, DateTime(2020));
    });

    test('returns null when there is no usable range', () {
      expect(
        initialPickerDateRange(
          start: null,
          end: DateTime(2026, 12, 12),
          firstDate: firstDate,
          lastDate: lastDate,
        ),
        isNull,
      );
    });
  });
}
