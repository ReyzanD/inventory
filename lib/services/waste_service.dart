import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/waste_event.dart';
import 'local_database_service.dart';

class WasteApplyResult {
  final int applied;
  final int skipped;

  const WasteApplyResult({required this.applied, required this.skipped});
}

/// Menyimpan dan menerapkan catatan limbah.
///
/// Penerapan stok dilakukan pemanggil (InventoryProvider), karena hanya di
/// sana riwayat stok dan cache ikut diperbarui. Layanan ini mengurus daftar
/// kejadian dan penanda "sudah diterapkan" agar impor file ulang tidak
/// mengurangi stok dua kali.
class WasteService {
  final LocalDatabaseService _db;

  WasteService({LocalDatabaseService? database})
    : _db = database ?? LocalDatabaseService.shared;

  Future<List<WasteEvent>> getAll() async {
    final db = await _db.database;
    final rows = await db.query(
      LocalDatabaseService.tableWasteEvents,
      orderBy: 'createdAt DESC',
    );
    return rows.map(WasteEvent.fromMap).toList();
  }

  Future<List<WasteEvent>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _db.database;
    final rows = await db.query(
      LocalDatabaseService.tableWasteEvents,
      where: 'createdAt >= ? AND createdAt <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'createdAt DESC',
    );
    return rows.map(WasteEvent.fromMap).toList();
  }

  Future<bool> exists(String id) async {
    final db = await _db.database;
    final rows = await db.query(
      LocalDatabaseService.tableWasteEvents,
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> insert(WasteEvent event) async {
    final db = await _db.database;
    await db.insert(
      LocalDatabaseService.tableWasteEvents,
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Membuat ID baru untuk kejadian limbah.
  static String newId() => 'waste_${const Uuid().v4()}';

  /// Menandai kejadian sudah diterapkan pada perangkat ini.
  Future<void> markApplied(String id, DateTime appliedAt) async {
    final db = await _db.database;
    await db.update(
      LocalDatabaseService.tableWasteEvents,
      {'appliedAt': appliedAt.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> totalCost({DateTime? start, DateTime? end}) async {
    final rows = start != null && end != null
        ? await getByDateRange(start, end)
        : await getAll();
    return rows.fold<double>(0, (sum, event) => sum + event.totalCost);
  }
}
