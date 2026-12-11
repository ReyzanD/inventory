import 'product.dart';
import '../utils/type_converter.dart';

class ProductAddOn {
  final String id;
  final String productId;
  final String name;
  final double price; // Additional price for this add-on
  final List<ProductComponent>
  components; // Optional components specific to this add-on

  ProductAddOn({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.components,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'price': price,
      'components': components.map((comp) => comp.toMap()).toList(),
    };
  }

  factory ProductAddOn.fromMap(Map<String, dynamic> map) {
    return ProductAddOn(
      id: TypeConverter.toStringValue(map['id']),
      productId: TypeConverter.toStringValue(map['productId']),
      name: TypeConverter.toStringValue(map['name']),
      price: TypeConverter.toDouble(map['price']),
      components:
          (map['components'] as List<dynamic>?)
              ?.map((comp) => ProductComponent.fromMap(comp))
              .toList() ??
          [],
    );
  }
}
