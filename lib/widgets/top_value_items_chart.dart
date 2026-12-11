import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../services/analytics_service.dart';
import '../l10n/generated/app_localizations.dart';

class TopValueItemsChart extends StatelessWidget {
  final List<InventoryItem> items;

  const TopValueItemsChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final topValueItems = AnalyticsService.getTopValueItems(items, 10);

    if (topValueItems.isEmpty) {
      return Center(
        child: Text(
          localizations?.noInventoryValueDataAvailable ??
              'No inventory value data available',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    List<BarChartGroupData> groups = [];
    List<String> xAxisLabels = [];

    for (int i = 0; i < topValueItems.length; i++) {
      final item = topValueItems[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: item.totalCost,
              color: _getValueColor(
                item.totalCost,
                topValueItems.first.totalCost,
              ),
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );

      // Truncate long names for display
      final displayName = item.name.length > 12
          ? '${item.name.substring(0, 12)}...'
          : item.name;
      xAxisLabels.add(displayName);
    }

    return RepaintBoundary(
      child: ExcludeSemantics(
        child: BarChart(
          BarChartData(
            titlesData: FlTitlesData(
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    int index = value.toInt();
                    if (index >= 0 && index < xAxisLabels.length) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Transform.rotate(
                              angle: -0.5,
                              child: SizedBox(
                                width: constraints.maxWidth,
                                child: Text(
                                  xAxisLabels[index],
                                  style: TextStyle(fontSize: 9),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  getTitlesWidget: (value, meta) {
                    if (value >= 1000) {
                      return Text(
                        'Rp${(value / 1000).toStringAsFixed(1)}k',
                        style: TextStyle(fontSize: 9),
                      );
                    }
                    return Text(
                      'Rp${value.toInt()}',
                      style: TextStyle(fontSize: 9),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: groups,
            maxY: topValueItems.isNotEmpty
                ? topValueItems.first.totalCost * 1.2
                : 100,
            barTouchData: BarTouchData(enabled: false),
          ),
        ),
      ),
    );
  }

  Color _getValueColor(double value, double maxValue) {
    final ratio = value / maxValue;
    if (ratio > 0.7) return Colors.purple;
    if (ratio > 0.4) return Colors.blue;
    if (ratio > 0.2) return Colors.teal;
    return Colors.green;
  }
}
