import '../utils/type_converter.dart';
import 'base_model.dart';

class InventoryItem implements BaseModel {
  final String id;
  final String name;
  final String description;
  final double quantity; // in base unit (grams, liters, etc.)
  final String unit; // unit of measure (kg, g, liters, pieces, etc.)
  final double costPerUnit; // cost per unit for COGS calculation
  final double?
  sellingPricePerUnit; // price per unit if sold individually (optional)
  final DateTime dateAdded;
  final String category;
  final double lowStockThreshold; // configurable low stock threshold
  final DateTime? expiryDate; // optional expiry date for perishable items

  /// ID supplier yang memasok item ini (null bila belum diatur).
  final String? supplierId;

  InventoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.costPerUnit,
    this.sellingPricePerUnit,
    required this.dateAdded,
    required this.category,
    this.lowStockThreshold = 5.0, // Default threshold to 5
    this.expiryDate,
    this.supplierId,
  });

  // Calculate total cost for the current inventory
  double get totalCost => quantity * costPerUnit;

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'costPerUnit': costPerUnit,
      'sellingPricePerUnit': sellingPricePerUnit ?? 0.0,
      'dateAdded': dateAdded.millisecondsSinceEpoch,
      'category': category,
      'lowStockThreshold': lowStockThreshold,
      'expiryDate': expiryDate?.millisecondsSinceEpoch,
      'supplierId': supplierId,
    };
  }

  // Create from Map
  factory InventoryItem.fromMap(Map<String, dynamic> map) {
    return InventoryItem(
      id: TypeConverter.toStringValue(map['id']),
      name: TypeConverter.toStringValue(map['name']),
      description: TypeConverter.toStringValue(map['description']),
      quantity: TypeConverter.toDouble(map['quantity']),
      unit: TypeConverter.toStringValue(map['unit']),
      costPerUnit: TypeConverter.toDouble(map['costPerUnit']),
      sellingPricePerUnit:
          map['sellingPricePerUnit'] != null &&
              map['sellingPricePerUnit'] != 0.0
          ? TypeConverter.toDouble(map['sellingPricePerUnit'])
          : null,
      dateAdded: TypeConverter.toDateTime(map['dateAdded']),
      category: TypeConverter.toStringValue(map['category']),
      lowStockThreshold: TypeConverter.toDouble(map['lowStockThreshold'], 5.0),
      expiryDate: map['expiryDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              TypeConverter.toInt(map['expiryDate']),
            )
          : null,
      supplierId:
          map['supplierId'] != null &&
              TypeConverter.toStringValue(map['supplierId']).isNotEmpty
          ? TypeConverter.toStringValue(map['supplierId'])
          : null,
    );
  }

  @override
  bool validate() {
    return getValidationErrors().isEmpty;
  }

  @override
  List<String> getValidationErrors() {
    final errors = <String>[];

    if (id.isEmpty) {
      errors.add('ID cannot be empty');
    }

    if (name.trim().isEmpty) {
      errors.add('Name cannot be empty');
    }

    if (quantity < 0) {
      errors.add('Quantity cannot be negative');
    }

    if (unit.trim().isEmpty) {
      errors.add('Unit cannot be empty');
    }

    if (costPerUnit < 0) {
      errors.add('Cost per unit cannot be negative');
    }

    if (sellingPricePerUnit != null && sellingPricePerUnit! < 0) {
      errors.add('Selling price per unit cannot be negative');
    }

    if (category.trim().isEmpty) {
      errors.add('Category cannot be empty');
    }

    if (lowStockThreshold < 0) {
      errors.add('Low stock threshold cannot be negative');
    }

    return errors;
  }
}
