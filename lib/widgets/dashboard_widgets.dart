import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
import '../utils/unit_format.dart';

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // Warna aksen kategoris (ungu, biru) terlalu gelap di tema malam;
    // terangkan khusus untuk ikon, latar tetap memakai warna asli. Nilai KPI
    // selalu memakai satu warna teks kontras tinggi di kedua tema.
    final foreground = isDark
        ? Color.lerp(widget.color, colorScheme.onSurface, 0.45)!
        : widget.color;
    final valueColor = colorScheme.onSurface;
    final labelColor = colorScheme.onSurfaceVariant;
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
                      color: labelColor,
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
                          color: valueColor,
                          letterSpacing: -0.4,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      )
                    : Text(
                        widget.value.toString(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: valueColor,
                          letterSpacing: -0.4,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      )
            else
              Text(
                widget.value.toString(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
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
    final colors = context.appColors;
    final accent = accentColor ?? colors.accent;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.shadow.withValues(alpha: isDark ? 0.25 : 0.04),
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
    final marginLabel = marginPercent.abs() >= 1000
        ? NumberFormat('#,##0', 'id_ID').format(marginPercent)
        : marginPercent.toStringAsFixed(1);

    final todayCost = InventoryCostService.getTodayCost(items);
    final weekCost = InventoryCostService.getThisWeekCost(items);
    final monthCost = InventoryCostService.getThisMonthCost(items);
    final yearCost = InventoryCostService.getThisYearCost(items);

    final colors = context.appColors;
    final marginBg = isPositiveMargin
        ? colors.successSurface
        : colors.dangerSurface;
    final marginFg = isPositiveMargin ? colors.success : colors.danger;

    final theme = Theme.of(context);
    final sectionStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final hasTodaySection = cogs != null || grossProfit != null;

    final periodItems = [
      (
        id: 'today',
        label: localizations?.today ?? 'Hari Ini',
        amount: todayCost,
      ),
      (
        id: 'week',
        label: localizations?.thisWeek ?? 'Minggu Ini',
        amount: weekCost,
      ),
      (
        id: 'month',
        label: localizations?.thisMonth ?? 'Bulan Ini',
        amount: monthCost,
      ),
      (
        id: 'year',
        label: localizations?.thisYear ?? 'Tahun Ini',
        amount: yearCost,
      ),
    ];

    Widget periodTile(int index) => _PeriodCostTile(
      id: periodItems[index].id,
      label: periodItems[index].label,
      amount: periodItems[index].amount,
      isDark: isDark,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations?.valuationAndPotentialTitle ?? 'Valuasi & Potensi',
          key: const Key('dashboard-potential-section'),
          style: sectionStyle,
        ),
        const SizedBox(height: 4),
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
                    ? (localizations?.potentialFallbackTooltip ??
                          'Belum ada riwayat penjualan, memakai estimasi margin tertinggi')
                    : (localizations?.potentialEstimateTooltip(
                            '$activeRecipeProductCount',
                          ) ??
                          'Estimasi berdasarkan resep produk aktif ($activeRecipeProductCount produk) dan penjualan 30 hari terakhir'))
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
                    '${isPositiveMargin ? '+' : ''}$marginLabel%',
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
        if (hasTodaySection) ...[
          const Divider(height: 22),
          Text(
            localizations?.todayPerformanceTitle ?? 'Performa Hari Ini',
            key: const Key('dashboard-today-section'),
            style: sectionStyle,
          ),
          const SizedBox(height: 4),
          if (cogs != null)
            DashboardFinancialSummaryItem(
              title:
                  localizations?.todayCogsTitle ?? 'HPP Penjualan Hari Ini',
              value: cogs!,
              color: context.appColors.danger,
              tooltip: FinancialTooltips.cogs(AppLocalizations.of(context)),
            ),
          if (cogs != null && grossProfit != null) const Divider(height: 14),
          if (grossProfit != null)
            DashboardFinancialSummaryItem(
              title:
                  localizations?.todayGrossProfitTitle ??
                  'Laba Kotor Hari Ini',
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
          localizations?.purchaseCostByPeriodTitle ??
              'Biaya Pembelian per Periode',
          style: sectionStyle,
        ),
        const SizedBox(height: 10),
        // Tanpa LayoutBuilder agar widget aman diukur oleh IntrinsicHeight
        // pada baris kartu dashboard. Ambang memakai lebar layar.
        if (MediaQuery.sizeOf(context).width >= 720)
          Row(
            children: [
              for (int i = 0; i < periodItems.length; i++) ...[
                Expanded(child: periodTile(i)),
                if (i < periodItems.length - 1) const SizedBox(width: 10),
              ],
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: periodTile(0)),
                  const SizedBox(width: 10),
                  Expanded(child: periodTile(1)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: periodTile(2)),
                  const SizedBox(width: 10),
                  Expanded(child: periodTile(3)),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _PeriodCostTile extends StatelessWidget {
  final String id;
  final String label;
  final double amount;
  final bool isDark;

  const _PeriodCostTile({
    required this.id,
    required this.label,
    required this.amount,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            key: Key('dashboard-period-label-$id'),
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyUtils.formatRupiah(amount),
            key: Key('dashboard-period-value-$id'),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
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
    final localizations = AppLocalizations.of(context);
    final borderColor = context.appColors.border;
    final headerBg = Theme.of(context).colorScheme.surfaceContainerLow;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: context.appColors.muted,
    );

    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            localizations?.noInventoryItemsYet ?? 'Belum ada item inventori',
            style: TextStyle(
              fontSize: 13,
              color: context.appColors.muted,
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
                  child: Text(
                    localizations?.materialNameColumn ?? 'Nama Bahan',
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    localizations?.stock ?? 'Stok',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    localizations?.totalValue ?? 'Total Nilai',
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
                      '${CurrencyUtils.formatQuantity(item.quantity)} ${formatUnitLabel(item.unit)}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.appColors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                        fontFeatures: [FontFeature.tabularFigures()],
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

  /// Jumlah unit terjual per productId (30 hari terakhir).
  final Map<String, int> salesMix;

  const DashboardTopProducts({
    super.key,
    required this.products,
    required this.inventoryItems,
    this.salesMix = const {},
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
    final borderColor = context.appColors.border;
    final headerBg = Theme.of(context).colorScheme.surfaceContainerLow;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: context.appColors.muted,
    );

    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            AppLocalizations.of(context)?.noProductsYet ?? 'Belum ada produk',
            style: TextStyle(
              fontSize: 13,
              color: context.appColors.muted,
            ),
          ),
        ),
      );
    }

    final ranked =
        products.map((product) {
          final units = salesMix[product.id] ?? 0;
          final cogs = _calculateProductCogs(product, inventoryItems);
          final unitProfit = product.sellingPrice - cogs;
          return (
            product: product,
            units: units,
            unitProfit: unitProfit,
            estimatedProfit: unitProfit * units,
          );
        }).toList()..sort((a, b) {
          final bySold = b.units.compareTo(a.units);
          if (bySold != 0) return bySold;
          final byUnitProfit = b.unitProfit.compareTo(a.unitProfit);
          if (byUnitProfit != 0) return byUnitProfit;
          return a.product.name.toLowerCase().compareTo(
            b.product.name.toLowerCase(),
          );
        });
    final topProducts = ranked.take(5).toList();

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
                  child: Text(
                    AppLocalizations.of(context)?.productName ?? 'Nama Produk',
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    AppLocalizations.of(context)?.soldColumn ?? 'Terjual',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    AppLocalizations.of(context)?.estimatedProfitColumn ??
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
            final item = entry.value;
            final product = item.product;
            final profitColor = item.estimatedProfit >= 0
                ? context.appColors.success
                : context.appColors.danger;

            return Container(
              key: Key('dashboard-top-product-${product.id}'),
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
                    flex: 2,
                    child: Text(
                      '${item.units}',
                      key: Key('dashboard-top-product-sold-${product.id}'),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      CurrencyUtils.formatRupiah(item.estimatedProfit),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: profitColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
    final borderColor = context.appColors.border;
    final headerBg = Theme.of(context).colorScheme.surfaceContainerLow;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: context.appColors.muted,
    );

    final bestSellers =
        products.where((product) => (salesMix[product.id] ?? 0) > 0).toList()
          ..sort(
            (a, b) => (salesMix[b.id] ?? 0).compareTo(salesMix[a.id] ?? 0),
          );

    if (bestSellers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            AppLocalizations.of(context)?.noProductSalesLast30Days ??
                'Belum ada penjualan produk dalam 30 hari terakhir',
            style: TextStyle(
              fontSize: 13,
              color: context.appColors.muted,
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
                  child: Text(
                    AppLocalizations.of(context)?.productName ?? 'Nama Produk',
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    AppLocalizations.of(context)?.soldColumn ?? 'Terjual',
                    textAlign: TextAlign.right,
                    style: headerStyle,
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    AppLocalizations.of(context)?.estimatedValueColumn ??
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
                        color: context.appColors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                        fontFeatures: [FontFeature.tabularFigures()],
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

/// Produk aktif yang belum terjual sama sekali dalam 30 hari terakhir.
///
/// Membantu pemilik melihat stok yang diam dan perlu didiskon atau dipindah.
class DashboardSlowMoving extends StatelessWidget {
  final List<Product> products;
  final Map<String, int> salesMix;

  const DashboardSlowMoving({
    super.key,
    required this.products,
    this.salesMix = const {},
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slowMoving =
        products
            .where(
              (product) =>
                  !product.isArchived && (salesMix[product.id] ?? 0) == 0,
            )
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

    if (slowMoving.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            l10n?.dashSlowMovingEmpty ??
                'Semua produk terjual dalam 30 hari terakhir',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: context.appColors.muted),
          ),
        ),
      );
    }

    final borderColor = context.appColors.border;
    final items = slowMoving.take(5).toList();

    return Container(
      key: const Key('dashboard-slow-moving-list'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (items[i].category.trim().isNotEmpty)
                          Text(
                            items[i].category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: context.appColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    CurrencyUtils.formatRupiah(items[i].sellingPrice),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
