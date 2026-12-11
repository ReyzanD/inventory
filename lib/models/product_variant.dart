import 'product.dart';
import '../utils/type_converter.dart';

class ProductVariant {
  final String id;
  final String productId;
  final String name;
  final double priceModifier; // Can be positive or negative
  final List<ProductComponent>
  components; // Optional components specific to this variant

  ProductVariant({
    required this.id,
    required this.productId,
    required this.name,
    required this.priceModifier,
    required this.components,
  });

  // Calculate final price with this variant
  double calculatePrice(double basePrice) {
    return basePrice + priceModifier;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'priceModifier': priceModifier,
      'components': components.map((comp) => comp.toMap()).toList(),
    };
  }

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    return ProductVariant(
      id: TypeConverter.toStringValue(map['id']),
      productId: TypeConverter.toStringValue(map['productId']),
      name: TypeConverter.toStringValue(map['name']),
      priceModifier: TypeConverter.toDouble(map['priceModifier']),
      components:
          (map['components'] as List<dynamic>?)
              ?.map((comp) => ProductComponent.fromMap(comp))
              .toList() ??
          [],
    );
  }
}
