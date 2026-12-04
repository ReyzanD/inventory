import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../widgets/currency_widgets.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import '../screens/inventory_screen.dart';

class DashboardStatCard extends StatefulWidget {
  final String title;
  final dynamic value;
  final IconData icon;
  final Color color;
  final bool isCurrency;
  final VoidCallback? onTap;

  const DashboardStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isCurrency = false,
    this.onTap,
  });

  @override
  State<DashboardStatCard> createState() => _DashboardStatCardState();
}

class _DashboardStatCardState extends State<DashboardStatCard> {
  // Removed animation for better performance

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = [
      widget.color.withValues(alpha: 0.1),
      widget.color.withValues(alpha: 0.05),
    ];

    // Removed animation for better performance
    Widget cardContent = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  widget.color.withValues(alpha: 0.15),
                  widget.color.withValues(alpha: 0.05),
                ]
              : gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.color.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 20),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            if (widget.value is double || widget.value is int)
              widget.isCurrency
                  ? RupiahText(
                      amount: widget.value.toDouble(),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: widget.color,
                        letterSpacing: -0.5,
                      ),
                    )
                  : Text(
                      widget.value.toString(),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: widget.color,
                        letterSpacing: -0.5,
                      ),
                    )
            else
              Text(
                widget.value.toString(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                  letterSpacing: -0.5,
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(20),
          child: cardContent,
        ),
      );
    }

    return cardContent;
  }
}

class DashboardStatsRow extends StatelessWidget {
  final int inventoryItems;
  final int products;
  final double totalValue;
  final int lowStockItems;

  const DashboardStatsRow({
    super.key,
    required this.inventoryItems,
    required this.products,
    required this.totalValue,
    required this.lowStockItems,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isNarrow = MediaQuery.of(context).size.width < 720;

    final cards = [
      DashboardStatCard(
        title: localizations?.inventoryItems ?? 'Inventory Items',
        value: inventoryItems,
        icon: AppIcons.inventory,
        color: Colors.blue,
      ),
      DashboardStatCard(
        title: localizations?.products ?? 'Products',
        value: products,
        icon: AppIcons.product,
        color: Colors.green,
      ),
      DashboardStatCard(
        title: localizations?.totalValue ?? 'Total Value',
        value: totalValue,
        icon: AppIcons.money,
        color: Colors.purple,
        isCurrency: true,
      ),
      DashboardStatCard(
        title: localizations?.lowStock ?? 'Low Stock',
        value: lowStockItems,
        icon: AppIcons.lowStock,
        color: Colors.orange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryScreen(),
              settings: RouteSettings(arguments: {'showLowStockOnly': true}),
            ),
          );
        },
      ),
    ];

    if (isNarrow) {
      return Column(
        children: [
          ...cards.map(
            (c) =>
                Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: cards[0]),
        SizedBox(width: 12),
        Expanded(child: cards[1]),
        SizedBox(width: 12),
        Expanded(child: cards[2]),
        SizedBox(width: 12),
        Expanded(child: cards[3]),
      ],
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Color? accentColor;

  const DashboardCard({
    super.key,
    required this.title,
    required this.child,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = accentColor ?? Theme.of(context).primaryColor;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 12,
            offset: Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class DashboardInventoryStatusItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final dynamic value;
  final Color color;

  const DashboardInventoryStatusItem({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
          if (value is double || value is int)
            RupiahText(
              amount: value.toDouble(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            )
          else
            Text(
              value.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
        ],
      ),
    );
  }
}

class DashboardFinancialSummaryItem extends StatelessWidget {
  final String title;
  final dynamic value;
  final Color color;
  final String? tooltip;

  const DashboardFinancialSummaryItem({
    super.key,
    required this.title,
    required this.value,
    required this.color,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
          if (value is double || value is int)
            RupiahText(
              amount: value.toDouble(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            )
          else
            Text(
              value.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
        ],
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: content);
    }

    return content;
  }
}

class DashboardTopInventoryItems extends StatelessWidget {
  final List<InventoryItem> items;

  const DashboardTopInventoryItems({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    // Sort by quantity in descending order
    final sortedItems = [...items]
      ..sort((a, b) => b.quantity.compareTo(a.quantity));

    return Column(
      children: sortedItems.take(5).map((item) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  item.name,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                child: Text(
                  '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit}',
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text(
                  CurrencyUtils.formatRupiahWithDecimals(item.totalCost),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class DashboardTopProducts extends StatelessWidget {
  final List<Product> products;
  final List<InventoryItem> inventoryItems;

  const DashboardTopProducts({
    super.key,
    required this.products,
    required this.inventoryItems,
  });

  double _calculateProductCogs(Product product, List<InventoryItem> items) {
    double totalCogs = 0.0;

    // Create a map of inventory items for quick lookup
    Map<String, InventoryItem> inventoryMap = {};
    for (final item in items) {
      inventoryMap[item.id] = item;
    }

    for (final component in product.components) {
      final inventoryItem = inventoryMap[component.inventoryItemId];
      if (inventoryItem != null) {
        // Need to handle unit conversions here
        double conversionFactor = _getConversionFactor(
          inventoryItem.unit,
          component.unit,
        );
        double costForThisComponent =
            (component.quantityNeeded / conversionFactor) *
            inventoryItem.costPerUnit;
        totalCogs += costForThisComponent;
      }
    }

    return totalCogs;
  }

  // Simple conversion factor - could be expanded to handle more complex conversions
  double _getConversionFactor(String inventoryUnit, String componentUnit) {
    // Standard conversions
    if (inventoryUnit == 'kg' && componentUnit == 'g') {
      return 1000.0; // 1kg = 1000g
    }
    if (inventoryUnit == 'g' && componentUnit == 'kg') {
      return 0.001; // 1g = 0.001kg
    }
    if (inventoryUnit == 'kg' && componentUnit == 'mg') {
      return 1000000.0; // 1kg = 1000000mg
    }
    if (inventoryUnit == 'g' && componentUnit == 'mg') {
      return 1000.0; // 1g = 1000mg
    }
    if (inventoryUnit == 'L' && componentUnit == 'ml') {
      return 1000.0; // 1L = 1000ml
    }
    if (inventoryUnit == 'ml' && componentUnit == 'L') {
      return 0.001; // 1ml = 0.001L
    }

    // Same units
    if (inventoryUnit == componentUnit) return 1.0;

    // Default: assume same units if not specified
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    // Just show top 5 products
    return Column(
      children: products.take(5).map((product) {
        final cogs = _calculateProductCogs(product, inventoryItems);
        final profit = product.sellingPrice - cogs;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  product.name,
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                child: Text(
                  CurrencyUtils.formatRupiahWithDecimals(product.sellingPrice),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text(
                  CurrencyUtils.formatRupiahWithDecimals(profit),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: profit >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
