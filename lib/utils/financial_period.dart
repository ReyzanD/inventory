/// Reporting periods offered by the financial dashboard header.
enum FinancialPeriod { thisMonth, lastMonth, thisYear, allTime, custom }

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
    FinancialPeriod.thisMonth => 'Bulan Ini',
    FinancialPeriod.lastMonth => 'Bulan Lalu',
    FinancialPeriod.thisYear => 'Tahun Ini',
    FinancialPeriod.allTime => 'Semua Waktu',
    FinancialPeriod.custom => 'Rentang Tanggal',
  };
}
