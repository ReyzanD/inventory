import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';

class ProductAssignmentDialog extends StatefulWidget {
  final List<Product> products;

  const ProductAssignmentDialog({
    Key? key,
    required this.products,
  }) : super(key: key);

  @override
  _ProductAssignmentDialogState createState() => _ProductAssignmentDialogState();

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
            : ListView.builder(
                shrinkWrap: true,
                itemCount: widget.products.length,
                itemBuilder: (context, index) {
                  final product = widget.products[index];
                  final isSelected = _selectedProduct?.id == product.id;

                  return RadioListTile<Product>(
                    title: Text(product.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price: ${CurrencyUtils.formatRupiah(product.sellingPrice)}'),
                        Text('Category: ${product.category}'),
                      ],
                    ),
                    value: product,
                    groupValue: _selectedProduct,
                    onChanged: (Product? value) {
                      setState(() {
                        _selectedProduct = value;
                      });
                    },
                    selected: isSelected,
                  );
                },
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

