import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../services/database_mappers.dart';
import 'local_database_service.dart';

class PosProductDatabaseService {
  static const String tablePosProducts = LocalDatabaseService.tablePosProducts;

  final Database db;

  PosProductDatabaseService(this.db);

  Future<void> insertPosProduct(Product product, {int? importedAt}) async {
    await db.transaction((txn) async {
      // Insert product (excluding components, variants, addOns from product map)
      var productMap = product.toMap();
      // Remove components, variants, and addOns from product map since they're stored separately
      productMap.remove('components');
      productMap.remove('variants');
      productMap.remove('addOns');
      // pos_products tidak punya kolom arsip; produk terarsip tidak masuk POS.
      productMap.remove('archivedAt');
      // Add importedAt timestamp
      productMap['importedAt'] =
          importedAt ?? DateTime.now().millisecondsSinceEpoch;

      await txn.insert(tablePosProducts, productMap);

      // Insert components
      for (final component in product.components) {
        await txn.insert(LocalDatabaseService.tablePosProductComponents, {
          'productId': product.id,
          'inventoryItemId': component.inventoryItemId,
          'quantityNeeded': component.quantityNeeded,
          'unit': component.unit,
        });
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

      // Update product (excluding components, variants, addOns from product map)
      var productMap = product.toMap();
      // Remove components, variants, and addOns from product map since they're stored separately
      productMap.remove('components');
      productMap.remove('variants');
      productMap.remove('addOns');
      productMap.remove('archivedAt');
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
        await txn.insert(LocalDatabaseService.tablePosProductComponents, {
          'productId': product.id,
          'inventoryItemId': component.inventoryItemId,
          'quantityNeeded': component.quantityNeeded,
          'unit': component.unit,
        });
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

    // Get variants and add-ons from main products table (they share the same product ID)
    final List<Map<String, dynamic>> allVariantMaps = await db.query(
      'product_variants',
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    final List<String> variantIds = allVariantMaps
        .map((m) => m['id'] as String)
        .toList();
    final List<Map<String, dynamic>> allVariantComponentMaps =
        variantIds.isNotEmpty
        ? await db.query(
            'product_variant_components',
            where: "variantId IN (${variantIds.map((_) => '?').join(',')})",
            whereArgs: variantIds,
          )
        : [];

    final List<Map<String, dynamic>> allAddOnMaps = await db.query(
      'product_addons',
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    final List<String> addOnIds = allAddOnMaps
        .map((m) => m['id'] as String)
        .toList();
    final List<Map<String, dynamic>> allAddOnComponentMaps = addOnIds.isNotEmpty
        ? await db.query(
            'product_addon_components',
            where: "addonId IN (${addOnIds.map((_) => '?').join(',')})",
            whereArgs: addOnIds,
          )
        : [];

    // Group components by productId for O(1) lookup
    final Map<String, List<Map<String, dynamic>>> componentsByProductId = {};
    for (var componentMap in allComponentMaps) {
      final productId = componentMap['productId'] as String;
      componentsByProductId.putIfAbsent(productId, () => []).add(componentMap);
    }

    // Group variants by productId
    final Map<String, List<Map<String, dynamic>>> variantsByProductId = {};
    for (var variantMap in allVariantMaps) {
      final productId = variantMap['productId'] as String;
      variantsByProductId.putIfAbsent(productId, () => []).add(variantMap);
    }

    // Group variant components by variantId
    final Map<String, List<Map<String, dynamic>>> variantComponentsByVariantId =
        {};
    for (var componentMap in allVariantComponentMaps) {
      final variantId = componentMap['variantId'] as String;
      variantComponentsByVariantId
          .putIfAbsent(variantId, () => [])
          .add(componentMap);
    }

    // Group add-ons by productId
    final Map<String, List<Map<String, dynamic>>> addOnsByProductId = {};
    for (var addOnMap in allAddOnMaps) {
      final productId = addOnMap['productId'] as String;
      addOnsByProductId.putIfAbsent(productId, () => []).add(addOnMap);
    }

    // Group add-on components by addOnId
    final Map<String, List<Map<String, dynamic>>> addOnComponentsByAddOnId = {};
    for (var componentMap in allAddOnComponentMaps) {
      final addOnId = componentMap['addonId'] as String;
      addOnComponentsByAddOnId.putIfAbsent(addOnId, () => []).add(componentMap);
    }

    // Build products list with variants and add-ons
    return List.generate(maps.length, (i) {
      final productId = maps[i]['id'] as String;
      final componentMaps = componentsByProductId[productId] ?? [];
      final variantMaps = variantsByProductId[productId] ?? [];
      final addOnMaps = addOnsByProductId[productId] ?? [];

      return DatabaseMappers.mapToProduct(
        maps[i],
        componentMaps,
        variantMaps: variantMaps,
        variantComponentMaps: variantComponentsByVariantId,
        addOnMaps: addOnMaps,
        addOnComponentMaps: addOnComponentsByAddOnId,
      );
    });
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

    // Get variants and add-ons from main products table
    final List<Map<String, dynamic>> variantMaps = await db.query(
      'product_variants',
      where: "productId = ?",
      whereArgs: [id],
    );

    final List<String> variantIds = variantMaps
        .map((m) => m['id'] as String)
        .toList();
    final List<Map<String, dynamic>> variantComponentMaps =
        variantIds.isNotEmpty
        ? await db.query(
            'product_variant_components',
            where: "variantId IN (${variantIds.map((_) => '?').join(',')})",
            whereArgs: variantIds,
          )
        : [];

    final List<Map<String, dynamic>> addOnMaps = await db.query(
      'product_addons',
      where: "productId = ?",
      whereArgs: [id],
    );

    final List<String> addOnIds = addOnMaps
        .map((m) => m['id'] as String)
        .toList();
    final List<Map<String, dynamic>> addOnComponentMaps = addOnIds.isNotEmpty
        ? await db.query(
            'product_addon_components',
            where: "addonId IN (${addOnIds.map((_) => '?').join(',')})",
            whereArgs: addOnIds,
          )
        : [];

    // Group variant components by variantId
    final Map<String, List<Map<String, dynamic>>> variantComponentsByVariantId =
        {};
    for (var componentMap in variantComponentMaps) {
      final variantId = componentMap['variantId'] as String;
      variantComponentsByVariantId
          .putIfAbsent(variantId, () => [])
          .add(componentMap);
    }

    // Group add-on components by addOnId
    final Map<String, List<Map<String, dynamic>>> addOnComponentsByAddOnId = {};
    for (var componentMap in addOnComponentMaps) {
      final addOnId = componentMap['addonId'] as String;
      addOnComponentsByAddOnId.putIfAbsent(addOnId, () => []).add(componentMap);
    }

    return DatabaseMappers.mapToProduct(
      maps.first,
      componentMaps,
      variantMaps: variantMaps,
      variantComponentMaps: variantComponentsByVariantId,
      addOnMaps: addOnMaps,
      addOnComponentMaps: addOnComponentsByAddOnId,
    );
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

    final productId = maps.first['id'] as String;
    return getPosProductById(productId);
  }

  /// Get POS products without barcode
  Future<List<Product>> getPosProductsWithoutBarcode() async {
    final List<Map<String, dynamic>> maps = await db.query(
      tablePosProducts,
      where: "barcode IS NULL OR barcode = ''",
    );

    if (maps.isEmpty) return [];

    // Use getAllPosProducts logic but filter by barcode condition
    // For simplicity, get all and filter, or reuse getAllPosProducts
    final allProducts = await getAllPosProducts();
    return allProducts
        .where((p) => p.barcode == null || p.barcode!.isEmpty)
        .toList();
  }
}
