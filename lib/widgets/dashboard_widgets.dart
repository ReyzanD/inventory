import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../services/inventory_cost_service.dart';
import '../widgets/currency_widgets.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import 'financial/financial_tooltips.dart';
import '../screens/inventory_screen.dart';
import '../themes/app_colors.dart';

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
    // Warna aksen kategoris (ungu, biru) terlalu gelap di tema malam;
    // terangkan khusus untuk ikon dan angka, latar tetap memakai warna asli.
    final foreground = isDark
        ? Color.lerp(widget.color, Colors.white, 0.45)!
        : widget.color;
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: foreground, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withValues(alpha: 0.72),
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.onTap != null)
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: foreground.withValues(alpha: 0.8),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.value is double || widget.value is int)
              widget.isCurrency
                  ? RupiahText(
                      amount: widget.value.toDouble(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: foreground,
                        letterSpacing: -0.4,
                      ),
                    )
                  : Text(
                      widget.value.toString(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: foreground,
                        letterSpacing: -0.4,
                      ),
                    )
            else
              Text(
                widget.value.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                  letterSpacing: -0.4,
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
        key: const Key('dashboard-kpi-inventory'),
        title: localizations?.inventoryItems ?? 'Item Inventori',
        value: inventoryItems,
        icon: AppIcons.inventory,
        color: Colors.blue,
      ),
      DashboardStatCard(
        key: const Key('dashboard-kpi-products'),
        title: localizations?.products ?? 'Produk',
        value: products,
        icon: AppIcons.product,
        color: Colors.green,
      ),
      DashboardStatCard(
        key: const Key('dashboard-kpi-total-value'),
        title: localizations?.totalValue ?? 'Total Nilai',
        value: totalValue,
        icon: AppIcons.money,
        color: Colors.purple,
        isCurrency: true,
      ),
      DashboardStatCard(
        key: const Key('dashboard-kpi-low-stock'),
        title: localizations?.lowStock ?? 'Stok Rendah',
        value: lowStockItems,
        icon: AppIcons.lowStock,
        color: Colors.orange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const InventoryScreen(initialShowLowStockOnly: true),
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
        const SizedBox(width: 16),
        Expanded(child: cards[1]),
        const SizedBox(width: 16),
        Expanded(child: cards[2]),
        const SizedBox(width: 16),
        Expanded(child: cards[3]),
      ],
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Color? accentColor;
  final Widget? trailing;

  const DashboardCard({
    super.key,
    required this.title,
    required this.child,
    this.accentColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = accentColor ?? context.appColors.accent;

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
            offset: const Offset(0, 3),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 22,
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
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
            const SizedBox(height: 16),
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

/// Consolidated financial overview + period inventory cost breakdown.
class DashboardFinancialCostSummary extends StatelessWidget {
  final double totalInventoryCost;
  final double potentialRevenue;
  final List<InventoryItem> items;

  /// HPP penjualan periode berjalan; null menyembunyikan baris HPP.
  final double? cogs;

  /// Laba kotor (pendapatan penjualan - HPP); null menyembunyikan barisnya.
  final double? grossProfit;

  /// Jumlah produk aktif beresep yang ikut dihitung; 0 berarti hanya stok retail.
  final int activeRecipeProductCount;

  /// True bila alokasi memakai fallback greedy karena belum ada riwayat penjualan.
  final bool usedGreedyFallback;

  const DashboardFinancialCostSummary({
    super.key,
    required this.totalInventoryCost,
    required this.potentialRevenue,
    required this.items,
    this.cogs,
    this.grossProfit,
    this.activeRecipeProductCount = 0,
    this.usedGreedyFallback = false,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final potentialProfit = potentialRevenue - totalInventoryCost;
    final marginPercent = totalInventoryCost > 0
        ? (potentialProfit / totalInventoryCost) * 100
        : 0.0;
    final isPositiveMargin = potentialProfit >= 0;

    final todayCost = InventoryCostService.getTodayCost(items);
    final weekCost = InventoryCostService.getThisWeekCost(items);
    final monthCost = InventoryCostService.getThisMonthCost(items);
    final yearCost = InventoryCostService.getThisYearCost(items);

    final marginBg = isPositiveMargin
        ? (isDark ? const Color(0x2E10B981) : const Color(0xFFD1FAE5))
        : (isDark ? const Color(0x33EF4444) : const Color(0xFFFEE2E2));
    final marginFg = isPositiveMargin
        ? (isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46))
        : (isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B));

    final periodItems = [
      (
        label: localizations?.today ?? 'Hari Ini',
        amount: todayCost,
        color: Colors.blue,
      ),
      (
        label: localizations?.thisWeek ?? 'Minggu Ini',
        amount: weekCost,
        color: Colors.green,
      ),
      (
        label: localizations?.thisMonth ?? 'Bulan Ini',
        amount: monthCost,
        color: Colors.orange,
      ),
      (
        label: localizations?.thisYear ?? 'Tahun Ini',
        amount: yearCost,
        color: Colors.purple,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardFinancialSummaryItem(
          title: localizations?.totalInventoryCost ?? 'Total Biaya Inventori',
          value: totalInventoryCost,
          color: Colors.blue,
          tooltip: localizations?.currentInventoryValueTooltip,
        ),
        const Divider(height: 14),
        DashboardFinancialSummaryItem(
          title: localizations?.potentialRevenue ?? 'Pendapatan Potensial',
          value: potentialRevenue,
          color: Colors.green,
          tooltip: localizations?.potentialRevenueTooltip,
        ),
        const Divider(height: 14),
        Tooltip(
          message: activeRecipeProductCount > 0
              ? (usedGreedyFallback
                    ? 'Belum ada riwayat penjualan, memakai estimasi margin tertinggi'
                    : 'Estimasi berdasarkan resep produk aktif ($activeRecipeProductCount produk) dan penjualan 30 hari terakhir')
              : (localizations?.potentialProfitTooltip ??
                    'Keuntungan potensial = Pendapatan Potensial - Total Biaya Inventori'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.purple,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations?.potentialProfit ?? 'Keuntungan Potensial',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
                Container(
                  key: const Key('dashboard-margin-pill'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: marginBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${isPositiveMargin ? '+' : ''}${marginPercent.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: marginFg,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                RupiahText(
                  amount: potentialProfit,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (cogs != null) ...[
          const Divider(height: 14),
          DashboardFinancialSummaryItem(
            title: 'HPP Penjualan Hari Ini',
            value: cogs!,
            color: context.appColors.danger,
            tooltip: FinancialTooltips.cogs(AppLocalizations.of(context)),
          ),
        ],
        if (grossProfit != null) ...[
          const Divider(height: 14),
          DashboardFinancialSummaryItem(
            title: 'Laba Kotor Hari Ini',
            value: grossProfit!,
            color: grossProfit! >= 0
                ? context.appColors.success
                : context.appColors.danger,
            tooltip: FinancialTooltips.grossProfit(
              AppLocalizations.of(context),
            ),
          ),
        ],
        const Divider(height: 22),
        Text(
          'Biaya Pembelian per Periode',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final isFourColumns = constraints.maxWidth >= 440;
            if (isFourColumns) {
              return Row(
                children: [
                  for (int i = 0; i < periodItems.length; i++) ...[
                    Expanded(
                      child: _PeriodCostTile(
                        label: periodItems[i].label,
                        amount: periodItems[i].amount,
                        color: periodItems[i].color,
                        isDark: isDark,
                      ),
                    ),
                    if (i < periodItems.length - 1) const SizedBox(width: 10),
                  ],
                ],
              );
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _PeriodCostTile(
                        label: periodItems[0].label,
                        amount: periodItems[0].amount,
                        color: periodItems[0].color,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PeriodCostTile(
                        label: periodItems[1].label,
                        amount: periodItems[1].amount,
                        color: periodItems[1].color,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _PeriodCostTile(
                        label: periodItems[2].label,
                        amount: periodItems[2].amount,
                        color: periodItems[2].color,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PeriodCostTile(
                        label: periodItems[3].label,
                        amount: periodItems[3].amount,
                        color: periodItems[3].color,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PeriodCostTile extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isDark;

  const _PeriodCostTile({
    required this.label,
    required this.amount,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyUtils.formatRupiah(amount),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class DashboardTopInventoryItems extends StatelessWidget {
  final List<InventoryItem> items;

  const DashboardTopInventoryItems({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    final headerBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade50;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: isDark ? Colors.white70 : Colors.grey[700],
    );

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'Belum ada item inventori',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
        ),
      );
    }

    // Sort by quantity in descending order
    final sortedItems = [...items]
      ..sort((a, b) => b.quantity.compareTo(a.quantity));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: headerBg,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text('Nama Bahan', style: headerStyle),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Stok',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'Total Nilai',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
              ],
            ),
          ),
          ...sortedItems.take(5).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: index < 4 && index < sortedItems.length - 1
                    ? Border(bottom: BorderSide(color: borderColor))
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      CurrencyUtils.formatRupiah(item.totalCost),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    final headerBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade50;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: isDark ? Colors.white70 : Colors.grey[700],
    );

    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'Belum ada produk',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
        ),
      );
    }

    final topProducts = products.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: headerBg,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text('Nama Produk', style: headerStyle),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Harga Jual',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'Estimasi Laba',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
              ],
            ),
          ),
          ...topProducts.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            final cogs = _calculateProductCogs(product, inventoryItems);
            final profit = product.sellingPrice - cogs;
            final profitColor = profit >= 0
                ? context.appColors.success
                : context.appColors.danger;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: index < topProducts.length - 1
                    ? Border(bottom: BorderSide(color: borderColor))
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      CurrencyUtils.formatRupiah(product.sellingPrice),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      CurrencyUtils.formatRupiah(profit),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: profitColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Produk terlaris dari jumlah unit terjual 30 hari terakhir.
///
/// [salesMix] berisi jumlah unit per productId. Produk tanpa penjualan tidak
/// ditampilkan supaya daftar ini benar-benar menjawab "apa yang laku".
class DashboardBestSellers extends StatelessWidget {
  final List<Product> products;
  final Map<String, int> salesMix;

  const DashboardBestSellers({
    super.key,
    required this.products,
    this.salesMix = const {},
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    final headerBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade50;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: isDark ? Colors.white70 : Colors.grey[700],
    );

    final bestSellers =
        products.where((product) => (salesMix[product.id] ?? 0) > 0).toList()
          ..sort(
            (a, b) =>
                (salesMix[b.id] ?? 0).compareTo(salesMix[a.id] ?? 0),
          );

    if (bestSellers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'Belum ada penjualan produk dalam 30 hari terakhir',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
        ),
      );
    }

    final top = bestSellers.take(5).toList();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: headerBg,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text('Nama Produk', style: headerStyle),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Terjual',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    'Estimasi Nilai',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
              ],
            ),
          ),
          ...top.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            final units = salesMix[product.id] ?? 0;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: index < top.length - 1
                    ? Border(bottom: BorderSide(color: borderColor))
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      '${index + 1}. ${product.name}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      '$units',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      CurrencyUtils.formatRupiah(units * product.sellingPrice),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
