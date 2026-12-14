import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database versi 25 harus naik ke 26 tanpa kehilangan produk, dan kolom foto
/// harus langsung bisa dipakai di kedua tabel produk.
void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  test('a v25 database gains the product photo column', () async {
    final dir = await Directory.systemTemp.createTemp('boninv_migration_v26');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);

    final path = p.join(dir.path, 'InventoryManagement.db');
    final legacy = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 25,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE products (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              description TEXT,
              sellingPrice REAL NOT NULL,
              dateCreated INTEGER NOT NULL,
              category TEXT,
              barcode TEXT,
              archivedAt INTEGER
            )
          ''');
          await db.execute('''
            CREATE TABLE pos_products (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              description TEXT,
              sellingPrice REAL NOT NULL,
              dateCreated INTEGER NOT NULL,
              category TEXT,
              importedAt INTEGER NOT NULL,
              barcode TEXT
            )
          ''');
        },
      ),
    );
    await legacy.insert('products', {
      'id': 'old-product',
      'name': 'Kopi Lama',
      'sellingPrice': 15000.0,
      'dateCreated': DateTime(2026, 1, 1).millisecondsSinceEpoch,
      'category': 'Minuman',
    });
    await legacy.insert('pos_products', {
      'id': 'old-product',
      'name': 'Kopi Lama',
      'sellingPrice': 15000.0,
      'dateCreated': DateTime(2026, 1, 1).millisecondsSinceEpoch,
      'category': 'Minuman',
      'importedAt': DateTime(2026, 1, 2).millisecondsSinceEpoch,
    });
    await legacy.close();

    final service = LocalDatabaseService();
    final db = await service.database;

    // Produk lama utuh, kolom baru berisi string kosong.
    final rows = await db.query('products', where: 'id = ?', whereArgs: ['old-product']);
    expect(rows, hasLength(1));
    expect(rows.single['photoPath'], '');
    final loaded = Product.fromMap(Map<String, dynamic>.from(rows.single));
    expect(loaded.photoPath, '');

    // Kolom bisa diisi dan dibaca kembali di kedua tabel.
    await db.update(
      'products',
      {'photoPath': '/photos/old-product.jpg'},
      where: 'id = ?',
      whereArgs: ['old-product'],
    );
    await db.update(
      'pos_products',
      {'photoPath': '/photos/old-product.jpg'},
      where: 'id = ?',
      whereArgs: ['old-product'],
    );
    final updated = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: ['old-product'],
    );
    expect(updated.single['photoPath'], '/photos/old-product.jpg');
    final posUpdated = await db.query(
      'pos_products',
      where: 'id = ?',
      whereArgs: ['old-product'],
    );
    expect(posUpdated.single['photoPath'], '/photos/old-product.jpg');

    await db.close();
  });
}
