import '../models/inventory_item.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../models/product_addon.dart';

class DatabaseMappers {
  static InventoryItem mapToInventoryItem(Map<String, dynamic> map) {
    return InventoryItem(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      quantity: (map['quantity'] is int)
          ? (map['quantity'] as int).toDouble()
          : map['quantity']?.toDouble() ?? 0.0,
      unit: map['unit'] as String,
      costPerUnit: (map['costPerUnit'] is int)
          ? (map['costPerUnit'] as int).toDouble()
          : map['costPerUnit']?.toDouble() ?? 0.0,
      sellingPricePerUnit:
          map['sellingPricePerUnit'] != null &&
              map['sellingPricePerUnit'] != 0.0
          ? ((map['sellingPricePerUnit'] is int)
                ? (map['sellingPricePerUnit'] as int).toDouble()
                : map['sellingPricePerUnit']?.toDouble())
          : null,
      dateAdded: DateTime.fromMillisecondsSinceEpoch(map['dateAdded'] as int),
      category: map['category'] as String,
      supplierId:
          map['supplierId'] != null && map['supplierId'].toString().isNotEmpty
          ? map['supplierId'].toString()
          : null,
    );
  }

  static Product mapToProduct(
    Map<String, dynamic> map,
    List<Map<String, dynamic>> componentMaps, {
    List<Map<String, dynamic>>? variantMaps,
    Map<String, List<Map<String, dynamic>>>? variantComponentMaps,
    List<Map<String, dynamic>>? addOnMaps,
    Map<String, List<Map<String, dynamic>>>? addOnComponentMaps,
  }) {
    List<ProductComponent> components = componentMaps.map((comp) {
      return ProductComponent(
        inventoryItemId: comp['inventoryItemId'] as String,
        quantityNeeded: (comp['quantityNeeded'] is int)
            ? (comp['quantityNeeded'] as int).toDouble()
            : comp['quantityNeeded']?.toDouble() ?? 0.0,
        unit: comp['unit'] as String,
      );
    }).toList();

    // Map variants
    List<ProductVariant> variants = [];
    if (variantMaps != null) {
      for (var variantMap in variantMaps) {
        final variantId = variantMap['id'] as String;
        final variantComponents = variantComponentMaps?[variantId] ?? [];
        final variantComponentList = variantComponents.map((comp) {
          return ProductComponent(
            inventoryItemId: comp['inventoryItemId'] as String,
            quantityNeeded: (comp['quantityNeeded'] is int)
                ? (comp['quantityNeeded'] as int).toDouble()
                : comp['quantityNeeded']?.toDouble() ?? 0.0,
            unit: comp['unit'] as String,
          );
        }).toList();

        variants.add(
          ProductVariant(
            id: variantId,
            productId: variantMap['productId'] as String,
            name: variantMap['name'] as String,
            priceModifier: (variantMap['priceModifier'] is int)
                ? (variantMap['priceModifier'] as int).toDouble()
                : variantMap['priceModifier']?.toDouble() ?? 0.0,
            components: variantComponentList,
          ),
        );
      }
    }

    // Map add-ons
    List<ProductAddOn> addOns = [];
    if (addOnMaps != null) {
      for (var addOnMap in addOnMaps) {
        final addOnId = addOnMap['id'] as String;
        final addOnComponents = addOnComponentMaps?[addOnId] ?? [];
        final addOnComponentList = addOnComponents.map((comp) {
          return ProductComponent(
            inventoryItemId: comp['inventoryItemId'] as String,
            quantityNeeded: (comp['quantityNeeded'] is int)
                ? (comp['quantityNeeded'] as int).toDouble()
                : comp['quantityNeeded']?.toDouble() ?? 0.0,
            unit: comp['unit'] as String,
          );
        }).toList();

        addOns.add(
          ProductAddOn(
            id: addOnId,
            productId: addOnMap['productId'] as String,
            name: addOnMap['name'] as String,
            price: (addOnMap['price'] is int)
                ? (addOnMap['price'] as int).toDouble()
                : addOnMap['price']?.toDouble() ?? 0.0,
            components: addOnComponentList,
          ),
        );
      }
    }

    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      sellingPrice: (map['sellingPrice'] is int)
          ? (map['sellingPrice'] as int).toDouble()
          : map['sellingPrice']?.toDouble() ?? 0.0,
      components: components,
      dateCreated: DateTime.fromMillisecondsSinceEpoch(
        map['dateCreated'] as int,
      ),
      category: map['category'] as String,
      barcode: map['barcode'] != null && map['barcode'].toString().isNotEmpty
          ? map['barcode'].toString()
          : null,
      variants: variants,
      addOns: addOns,
      archivedAt: map['archivedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['archivedAt'] as int)
          : null,
      photoPath: map['photoPath']?.toString() ?? '',
    );
  }

  static Map<String, dynamic> productComponentToMap(
    String productId,
    ProductComponent component,
  ) {
    return {
      'productId': productId,
      'inventoryItemId': component.inventoryItemId,
      'quantityNeeded': component.quantityNeeded,
      'unit': component.unit,
    };
  }

  static Map<String, dynamic> productVariantToMap(ProductVariant variant) {
    return {
      'id': variant.id,
      'productId': variant.productId,
      'name': variant.name,
      'priceModifier': variant.priceModifier,
    };
  }

  static Map<String, dynamic> productVariantComponentToMap(
    String variantId,
    ProductComponent component,
  ) {
    return {
      'variantId': variantId,
      'inventoryItemId': component.inventoryItemId,
      'quantityNeeded': component.quantityNeeded,
      'unit': component.unit,
    };
  }

  static Map<String, dynamic> productAddOnToMap(ProductAddOn addOn) {
    return {
      'id': addOn.id,
      'productId': addOn.productId,
      'name': addOn.name,
      'price': addOn.price,
    };
  }

  static Map<String, dynamic> productAddOnComponentToMap(
    String addOnId,
    ProductComponent component,
  ) {
    return {
      'addonId': addOnId,
      'inventoryItemId': component.inventoryItemId,
      'quantityNeeded': component.quantityNeeded,
      'unit': component.unit,
    };
  }

  static double safeDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    return 0.0;
  }
}
