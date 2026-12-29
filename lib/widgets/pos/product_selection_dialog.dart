import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

class ProductSelectionDialog extends StatelessWidget {
  final List<Product> products;
  final Product? currentProduct;
  final String itemName;

  const ProductSelectionDialog({
    super.key,
    required this.products,
    this.currentProduct,
    required this.itemName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final muted = theme.colorScheme.onSurfaceVariant;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n?.selectProductTitle ?? 'Pilih Produk'),
          if (itemName.isNotEmpty)
            Text(
              l10n?.selectProductFor(itemName) ?? 'Untuk: $itemName',
              style: TextStyle(fontSize: 13, color: muted),
            ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: products.isEmpty
            ? Center(
                child: Text(
                  l10n?.noProductsAvailable ?? 'Tidak ada produk tersedia',
                  style: TextStyle(fontSize: 14, color: muted),
                ),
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
                      color: isSelected ? colors.accent : muted,
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${CurrencyUtils.formatRupiah(product.sellingPrice)} • ${product.category}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    onTap: () => Navigator.pop(context, product),
                    selected: isSelected,
                    selectedTileColor: colors.accentSurface,
                  );
                },
              ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: () => Navigator.pop(context),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
      ],
    );
  }
}
