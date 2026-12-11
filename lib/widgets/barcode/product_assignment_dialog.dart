import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';

class ProductAssignmentDialog extends StatefulWidget {
  final List<Product> products;

  const ProductAssignmentDialog({super.key, required this.products});

  @override
  State<ProductAssignmentDialog> createState() =>
      _ProductAssignmentDialogState();

  static Future<Product?> show(BuildContext context, List<Product> products) {
    return showDialog<Product>(
      context: context,
      builder: (context) => ProductAssignmentDialog(products: products),
    );
  }
}

class _ProductAssignmentDialogState extends State<ProductAssignmentDialog> {
  Product? _selectedProduct;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Assign Barcode to Product'),
      content: SizedBox(
        width: double.maxFinite,
        child: widget.products.isEmpty
            ? Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No products without barcode found.',
                  textAlign: TextAlign.center,
                ),
              )
            : RadioGroup<Product>(
                groupValue: _selectedProduct,
                onChanged: (value) {
                  setState(() {
                    _selectedProduct = value;
                  });
                },
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.products.length,
                  itemBuilder: (context, index) {
                    final product = widget.products[index];
                    final isSelected = _selectedProduct?.id == product.id;

                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final selectedColor = isDark
                        ? Color(
                            0xFF34D399,
                          ) // Emerald-400 - lighter green for dark theme
                        : Theme.of(context).primaryColor;

                    return RadioListTile<Product>(
                      title: Text(product.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price: ${CurrencyUtils.formatRupiah(product.sellingPrice)}',
                          ),
                          Text('Category: ${product.category}'),
                        ],
                      ),
                      value: product,
                      selected: isSelected,
                      activeColor: selectedColor,
                      selectedTileColor: isDark
                          ? selectedColor.withValues(alpha: 0.2)
                          : selectedColor.withValues(alpha: 0.1),
                    );
                  },
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedProduct != null
              ? () => Navigator.of(context).pop(_selectedProduct)
              : null,
          child: Text('Assign'),
        ),
      ],
    );
  }
}
