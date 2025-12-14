import '../product.dart';
import '../../utils/currency_utils.dart';

extension ProductExtensions on Product {
  /// Get formatted selling price as currency string
  String get formattedSellingPrice => CurrencyUtils.formatRupiah(sellingPrice);

  /// Check if product has components
  bool get hasComponents => components.isNotEmpty;

  /// Get number of components
  int get componentCount => components.length;

  /// Get formatted date created
  String get formattedDateCreated {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[dateCreated.month - 1]} ${dateCreated.day}, ${dateCreated.year}';
  }
}

