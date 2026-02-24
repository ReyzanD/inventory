import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';

class ProductSelectionDialog extends StatelessWidget {
  final List<Product> products;
  final Product? currentProduct;
  final String itemName;

  const ProductSelectionDialog({
    Key? key,
    required this.products,
    this.currentProduct,
    required this.itemName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Product'),
          if (itemName.isNotEmpty)
            Text(
              'For: $itemName',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: products.isEmpty
            ? const Center(child: Text('No products available'))
            : ListView.builder(
                shrinkWrap: true,
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final isSelected = currentProduct?.id == product.id;

                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  final selectedColor = isDark
                      ? Color(
                          0xFF34D399,
                        ) // Emerald-400 - lighter green for dark theme
                      : Theme.of(context).primaryColor;

                  return ListTile(
                    leading: Icon(
                      isSelected ? AppIcons.success : AppIcons.info,
                      color: isSelected
                          ? selectedColor
                          : (isDark ? Colors.white60 : Colors.grey),
                    ),
                    title: Text(product.name),
                    subtitle: Text(
                      '${CurrencyUtils.formatRupiah(product.sellingPrice)} • ${product.category}',
                    ),
                    onTap: () => Navigator.pop(context, product),
                    selected: isSelected,
                    selectedTileColor: isDark
                        ? selectedColor.withOpacity(0.2)
                        : selectedColor.withOpacity(0.1),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
