import 'package:sqflite/sqflite.dart';

import '../models/supplier.dart';
import 'local_database_service.dart';

/// Penyimpanan supplier di database lokal.
///
/// Sebelumnya [Supplier] hanya dipakai layar contoh yang tidak menyimpan apa
/// pun, sehingga data supplier hilang setiap kali aplikasi ditutup.
class SupplierDatabaseService {
  final Database _database;

  SupplierDatabaseService(this._database);

  Future<void> insertSupplier(Supplier supplier) async {
    await _database.insert(
      LocalDatabaseService.tableSuppliers,
      supplier.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateSupplier(Supplier supplier) async {
    await _database.update(
      LocalDatabaseService.tableSuppliers,
      supplier.toMap(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  /// Hapus supplier dan lepaskan kaitannya dari item inventori.
  ///
  /// Item inventori tidak ikut dihapus: stoknya tetap ada, hanya kolom
  /// supplier-nya dikosongkan supaya tidak menunjuk baris yang sudah hilang.
  Future<void> deleteSupplier(String id) async {
    await _database.transaction((txn) async {
      await txn.update(
        LocalDatabaseService.tableInventory,
        {'supplierId': null},
        where: 'supplierId = ?',
        whereArgs: [id],
      );
      await txn.delete(
        LocalDatabaseService.tableSuppliers,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<Supplier>> getAllSuppliers() async {
    final maps = await _database.query(
      LocalDatabaseService.tableSuppliers,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return maps.map(Supplier.fromMap).toList();
  }

  Future<Supplier?> getSupplierById(String id) async {
    final maps = await _database.query(
      LocalDatabaseService.tableSuppliers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Supplier.fromMap(maps.first);
  }

  /// Jumlah item inventori yang dipasok supplier ini, untuk ringkasan kartu.
  Future<Map<String, int>> getItemCountsBySupplier() async {
    final rows = await _database.rawQuery('''
      SELECT supplierId, COUNT(*) AS total
      FROM ${LocalDatabaseService.tableInventory}
      WHERE supplierId IS NOT NULL AND supplierId <> ''
      GROUP BY supplierId
    ''');

    return {
      for (final row in rows)
        (row['supplierId'] as String): (row['total'] as num).toInt(),
    };
  }
}
