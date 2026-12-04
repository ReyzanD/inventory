import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';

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

    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 720;

    // If there is no data or the total is zero, show a friendly placeholder
    if (categoryValues.isEmpty ||
        categoryValues.values.fold<double>(0, (a, b) => a + b) <= 0) {
      final localizations = AppLocalizations.of(context);
      return Center(
        child: Text(
          localizations?.noDataAvailableForChart ??
              'No data available for chart',
          style: TextStyle(fontSize: 14, color: Colors.grey),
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
                      data['category'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${data['percentage']}% • ${CurrencyUtils.formatRupiah(data['value'] as double)}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );

    // Build pie chart widget
    Widget pieChartWidget = RepaintBoundary(
      child: ExcludeSemantics(
        child: PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: isNarrow ? 32 : 40,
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

    // Layout: pie chart and legend side by side for wide screens, stacked for narrow screens
    if (isNarrow) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 180, child: pieChartWidget),
            const SizedBox(height: 16),
            legendWidget,
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: SizedBox(height: 200, child: pieChartWidget),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: SingleChildScrollView(child: legendWidget),
            ),
          ],
        ),
      );
    }
  }
}
