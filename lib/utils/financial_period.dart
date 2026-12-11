/// Reporting periods offered by the financial dashboard header.
enum FinancialPeriod {
  today,
  thisWeek,
  thisMonth,
  thisYear,
  lastMonth,
  allTime,
  custom,
}

class FinancialPeriodRange {
  final DateTime? start;
  final DateTime? end;

  const FinancialPeriodRange({this.start, this.end});
}

/// Resolves inclusive start/end bounds for a preset reporting period.
///
/// `allTime` and `custom` have no implicit bounds; the screen supplies custom
/// dates after the user picks a range.
FinancialPeriodRange financialPeriodRange(
  FinancialPeriod period, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();

  switch (period) {
    case FinancialPeriod.today:
      return FinancialPeriodRange(
        start: DateTime(reference.year, reference.month, reference.day),
        end: DateTime(
          reference.year,
          reference.month,
          reference.day,
          23,
          59,
          59,
          999,
        ),
      );
    case FinancialPeriod.thisWeek:
      final today = DateTime(reference.year, reference.month, reference.day);
      final monday = today.subtract(Duration(days: reference.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      return FinancialPeriodRange(
        start: monday,
        end: DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59, 999),
      );
    case FinancialPeriod.thisMonth:
      return FinancialPeriodRange(
        start: DateTime(reference.year, reference.month, 1),
        end: DateTime(reference.year, reference.month + 1, 0, 23, 59, 59, 999),
      );
    case FinancialPeriod.lastMonth:
      return FinancialPeriodRange(
        start: DateTime(reference.year, reference.month - 1, 1),
        end: DateTime(reference.year, reference.month, 0, 23, 59, 59, 999),
      );
    case FinancialPeriod.thisYear:
      return FinancialPeriodRange(
        start: DateTime(reference.year, 1, 1),
        end: DateTime(reference.year, 12, 31, 23, 59, 59, 999),
      );
    case FinancialPeriod.allTime:
    case FinancialPeriod.custom:
      return const FinancialPeriodRange();
  }
}

String financialPeriodLabel(FinancialPeriod period) {
  return switch (period) {
    FinancialPeriod.today => 'Hari Ini',
    FinancialPeriod.thisWeek => 'Minggu Ini',
    FinancialPeriod.thisMonth => 'Bulan Ini',
    FinancialPeriod.lastMonth => 'Bulan Lalu',
    FinancialPeriod.thisYear => 'Tahun Ini',
    FinancialPeriod.allTime => 'Semua Waktu',
    FinancialPeriod.custom => 'Rentang Tanggal',
  };
}
