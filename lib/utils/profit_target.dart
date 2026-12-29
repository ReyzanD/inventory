import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';

/// Periode target keuntungan yang bisa dipilih pemilik toko.
enum ProfitTargetPeriod { daily, weekly, monthly }

const List<String> _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

ProfitTargetPeriod profitTargetPeriodFromName(String? name) {
  return switch (name) {
    'daily' => ProfitTargetPeriod.daily,
    'weekly' => ProfitTargetPeriod.weekly,
    _ => ProfitTargetPeriod.monthly,
  };
}

String profitTargetPeriodName(ProfitTargetPeriod period) {
  return switch (period) {
    ProfitTargetPeriod.daily => 'daily',
    ProfitTargetPeriod.weekly => 'weekly',
    ProfitTargetPeriod.monthly => 'monthly',
  };
}

String profitTargetPeriodOptionLabel(
  ProfitTargetPeriod period, [
  AppLocalizations? l10n,
]) {
  return switch (period) {
    ProfitTargetPeriod.daily => l10n?.periodDaily ?? 'Harian',
    ProfitTargetPeriod.weekly => l10n?.periodWeekly ?? 'Mingguan',
    ProfitTargetPeriod.monthly => l10n?.periodMonthly ?? 'Bulanan',
  };
}

class ProfitTargetRange {
  final DateTime start;
  final DateTime end;

  const ProfitTargetRange(this.start, this.end);
}

/// Rentang tanggal target berjalan. Minggu dihitung mulai Senin.
ProfitTargetRange profitTargetRange(
  ProfitTargetPeriod period, {
  DateTime? now,
}) {
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);

  switch (period) {
    case ProfitTargetPeriod.daily:
      return ProfitTargetRange(
        today,
        DateTime(
          reference.year,
          reference.month,
          reference.day,
          23,
          59,
          59,
          999,
        ),
      );
    case ProfitTargetPeriod.weekly:
      final monday = today.subtract(Duration(days: reference.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      return ProfitTargetRange(
        monday,
        DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59, 999),
      );
    case ProfitTargetPeriod.monthly:
      return ProfitTargetRange(
        DateTime(reference.year, reference.month, 1),
        DateTime(reference.year, reference.month + 1, 0, 23, 59, 59, 999),
      );
  }
}

/// Label periode untuk kartu target, mis. `Hari Ini`, `Minggu Ini (12–18/01)`,
/// atau `Januari 2026`.
String profitTargetRangeLabel(ProfitTargetPeriod period, {DateTime? now}) {
  final reference = now ?? DateTime.now();

  switch (period) {
    case ProfitTargetPeriod.daily:
      return 'Hari Ini';
    case ProfitTargetPeriod.weekly:
      final range = profitTargetRange(period, now: reference);
      final format = DateFormat('dd/MM');
      return 'Minggu Ini (${format.format(range.start)}–'
          '${format.format(range.end)})';
    case ProfitTargetPeriod.monthly:
      return '${_monthNames[reference.month - 1]} ${reference.year}';
  }
}
