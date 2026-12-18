import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

class ProductImportPreviewDialog extends StatelessWidget {
  final List<Product> products;

  const ProductImportPreviewDialog({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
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
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appColors.accentSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.upload_file,
                    color: context.appColors.accent,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Import Products Preview',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${products.length} product(s) ready to import',
                        style: TextStyle(fontSize: 14, color: context.appColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.appColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          context,
                          'Total Products',
                          '${products.length}',
                          Icons.inventory_2,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          context,
                          'Categories',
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
                'Categories',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.appColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((category) {
                  final count = categoryCounts[category] ?? 0;
                  return Chip(
                    label: Text('$category ($count)'),
                    backgroundColor: context.appColors.accentSurface,
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            // Products list (scrollable)
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: context.appColors.border),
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
                        style: TextStyle(fontSize: 12, color: context.appColors.muted),
                      ),
                      trailing: Text(
                        CurrencyUtils.formatRupiah(product.sellingPrice),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.appColors.accent,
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
                  '... and ${products.length - 10} more products',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appColors.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Import'),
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
    return Row(
      children: [
        Icon(icon, size: 20, color: context.appColors.muted),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: context.appColors.muted),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.appColors.onSurface,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
