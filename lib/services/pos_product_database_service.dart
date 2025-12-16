import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../services/database_mappers.dart';
import '../utils/database_mapper_helper.dart';
import 'local_database_service.dart';

class PosProductDatabaseService {
  static const String tablePosProducts = LocalDatabaseService.tablePosProducts;

  final Database db;

  PosProductDatabaseService(this.db);

  Future<void> insertPosProduct(Product product, {int? importedAt}) async {
    await db.transaction((txn) async {
      // Insert product (excluding components from product map)
      var productMap = product.toMap();
      // Remove components list from product map since they're stored separately
      productMap.remove('components');
      // Add importedAt timestamp
      productMap['importedAt'] = importedAt ?? DateTime.now().millisecondsSinceEpoch;

      await txn.insert(tablePosProducts, productMap);

      // Insert components
      for (final component in product.components) {
        await txn.insert(
          LocalDatabaseService.tablePosProductComponents,
          {
            'productId': product.id,
            'inventoryItemId': component.inventoryItemId,
            'quantityNeeded': component.quantityNeeded,
            'unit': component.unit,
          },
        );
      }
    });
  }

  Future<void> updatePosProduct(Product product) async {
    await db.transaction((txn) async {
      // Delete existing components
      await txn.delete(
        LocalDatabaseService.tablePosProductComponents,
        where: "productId = ?",
        whereArgs: [product.id],
      );

      // Update product (excluding components from product map)
      var productMap = product.toMap();
      // Remove components list from product map since they're stored separately
      productMap.remove('components');
      // Preserve importedAt timestamp
      productMap.remove('importedAt'); // Don't update importedAt

      await txn.update(
        tablePosProducts,
        productMap,
        where: "id = ?",
        whereArgs: [product.id],
      );

      // Insert new components
      for (final component in product.components) {
        await txn.insert(
          LocalDatabaseService.tablePosProductComponents,
          {
            'productId': product.id,
            'inventoryItemId': component.inventoryItemId,
            'quantityNeeded': component.quantityNeeded,
            'unit': component.unit,
          },
        );
      }
    });
  }

  Future<void> deletePosProduct(String id) async {
    await db.transaction((txn) async {
      // Delete components first
      await txn.delete(
        LocalDatabaseService.tablePosProductComponents,
        where: "productId = ?",
        whereArgs: [id],
      );
      // Then delete product
      await txn.delete(tablePosProducts, where: "id = ?", whereArgs: [id]);
    });
  }

  Future<List<Product>> getAllPosProducts() async {
    // Get all products first
    final List<Map<String, dynamic>> maps = await db.query(tablePosProducts);

    if (maps.isEmpty) return [];

    // Get all components in one query instead of N queries (fix N+1 problem)
    final List<String> productIds = maps.map((m) => m['id'] as String).toList();
    final placeholders = productIds.map((_) => '?').join(',');

    final List<Map<String, dynamic>> allComponentMaps = await db.query(
      LocalDatabaseService.tablePosProductComponents,
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    // Group components by productId for O(1) lookup
    final Map<String, List<Map<String, dynamic>>> componentsByProductId = {};
    for (var componentMap in allComponentMaps) {
      final productId = componentMap['productId'] as String;
      componentsByProductId.putIfAbsent(productId, () => []).add(componentMap);
    }

    // Build products list with pre-fetched components
    return DatabaseMapperHelper.mapToProducts(maps, componentsByProductId);
  }

  Future<Product?> getPosProductById(String id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tablePosProducts,
      where: "id = ?",
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    // Get components for this product
    final List<Map<String, dynamic>> componentMaps = await db.query(
      LocalDatabaseService.tablePosProductComponents,
      where: "productId = ?",
      whereArgs: [id],
    );

    return DatabaseMappers.mapToProduct(maps.first, componentMaps);
  }

  Future<void> clearAllPosProducts() async {
    await db.transaction((txn) async {
      // Delete all components first
      await txn.delete(LocalDatabaseService.tablePosProductComponents);
      // Then delete all products
      await txn.delete(tablePosProducts);
    });
  }

  Future<int> getPosProductsCount() async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tablePosProducts',
    );

    return (result.first['count'] as int?) ?? 0;
  }

  Future<DateTime?> getLastImportDate() async {
    final result = await db.rawQuery(
      'SELECT MAX(importedAt) as lastImport FROM $tablePosProducts',
    );

    final lastImport = result.first['lastImport'];
    if (lastImport == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(lastImport as int);
  }

  /// Get POS product by barcode
  Future<Product?> getPosProductByBarcode(String barcode) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tablePosProducts,
      where: "barcode = ?",
      whereArgs: [barcode],
    );

    if (maps.isEmpty) return null;

    // Get components for this product
    final List<Map<String, dynamic>> componentMaps = await db.query(
      LocalDatabaseService.tablePosProductComponents,
      where: "productId = ?",
      whereArgs: [maps.first['id']],
    );

    return DatabaseMappers.mapToProduct(maps.first, componentMaps);
  }

  /// Get POS products without barcode
  Future<List<Product>> getPosProductsWithoutBarcode() async {
    final List<Map<String, dynamic>> maps = await db.query(
      tablePosProducts,
      where: "barcode IS NULL OR barcode = ''",
    );

    if (maps.isEmpty) return [];

    // Get all components in one query
    final List<String> productIds = maps.map((m) => m['id'] as String).toList();
    final placeholders = productIds.map((_) => '?').join(',');

    final List<Map<String, dynamic>> allComponentMaps = await db.query(
      LocalDatabaseService.tablePosProductComponents,
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    // Group components by productId
    final Map<String, List<Map<String, dynamic>>> componentsByProductId = {};
    for (var componentMap in allComponentMaps) {
      final productId = componentMap['productId'] as String;
      componentsByProductId.putIfAbsent(productId, () => []).add(componentMap);
    }

    return DatabaseMapperHelper.mapToProducts(maps, componentsByProductId);
  }
}

