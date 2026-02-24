import 'package:sqflite/sqflite.dart';

class CategoryService {
  final Database db;
  static const String tableCategories = "categories";

  CategoryService(this.db);

  /// Insert a new category
  Future<void> insertCategory(String name, String type) async {
    // Check if category already exists
    final exists = await categoryExists(name);
    if (exists) {
      throw Exception('Category "$name" already exists');
    }

    await db.insert(tableCategories, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': name.trim(),
      'type': type, // 'inventory', 'product', or 'both'
      'dateCreated': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Get categories for a specific type
  Future<List<String>> getCategories(String type) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableCategories,
      where: "type = ? OR type = 'both'",
      whereArgs: [type],
      orderBy: 'name ASC',
    );
    return maps.map((m) => m['name'] as String).toList();
  }

  /// Get all categories
  Future<List<String>> getAllCategories() async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableCategories,
      orderBy: 'name ASC',
    );
    return maps.map((m) => m['name'] as String).toList();
  }

  /// Check if category exists
  Future<bool> categoryExists(String name) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableCategories,
      where: "name = ?",
      whereArgs: [name.trim()],
    );
    return maps.isNotEmpty;
  }

  /// Delete a category
  Future<void> deleteCategory(String name) async {
    await db.delete(tableCategories, where: "name = ?", whereArgs: [name]);
  }

  /// Initialize default categories
  Future<void> initializeDefaultCategories() async {
    final existing = await getAllCategories();
    if (existing.isEmpty) {
      final defaults = [
        {'name': 'General', 'type': 'both'},
        {'name': 'Food', 'type': 'both'},
        {'name': 'Beverages', 'type': 'both'},
        {'name': 'Electronics', 'type': 'both'},
        {'name': 'Clothing', 'type': 'both'},
        {'name': 'Other', 'type': 'both'},
      ];

      for (final cat in defaults) {
        try {
          await insertCategory(cat['name']!, cat['type']!);
        } catch (e) {
          // Category might already exist, continue
        }
      }
    }
  }
}
