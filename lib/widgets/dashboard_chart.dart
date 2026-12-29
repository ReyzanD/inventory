import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';
import 'inventory/inventory_status_badge.dart';
import '../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

const List<Color> _categoryColors = [
  Colors.blue,
  Colors.green,
  Colors.orange,
  Colors.purple,
  Colors.red,
  Colors.teal,
  Colors.pink,
  Colors.amber,
  Colors.cyan,
  Colors.indigo,
];

/// Horizontal distribution bars showing the inventory value per category.
///
/// Bars scale to the largest category so small categories stay visible, while
/// the percentage label reports the share of the total value.
class DashboardCategoryChart extends StatelessWidget {
  final List<InventoryItem> items;

  const DashboardCategoryChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Group items by category and calculate total value per category
    final Map<String, double> categoryValues = {};

    for (final item in items) {
      categoryValues[item.category] =
          (categoryValues[item.category] ?? 0) + item.totalCost;
    }

    // If there is no data or the total is zero, show a friendly placeholder
    if (categoryValues.isEmpty ||
        categoryValues.values.fold<double>(0, (a, b) => a + b) <= 0) {
      final localizations = AppLocalizations.of(context);
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(
            localizations?.noDataAvailableForChart ??
                'Tidak ada data tersedia untuk grafik',
            style: TextStyle(fontSize: 14, color: context.appColors.muted),
          ),
        ),
      );
    }

    final double total = categoryValues.values.fold<double>(0, (a, b) => a + b);

    // Sort categories by value (descending) for better visualization
    final sortedCategories = categoryValues.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxValue = sortedCategories.first.value;

    return Padding(
      key: const Key('dashboard-category-distribution'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < sortedCategories.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == sortedCategories.length - 1 ? 0 : 12,
              ),
              child: _CategoryDistributionBar(
                key: sortedCategories.length == 1
                    ? const Key('dashboard-category-summary-bar')
                    : Key('dashboard-category-bar-$i'),
                label: inventoryCategoryLabel(sortedCategories[i].key),
                value: sortedCategories[i].value,
                percentage: (sortedCategories[i].value / total) * 100,
                fraction: sortedCategories[i].value / maxValue,
                color: _categoryColors[i % _categoryColors.length],
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryDistributionBar extends StatelessWidget {
  final String label;
  final double value;
  final double percentage;
  final double fraction;
  final Color color;

  const _CategoryDistributionBar({
    super.key,
    required this.label,
    required this.value,
    required this.percentage,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueColor = theme.colorScheme.onSurface;
    final percentageLabel = '${percentage.round()}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              percentageLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: valueColor,
                fontFeatures: _tabularFigures,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              CurrencyUtils.formatRupiah(value),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor,
                fontFeatures: _tabularFigures,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: color,
          ),
        ),
      ],
    );
  }
}
