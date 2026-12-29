import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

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
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n?.assignBarcodeTitle ?? 'Assign Barcode to Product'),
      content: SizedBox(
        width: double.maxFinite,
        child: widget.products.isEmpty
            ? Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  l10n?.noProductsWithoutBarcode ??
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
                    final selectedColor = context.appColors.accent;

                    return RadioListTile<Product>(
                      title: Text(product.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.productPriceLine(
                                  CurrencyUtils.formatRupiah(product.sellingPrice),
                                ) ??
                                'Price: ${CurrencyUtils.formatRupiah(product.sellingPrice)}',
                          ),
                          Text(
                            l10n?.productCategoryLine(product.category) ??
                                'Category: ${product.category}',
                          ),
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
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedProduct != null
              ? () => Navigator.of(context).pop(_selectedProduct)
              : null,
          child: Text(l10n?.assignAction ?? 'Assign'),
        ),
      ],
    );
  }
}
