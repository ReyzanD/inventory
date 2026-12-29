import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class ProductImportPreviewDialog extends StatelessWidget {
  final List<Product> products;

  const ProductImportPreviewDialog({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // Get unique categories
    final categories = products.map((p) => p.category).toSet().toList();
    categories.sort();

    // Count products by category
    final categoryCounts = <String, int>{};
    for (final product in products) {
      categoryCounts[product.category] =
          (categoryCounts[product.category] ?? 0) + 1;
    }

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.appColors.accentSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.upload_file,
                    color: context.appColors.accent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.importProductsPreviewTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.importProductsReady('${products.length}'),
                        style: TextStyle(
                          fontSize: 13,
                          color: muted,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.importProductsSummary,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          context,
                          l10n.importProductsTotalLabel,
                          '${products.length}',
                          Icons.inventory_2,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          context,
                          l10n.importProductsCategoriesLabel,
                          '${categories.length}',
                          Icons.category,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Categories breakdown
            if (categories.isNotEmpty) ...[
              Text(
                l10n.importProductsCategoriesLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((category) {
                  final count = categoryCounts[category] ?? 0;
                  return Chip(
                    label: Text(
                      l10n.importProductsCategoryChip(category, '$count'),
                      style: const TextStyle(fontSize: 13),
                    ),
                    backgroundColor: context.appColors.accentSurface,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            // Products list (scrollable)
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: products.length > 10 ? 10 : products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        backgroundColor: context.appColors.accentSurface,
                        child: Icon(
                          Icons.shopping_bag,
                          size: 20,
                          color: context.appColors.accent,
                        ),
                      ),
                      title: Text(
                        product.name,
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: Text(
                        product.category,
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                      trailing: Text(
                        CurrencyUtils.formatRupiah(product.sellingPrice),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.appColors.accent,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (products.length > 10)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.importMoreProducts('${products.length - 10}'),
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: 40,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l10n.importAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(icon, size: 20, color: muted),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: muted)),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFeatures: _tabularFigures,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
