import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../services/analytics_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../themes/app_colors.dart';

class ExpiryDateTrackerChart extends StatelessWidget {
  final List<InventoryItem> items;
  final int daysAhead;

  const ExpiryDateTrackerChart({
    super.key,
    required this.items,
    this.daysAhead = 30,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final expiringItems = AnalyticsService.getExpiringItems(items, daysAhead);

    if (expiringItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 40,
              color: context.appColors.success,
            ),
            SizedBox(height: 8),
            Text(
              localizations?.noItemsExpiringInDays(daysAhead) ??
                  'No items expiring in the next $daysAhead days',
              style: TextStyle(fontSize: 14, color: context.appColors.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Take top 10 items expiring soonest
    final topExpiring = expiringItems.take(10).toList();

    List<BarChartGroupData> groups = [];
    List<String> xAxisLabels = [];

    for (int i = 0; i < topExpiring.length; i++) {
      final data = topExpiring[i];
      final item = data['item'] as InventoryItem;
      final daysUntilExpiry = data['daysUntilExpiry'] as int;

      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: daysUntilExpiry.toDouble(),
              color: _getExpiryColor(context, daysUntilExpiry),
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );

      // Truncate long names for display
      final displayName = item.name.length > 10
          ? '${item.name.substring(0, 10)}...'
          : item.name;
      xAxisLabels.add(displayName);
    }

    return Column(
      children: [
        RepaintBoundary(
          child: ExcludeSemantics(
            child: BarChart(
              BarChartData(
                titlesData: FlTitlesData(
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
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
                          // Rotasi ditangani SideTitleWidget supaya tidak
                          // memutar di dalam LayoutBuilder (sumber error layout).
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            angle: -0.5,
                            child: SizedBox(
                              width: 84,
                              child: Text(
                                xAxisLabels[index],
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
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
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final localizations = AppLocalizations.of(context);
                        return Text(
                          '${value.toInt()}${localizations?.daysAbbreviation ?? 'd'}',
                          style: TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: groups,
                maxY:
                    topExpiring.isNotEmpty &&
                        topExpiring.first['daysUntilExpiry'] != null
                    ? ((topExpiring.first['daysUntilExpiry'] as int)
                                  .toDouble() *
                              1.2)
                          .clamp(1.0, 365.0)
                    : 30.0,
                barTouchData: BarTouchData(enabled: false),
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        Builder(
          builder: (context) {
            final localizations = AppLocalizations.of(context);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  context,
                  context.appColors.danger,
                  localizations?.criticalExpiry ?? 'Critical (< 7 days)',
                ),
                SizedBox(width: 16),
                _buildLegendItem(
                  context,
                  context.appColors.warning,
                  localizations?.warningExpiry ?? 'Warning (7-14 days)',
                ),
                SizedBox(width: 16),
                _buildLegendItem(
                  context,
                  context.appColors.info,
                  localizations?.cautionExpiry ?? 'Caution (15-30 days)',
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Color _getExpiryColor(BuildContext context, int daysUntilExpiry) {
    final colors = context.appColors;
    if (daysUntilExpiry < 7) return colors.danger;
    if (daysUntilExpiry < 14) return colors.warning;
    if (daysUntilExpiry < 30) return colors.info;
    return colors.success;
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.appColors.muted),
        ),
      ],
    );
  }
}
