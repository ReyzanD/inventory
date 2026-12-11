import 'package:sqflite/sqflite.dart';
import '../models/product.dart';
import '../services/database_mappers.dart';

class ProductDatabaseService {
  static const String tableProducts = "products";

  final Database db;

  ProductDatabaseService(this.db);

  Future<void> insertProduct(Product product) async {
    await db.transaction((txn) async {
      // Insert product (excluding components, variants, addons from product map)
      var productMap = product.toMap();
      productMap.remove('components');
      productMap.remove('variants');
      productMap.remove('addOns');

      await txn.insert(tableProducts, productMap);

      // Insert components
      for (final component in product.components) {
        await txn.insert(
          'product_components',
          DatabaseMappers.productComponentToMap(product.id, component),
        );
      }

      // Insert variants
      for (final variant in product.variants) {
        await txn.insert(
          'product_variants',
          DatabaseMappers.productVariantToMap(variant),
        );
        // Insert variant components
        for (final component in variant.components) {
          await txn.insert(
            'product_variant_components',
            DatabaseMappers.productVariantComponentToMap(variant.id, component),
          );
        }
      }

      // Insert add-ons
      for (final addOn in product.addOns) {
        await txn.insert(
          'product_addons',
          DatabaseMappers.productAddOnToMap(addOn),
        );
        // Insert add-on components
        for (final component in addOn.components) {
          await txn.insert(
            'product_addon_components',
            DatabaseMappers.productAddOnComponentToMap(addOn.id, component),
          );
        }
      }
    });
  }

  Future<void> updateProduct(Product product) async {
    await db.transaction((txn) async {
      // Delete existing components, variants, and add-ons
      await txn.delete(
        'product_components',
        where: "productId = ?",
        whereArgs: [product.id],
      );
      await txn.delete(
        'product_variant_components',
        where:
            "variantId IN (SELECT id FROM product_variants WHERE productId = ?)",
        whereArgs: [product.id],
      );
      await txn.delete(
        'product_variants',
        where: "productId = ?",
        whereArgs: [product.id],
      );
      await txn.delete(
        'product_addon_components',
        where: "addonId IN (SELECT id FROM product_addons WHERE productId = ?)",
        whereArgs: [product.id],
      );
      await txn.delete(
        'product_addons',
        where: "productId = ?",
        whereArgs: [product.id],
      );

      // Update product (excluding components, variants, addons from product map)
      var productMap = product.toMap();
      productMap.remove('components');
      productMap.remove('variants');
      productMap.remove('addOns');

      await txn.update(
        tableProducts,
        productMap,
        where: "id = ?",
        whereArgs: [product.id],
      );

      // Insert new components
      for (final component in product.components) {
        await txn.insert(
          'product_components',
          DatabaseMappers.productComponentToMap(product.id, component),
        );
      }

      // Insert new variants
      for (final variant in product.variants) {
        await txn.insert(
          'product_variants',
          DatabaseMappers.productVariantToMap(variant),
        );
        // Insert variant components
        for (final component in variant.components) {
          await txn.insert(
            'product_variant_components',
            DatabaseMappers.productVariantComponentToMap(variant.id, component),
          );
        }
      }

      // Insert new add-ons
      for (final addOn in product.addOns) {
        await txn.insert(
          'product_addons',
          DatabaseMappers.productAddOnToMap(addOn),
        );
        // Insert add-on components
        for (final component in addOn.components) {
          await txn.insert(
            'product_addon_components',
            DatabaseMappers.productAddOnComponentToMap(addOn.id, component),
          );
        }
      }
    });
  }

  Future<void> deleteProduct(String id) async {
    await db.transaction((txn) async {
      // Delete components, variant components, and addon components first
      await txn.delete(
        'product_components',
        where: "productId = ?",
        whereArgs: [id],
      );
      await txn.delete(
        'product_variant_components',
        where:
            "variantId IN (SELECT id FROM product_variants WHERE productId = ?)",
        whereArgs: [id],
      );
      await txn.delete(
        'product_addon_components',
        where: "addonId IN (SELECT id FROM product_addons WHERE productId = ?)",
        whereArgs: [id],
      );
      // Delete variants and add-ons
      await txn.delete(
        'product_variants',
        where: "productId = ?",
        whereArgs: [id],
      );
      await txn.delete(
        'product_addons',
        where: "productId = ?",
        whereArgs: [id],
      );
      // Then delete product
      await txn.delete(tableProducts, where: "id = ?", whereArgs: [id]);
    });
  }

