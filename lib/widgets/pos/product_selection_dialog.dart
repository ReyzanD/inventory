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
            ? const Center(
                child: Text('No products available'),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final isSelected = currentProduct?.id == product.id;
                  
                  return ListTile(
                    leading: Icon(
                      isSelected ? AppIcons.success : AppIcons.info,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ),
                    title: Text(product.name),
                    subtitle: Text(
                      '${CurrencyUtils.formatRupiah(product.sellingPrice)} • ${product.category}',
                    ),
                    onTap: () => Navigator.pop(context, product),
                    selected: isSelected,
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

