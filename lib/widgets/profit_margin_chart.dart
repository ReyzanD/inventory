import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../services/analytics_service.dart';
import '../l10n/generated/app_localizations.dart';

class ProfitMarginChart extends StatelessWidget {
  final List<InventoryItem> items;

  const ProfitMarginChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final profitData = AnalyticsService.getProfitMarginData(items);

    // Take top 10 items by profit margin
    final topItems = profitData.take(10).toList();

    if (topItems.isEmpty) {
      return Center(
        child: Text(
          localizations?.noProfitMarginDataAvailable ??
              'No profit margin data available',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    List<BarChartGroupData> groups = [];
    List<String> xAxisLabels = [];

    for (int i = 0; i < topItems.length; i++) {
      final data = topItems[i];
      final item = data['item'] as InventoryItem;
      final cost = data['cost'] as double;
      final sellingPrice = data['sellingPrice'] as double;
      final margin = data['margin'] as double;

      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(toY: cost, color: Colors.red[300], width: 8),
            BarChartRodData(
              toY: sellingPrice,
              color: Colors.green[300],
              width: 8,
            ),
            BarChartRodData(toY: margin, color: Colors.blue[300], width: 8),
          ],
          barsSpace: 4,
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
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      'Rp${value.toInt()}',
                      style: TextStyle(fontSize: 10),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: groups,
            maxY: topItems.isNotEmpty
                ? (topItems.first['sellingPrice'] as double) * 1.2
                : 100,
            barTouchData: BarTouchData(enabled: false),
          ),
        ),
      ),
    );
  }
}
