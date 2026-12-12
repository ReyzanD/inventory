import 'package:flutter/material.dart';

/// Normalizes a user-picked date range so both ends are inclusive.
///
/// [showDateRangePicker] returns dates at midnight, which makes a range such as
/// 8 Dec–8 Dec exclude every transaction after 00:00. Keep the start at the
/// beginning of its day and push the end to the last millisecond of its day.
DateTimeRange inclusiveDateRange(DateTime start, DateTime end) {
  return DateTimeRange(
    start: DateTime(start.year, start.month, start.day),
    end: DateTime(end.year, end.month, end.day, 23, 59, 59, 999),
  );
}

/// Siapkan rentang awal untuk [showDateRangePicker] agar selalu berada di
/// dalam batas [firstDate]–[lastDate].
///
/// Periode seperti "Bulan Ini" berakhir di akhir bulan, yang bisa melewati
/// `lastDate` (hari ini); meneruskannya apa adanya membuat picker melempar
/// assertion. Nilai waktu juga dibuang karena picker hanya memakai tanggal.
/// Mengembalikan null bila rentang tidak bisa ditampilkan sama sekali.
DateTimeRange? initialPickerDateRange({
  required DateTime? start,
  required DateTime? end,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  if (start == null || end == null) return null;

  final first = DateTime(firstDate.year, firstDate.month, firstDate.day);
  final last = DateTime(lastDate.year, lastDate.month, lastDate.day);
  var rangeStart = DateTime(start.year, start.month, start.day);
  var rangeEnd = DateTime(end.year, end.month, end.day);

  if (rangeStart.isBefore(first)) rangeStart = first;
  if (rangeStart.isAfter(last)) rangeStart = last;
  if (rangeEnd.isBefore(first)) rangeEnd = first;
  if (rangeEnd.isAfter(last)) rangeEnd = last;
  if (rangeEnd.isBefore(rangeStart)) return null;

  return DateTimeRange(start: rangeStart, end: rangeEnd);
}
