import 'inventory_item.dart';
import '../utils/type_converter.dart';
import '../utils/unit_converter.dart';
import 'product_variant.dart';
import 'product_addon.dart';

// Represents a component used in a product
class ProductComponent {
  final String inventoryItemId; // reference to the inventory item
  final double quantityNeeded; // amount of that inventory item needed
  final String
  unit; // unit for this particular component (could be different from base inventory unit)

  ProductComponent({
    required this.inventoryItemId,
    required this.quantityNeeded,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return {
      'inventoryItemId': inventoryItemId,
      'quantityNeeded': quantityNeeded,
      'unit': unit,
    };
  }

  factory ProductComponent.fromMap(Map<String, dynamic> map) {
    return ProductComponent(
      inventoryItemId: TypeConverter.toStringValue(map['inventoryItemId']),
      quantityNeeded: TypeConverter.toDouble(map['quantityNeeded']),
      unit: TypeConverter.toStringValue(map['unit']),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double sellingPrice;
  final List<ProductComponent>
  components; // ingredients/components from inventory
  final DateTime dateCreated;
  final String category;
  final String? barcode; // Optional barcode for scanning
  final List<ProductVariant>
  variants; // Product variants (e.g., Hot, Iced, Cold)
  final List<ProductAddOn>
  addOns; // Product-specific add-ons (e.g., Extra Shot)

  /// Waktu produk diarsipkan (soft delete). Produk yang diarsipkan tidak
  /// tampil di daftar produk maupun POS, tetapi resep dan riwayat penjualannya
  /// tetap tersimpan sehingga bisa dipulihkan.
  final DateTime? archivedAt;

  bool get isArchived => archivedAt != null;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.sellingPrice,
    required this.components,
    required this.dateCreated,
    required this.category,
    this.barcode,
    this.variants = const [],
    this.addOns = const [],
    this.archivedAt,
  });

  Product withArchivedAt(DateTime? value) {
    return Product(
      id: id,
      name: name,
      description: description,
      sellingPrice: sellingPrice,
      components: components,
      dateCreated: dateCreated,
      category: category,
      barcode: barcode,
      variants: variants,
      addOns: addOns,
      archivedAt: value,
    );
  }

  // Calculates the Cost of Goods Sold (COGS) for this product
  double calculateCogs(Map<String, InventoryItem> inventory) {
    return _componentsCogs(components, inventory);
  }

  /// HPP per unit untuk satu penjualan, termasuk komponen varian dan add-on
  /// yang dipilih. Dipakai untuk menghitung laba kotor transaksi.
  double calculateCogsWithOptions({
    required Map<String, InventoryItem> inventory,
    String? variantId,
    List<String>? addOnIds,
  }) {
    var total = calculateCogs(inventory);

    if (variantId != null) {
      for (final variant in variants) {
        if (variant.id != variantId) continue;
        total += _componentsCogs(variant.components, inventory);
        break;
      }
    }

    if (addOnIds != null) {
      for (final addOnId in addOnIds) {
        for (final addOn in addOns) {
          if (addOn.id != addOnId) continue;
          total += _componentsCogs(addOn.components, inventory);
          break;
        }
      }
    }

    return total;
  }

  double _componentsCogs(
    List<ProductComponent> components,
    Map<String, InventoryItem> inventory,
  ) {
    double totalCogs = 0.0;

    for (final component in components) {
      final inventoryItem = inventory[component.inventoryItemId];
      if (inventoryItem != null) {
        // Need to handle unit conversions here
        double conversionFactor = _getConversionFactor(
          inventoryItem.unit,
          component.unit,
        );
        double costForThisComponent =
            (component.quantityNeeded / conversionFactor) *
            inventoryItem.costPerUnit;
        totalCogs += costForThisComponent;
      }
    }

    return totalCogs;
  }

  // Use centralized unit conversion utility
  double _getConversionFactor(String inventoryUnit, String componentUnit) {
    // Import will be added at top of file
    return UnitConverter.getConversionFactor(inventoryUnit, componentUnit);
  }

  // Check if there's enough inventory to make this product
  bool hasEnoughInventory(Map<String, InventoryItem> inventory) {
    for (final component in components) {
      final inventoryItem = inventory[component.inventoryItemId];
      if (inventoryItem == null ||
          inventoryItem.quantity < component.quantityNeeded) {
        return false;
      }
    }
    return true;
  }

  // Deduct inventory quantities after selling a product
  // Optionally include variant and add-on components
  Map<String, double> deductInventoryQuantities({
    String? variantId,
    List<String>? addOnIds,
    List<ProductVariant>? allVariants,
    List<ProductAddOn>? allAddOns,
  }) {
    Map<String, double> deductions = {};

    // Base product components
    for (final component in components) {
      deductions[component.inventoryItemId] =
          (deductions[component.inventoryItemId] ?? 0) +
          component.quantityNeeded;
    }

    // Variant components (if variant selected)
    if (variantId != null && allVariants != null) {
      final variant = allVariants.firstWhere(
        (v) => v.id == variantId && v.productId == id,
        orElse: () => ProductVariant(
          id: '',
          productId: '',
          name: '',
          priceModifier: 0,
          components: [],
        ),
      );
      if (variant.components.isNotEmpty) {
        for (final component in variant.components) {
          deductions[component.inventoryItemId] =
              (deductions[component.inventoryItemId] ?? 0) +
              component.quantityNeeded;
        }
      }
    }

    // Add-on components (for each selected add-on)
    if (addOnIds != null && addOnIds.isNotEmpty && allAddOns != null) {
      for (final addOnId in addOnIds) {
        final addOn = allAddOns.firstWhere(
          (a) => a.id == addOnId && a.productId == id,
          orElse: () => ProductAddOn(
            id: '',
            productId: '',
            name: '',
            price: 0,
            components: [],
          ),
        );
        if (addOn.components.isNotEmpty) {
          for (final component in addOn.components) {
            deductions[component.inventoryItemId] =
                (deductions[component.inventoryItemId] ?? 0) +
                component.quantityNeeded;
          }
        }
      }
    }

    return deductions;
  }

  // Calculate price with variant and add-ons
  double calculatePriceWithOptions({
    String? variantId,
    List<String>? addOnIds,
  }) {
    double finalPrice = sellingPrice;

    // Add variant price modifier
    if (variantId != null) {
      final variant = variants.firstWhere(
        (v) => v.id == variantId,
        orElse: () => ProductVariant(
          id: '',
          productId: id,
          name: '',
          priceModifier: 0,
          components: [],
        ),
      );
      finalPrice += variant.priceModifier;
    }

    // Add add-on prices
    if (addOnIds != null && addOnIds.isNotEmpty) {
      for (final addOnId in addOnIds) {
        final addOn = addOns.firstWhere(
          (a) => a.id == addOnId,
          orElse: () => ProductAddOn(
            id: '',
            productId: id,
            name: '',
            price: 0,
            components: [],
          ),
        );
        finalPrice += addOn.price;
      }
    }

    return finalPrice;
  }

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sellingPrice': sellingPrice,
      'dateCreated': dateCreated.millisecondsSinceEpoch,
      'category': category,
      'barcode': barcode,
      'archivedAt': archivedAt?.millisecondsSinceEpoch,
      'components': components.map((comp) => comp.toMap()).toList(),
      'variants': variants.map((v) => v.toMap()).toList(),
      'addOns': addOns.map((a) => a.toMap()).toList(),
    };
  }

  // Create from Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: TypeConverter.toStringValue(map['id']),
      name: TypeConverter.toStringValue(map['name']),
      description: TypeConverter.toStringValue(map['description']),
      sellingPrice: TypeConverter.toDouble(map['sellingPrice']),
      components:
          (map['components'] as List<dynamic>?)
              ?.map((comp) => ProductComponent.fromMap(comp))
              .toList() ??
          [],
      dateCreated: TypeConverter.toDateTime(map['dateCreated']),
      category: TypeConverter.toStringValue(map['category']),
      barcode: map['barcode'] != null && map['barcode'].toString().isNotEmpty
          ? map['barcode'].toString()
          : null,
      variants:
          (map['variants'] as List<dynamic>?)
              ?.map((v) => ProductVariant.fromMap(v))
              .toList() ??
          [],
      addOns:
          (map['addOns'] as List<dynamic>?)
              ?.map((a) => ProductAddOn.fromMap(a))
              .toList() ??
          [],
      archivedAt: map['archivedAt'] != null
          ? TypeConverter.toDateTime(map['archivedAt'])
          : null,
    );
  }
}
