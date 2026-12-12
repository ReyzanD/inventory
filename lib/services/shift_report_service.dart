import 'package:sqflite/sqflite.dart';

import '../models/shift_report.dart';
import 'local_database_service.dart';

/// Menyimpan dan membaca rekap shift yang sudah ditutup.
class ShiftReportService {
  final Database _database;

  ShiftReportService(this._database);

  Future<void> insertShiftReport(ShiftReport report) async {
    await _database.insert(
      LocalDatabaseService.tableShiftReports,
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ShiftReport>> getAllShiftReports() async {
    final maps = await _database.query(
      LocalDatabaseService.tableShiftReports,
      orderBy: 'closedAt DESC',
    );
    return maps.map(ShiftReport.fromMap).toList();
  }

  Future<List<ShiftReport>> getShiftReportsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final maps = await _database.query(
      LocalDatabaseService.tableShiftReports,
      where: 'closedAt >= ? AND closedAt <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'closedAt DESC',
    );
    return maps.map(ShiftReport.fromMap).toList();
  }

  Future<void> deleteShiftReport(String id) async {
    await _database.delete(
      LocalDatabaseService.tableShiftReports,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
