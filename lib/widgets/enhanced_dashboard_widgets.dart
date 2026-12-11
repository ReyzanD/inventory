import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/inventory_item.dart';
import '../models/extensions/inventory_item_extensions.dart';
import '../l10n/generated/app_localizations.dart';
import '../screens/inventory_screen.dart';
import '../utils/currency_utils.dart';

class EnhancedStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final Color? backgroundColor;
  final Color? textColor;

  const EnhancedStatsCard({
    super.key,
    required this.title,
    required this.value,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EnhancedStatsRow extends StatelessWidget {
  final int totalItems;
  final double totalValue;
  final int totalProducts;
  final int lowStockItems;

  const EnhancedStatsRow({
    super.key,
    required this.totalItems,
    required this.totalValue,
    required this.totalProducts,
    required this.lowStockItems,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: EnhancedStatsCard(
            title: localizations?.totalItems ?? 'Total Items',
            value: totalItems.toString(),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: EnhancedStatsCard(
            title: localizations?.totalValue ?? 'Total Value',
            value: 'Rp${totalValue.toStringAsFixed(0)}',
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: EnhancedStatsCard(
            title: localizations?.totalProducts ?? 'Total Products',
            value: totalProducts.toString(),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: EnhancedStatsCard(
            title: localizations?.lowStock ?? 'Low Stock',
            value: lowStockItems.toString(),
            backgroundColor: lowStockItems > 0 ? Colors.red[50] : null,
            textColor: lowStockItems > 0 ? Colors.red : null,
          ),
        ),
      ],
    );
  }
}

class EnhancedInventoryLevelsChart extends StatelessWidget {
  final List<InventoryItem> items;

  const EnhancedInventoryLevelsChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Take top 10 items with highest quantity for bar chart
    final sortedItems = [...items]
      ..sort((a, b) => b.quantity.compareTo(a.quantity))
      ..removeRange(10, items.length > 10 ? items.length - 10 : 0);

    List<BarChartGroupData> groups = [];
    List<String> xAxisLabels = [];

    for (int i = 0; i < sortedItems.length; i++) {
      final item = sortedItems[i];
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: item.quantity,
              color: _getQuantityColor(item),
              width: 10,
            ),
          ],
        ),
      );
      xAxisLabels.add(item.name);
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
                                  style: TextStyle(fontSize: 10),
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
                sideTitles: SideTitles(showTitles: true, reservedSize: 30),
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: groups,
            maxY: sortedItems.isNotEmpty
                ? (sortedItems.first.quantity * 1.2)
                : 10,
          ),
        ),
      ),
    );
  }

  Color _getQuantityColor(InventoryItem item) {
    if (item.isLowStock) return Colors.red;
    if (item.quantity < item.lowStockThreshold * 5) return Colors.orange;
    return Colors.green;
  }
}

class EnhancedLowStockList extends StatelessWidget {
  final List<InventoryItem> items;

  const EnhancedLowStockList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final lowStockItems = items.where((item) => item.isLowStock).toList();

    if (lowStockItems.isEmpty) {
      final localizations = AppLocalizations.of(context);
      return Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.check_circle_outline, size: 40, color: Colors.green),
            SizedBox(height: 8),
            Text(
              localizations?.allItemsInGoodStock ?? 'All items in good stock!',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        itemCount: lowStockItems.length > 5 ? 5 : lowStockItems.length,
        itemBuilder: (context, index) {
          final item = lowStockItems[index];
          return ListTile(
            dense: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) =>
                      const InventoryScreen(initialShowLowStockOnly: true),
                ),
              );
            },
            leading: Icon(Icons.warning, color: Colors.orange),
            title: Text(
              item.name,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit}',
              style: TextStyle(fontSize: 10),
            ),
            trailing: Text(
              '< ${CurrencyUtils.formatQuantity(item.lowStockThreshold)} '
              '${item.unit}',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          );
        },
      ),
    );
  }
}
