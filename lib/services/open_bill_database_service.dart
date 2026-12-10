import 'package:sqflite/sqflite.dart';

import '../models/open_bill.dart';
import 'local_database_service.dart';

/// Menyimpan bill POS yang ditahan agar bisa dilanjutkan setelah aplikasi
/// ditutup atau setelah transaksi lain dilayani.
class OpenBillDatabaseService {
  final Database _database;

  OpenBillDatabaseService(this._database);

  Future<void> saveOpenBill(OpenBill bill) async {
    await _database.insert(
      LocalDatabaseService.tablePosOpenBills,
      bill.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OpenBill>> getOpenBills() async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosOpenBills,
      orderBy: 'updatedAt DESC',
    );
    return rows.map(OpenBill.fromMap).toList();
  }

  Future<OpenBill?> getOpenBillById(String id) async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosOpenBills,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OpenBill.fromMap(rows.first);
  }

  Future<void> deleteOpenBill(String id) async {
    await _database.delete(
      LocalDatabaseService.tablePosOpenBills,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearOpenBills() async {
    await _database.delete(LocalDatabaseService.tablePosOpenBills);
  }
}