  Future<List<Product>> getAllProducts() async {
    // Optimize: Get all products first
    final List<Map<String, dynamic>> maps = await db.query(tableProducts);

    if (maps.isEmpty) return [];

    // Optimize: Get all components in one query instead of N queries (fix N+1 problem)
    final List<String> productIds = maps.map((m) => m['id'] as String).toList();
    final placeholders = productIds.map((_) => '?').join(',');

    final List<Map<String, dynamic>> allComponentMaps = await db.query(
      'product_components',
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    // Get all variants and variant components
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

    // Get all add-ons and add-on components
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

    // Build products list with pre-fetched data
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

  /// Get products with pagination
  Future<List<Product>> getProductsPaginated({
    int limit = 50,
    int offset = 0,
    String? category,
    String? orderBy,
    bool ascending = false,
  }) async {
    String whereClause = '1=1';
    List<dynamic> whereArgs = [];

    if (category != null && category.isNotEmpty) {
      whereClause += ' AND category = ?';
      whereArgs.add(category);
    }

    // Get products with pagination
    final List<Map<String, dynamic>> maps = await db.query(
      tableProducts,
      where: whereClause,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: orderBy ?? 'dateCreated ${ascending ? 'ASC' : 'DESC'}',
      limit: limit,
      offset: offset,
    );

    if (maps.isEmpty) return [];

    // Optimize: Get all components in one query
    final List<String> productIds = maps.map((m) => m['id'] as String).toList();
    final placeholders = productIds.map((_) => '?').join(',');

    final List<Map<String, dynamic>> allComponentMaps = await db.query(
      'product_components',
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    // Group components by productId
    final Map<String, List<Map<String, dynamic>>> componentsByProductId = {};
    for (var componentMap in allComponentMaps) {
      final productId = componentMap['productId'] as String;
      componentsByProductId.putIfAbsent(productId, () => []).add(componentMap);
    }

    // Get all variants and variant components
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

    // Get all add-ons and add-on components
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

    // Build products list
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

  /// Get products count
  Future<int> getProductsCount({String? category}) async {
    String whereClause = '1=1';
    List<dynamic> whereArgs = [];

    if (category != null && category.isNotEmpty) {
      whereClause += ' AND category = ?';
      whereArgs.add(category);
    }

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $tableProducts WHERE $whereClause',
      whereArgs.isNotEmpty ? whereArgs : null,
    );

    return (result.first['count'] as int?) ?? 0;
  }

  Future<Product?> getProductById(String id) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableProducts,
      where: "id = ?",
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;

    // Get components for this product
    final List<Map<String, dynamic>> componentMaps = await db.query(
      'product_components',
      where: "productId = ?",
      whereArgs: [id],
    );

    // Get variants for this product
    final List<Map<String, dynamic>> variantMaps = await db.query(
      'product_variants',
      where: "productId = ?",
      whereArgs: [id],
    );

    // Get variant components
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

    // Get add-ons for this product
    final List<Map<String, dynamic>> addOnMaps = await db.query(
      'product_addons',
      where: "productId = ?",
      whereArgs: [id],
    );

    // Get add-on components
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

  /// Get product by barcode
  Future<Product?> getProductByBarcode(String barcode) async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableProducts,
      where: "barcode = ?",
      whereArgs: [barcode],
    );

    if (maps.isEmpty) return null;

    final productId = maps.first['id'] as String;
    return getProductById(productId);
  }

  /// Get products without barcode
  Future<List<Product>> getProductsWithoutBarcode() async {
    final List<Map<String, dynamic>> maps = await db.query(
      tableProducts,
      where: "barcode IS NULL OR barcode = ''",
    );

    if (maps.isEmpty) return [];

    // Get all components in one query
    final List<String> productIds = maps.map((m) => m['id'] as String).toList();
    final placeholders = productIds.map((_) => '?').join(',');

    final List<Map<String, dynamic>> allComponentMaps = await db.query(
      'product_components',
      where: "productId IN ($placeholders)",
      whereArgs: productIds,
    );

    // Group components by productId
    final Map<String, List<Map<String, dynamic>>> componentsByProductId = {};
    for (var componentMap in allComponentMaps) {
      final productId = componentMap['productId'] as String;
      componentsByProductId.putIfAbsent(productId, () => []).add(componentMap);
    }

    // Get all variants and variant components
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

    // Get all add-ons and add-on components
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

    // Build products list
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

  /// Update product barcode
  /// Soft delete. Baris produk (dan resepnya) tetap ada supaya riwayat
  /// penjualan tetap bisa dibaca; hanya `archivedAt` yang diisi.
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {
    await db.update(
      tableProducts,
      {'archivedAt': archivedAt?.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateProductBarcode(String productId, String barcode) async {
    await db.update(
      tableProducts,
      {'barcode': barcode},
      where: "id = ?",
      whereArgs: [productId],
    );
  }
}
