import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';
import 'inventory/inventory_status_badge.dart';
import '../themes/app_colors.dart';

class DashboardCategoryChart extends StatelessWidget {
  final List<InventoryItem> items;

  const DashboardCategoryChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Group items by category and calculate total value per category
    Map<String, double> categoryValues = {};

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

    // Prepare data for pie chart and legend
    List<PieChartSectionData> sections = [];
    List<Map<String, dynamic>> legendData = [];
    int index = 0;
    final colors = [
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

    // Calculate total once to avoid division by zero and NaN values
    final double total = categoryValues.values.fold<double>(0, (a, b) => a + b);

    // Sort categories by value (descending) for better visualization
    final sortedCategories = categoryValues.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Satu kategori berarti donut selalu 100% dan tidak menambah informasi.
    // Tampilkan ringkasan ramping agar kartu tidak makan ruang vertikal.
    if (sortedCategories.length == 1) {
      return _buildSingleCategorySummary(context, sortedCategories.first);
    }

    for (var entry in sortedCategories) {
      final category = entry.key;
      final value = entry.value;
      final color = colors[index % colors.length];
      final percentage = ((value / total) * 100).round();

      sections.add(
        PieChartSectionData(
          color: color,
          value: value,
          title: '$percentage%',
          radius: 50,
          titleStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );

      legendData.add({
        'category': category,
        'value': value,
        'percentage': percentage,
        'color': color,
      });

      index++;
    }

    // Build legend widget
    Widget legendWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: legendData.map((data) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: data['color'] as Color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inventoryCategoryLabel(data['category'] as String),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${data['percentage']}% • ${CurrencyUtils.formatRupiah(data['value'] as double)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.appColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 340;
        final pieChartWidget = RepaintBoundary(
          child: ExcludeSemantics(
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: isNarrow ? 30 : 36,
                sectionsSpace: 2,
                startDegreeOffset: 0,
                pieTouchData: PieTouchData(
                  enabled:
                      false, // Disable touch interactions to prevent mouse tracker errors
                ),
              ),
            ),
          ),
        );

        if (isNarrow) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 170, child: pieChartWidget),
                const SizedBox(height: 14),
                legendWidget,
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 1,
                child: SizedBox(height: 190, child: pieChartWidget),
              ),
              const SizedBox(width: 16),
              Expanded(flex: 1, child: legendWidget),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSingleCategorySummary(
    BuildContext context,
    MapEntry<String, double> entry,
  ) {
    final theme = Theme.of(context);
    final valueColor = theme.colorScheme.onSurface;
    final label = inventoryCategoryLabel(entry.key);
    final barColor = Colors.blue;

    return Padding(
      key: const Key('dashboard-category-summary-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: barColor,
                  shape: BoxShape.circle,
                ),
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
                '100%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                CurrencyUtils.formatRupiah(entry.value),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(height: 8, color: barColor),
          ),
        ],
      ),
    );
  }
}
