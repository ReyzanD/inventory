import 'package:flutter/material.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import 'financial_tooltips.dart';

/// Five KPI tiles in one responsive grid: revenue, expenses, gross profit,
/// net profit, and margin.
///
/// Wide desktop windows show all five columns, medium windows three, and small
/// windows one. Laba kotor (setelah HPP) dibedakan dari laba bersih (setelah
/// HPP dan pengeluaran).
class FinancialSummaryCards extends StatelessWidget {
  final double revenue;
  final double expenses;

  /// Laba kotor: pendapatan dikurangi HPP. Bila null, dianggap sama dengan
  /// [profit] agar pemanggil lama tetap kompatibel.
  final double? grossProfit;

  /// Laba bersih: laba kotor dikurangi pengeluaran.
  final double profit;
  final double profitMargin;

  const FinancialSummaryCards({
    super.key,
    required this.revenue,
    required this.expenses,
    this.grossProfit,
    required this.profit,
    required this.profitMargin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final columns = viewportWidth >= 1024
        ? 5
        : viewportWidth >= 600
        ? 3
        : 1;
    final gross = grossProfit ?? profit;

    final cards = [
      _KpiCard(
        key: const Key('financial-kpi-revenue'),
        title: 'Pendapatan',
        value: CurrencyUtils.formatRupiah(revenue),
        icon: AppIcons.revenue,
        color: _positive(isDark),
        tooltip: FinancialTooltips.revenue,
      ),
      _KpiCard(
        key: const Key('financial-kpi-expenses'),
        title: 'Pengeluaran',
        value: CurrencyUtils.formatRupiah(expenses),
        icon: AppIcons.cost,
        color: _negative(isDark),
        tooltip: FinancialTooltips.expenses,
      ),
      _KpiCard(
        key: const Key('financial-kpi-gross-profit'),
        title: 'Laba Kotor',
        value: CurrencyUtils.formatRupiah(gross),
        icon: AppIcons.profit,
        color: gross >= 0 ? _positive(isDark) : _negative(isDark),
        tooltip: FinancialTooltips.grossProfit,
      ),
      _KpiCard(
        key: const Key('financial-kpi-profit'),
        title: 'Laba Bersih',
        value: CurrencyUtils.formatRupiah(profit),
        icon: AppIcons.profit,
        color: profit >= 0 ? _positive(isDark) : _negative(isDark),
        tooltip: FinancialTooltips.netProfit,
      ),
      _KpiCard(
        key: const Key('financial-kpi-margin'),
        title: 'Margin Laba',
        value: '${profitMargin.toStringAsFixed(2)}%',
        icon: AppIcons.chart,
        color: profitMargin >= 0 ? _positive(isDark) : _negative(isDark),
        tooltip: FinancialTooltips.profitMargin,
      ),
    ];

    return GridView.builder(
      key: const Key('financial-kpi-grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 112,
      ),
      itemBuilder: (context, index) => cards[index],
    );
  }

  static Color _positive(bool isDark) =>
      isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);

  static Color _negative(bool isDark) =>
      isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C);
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String? tooltip;

  const _KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurfaceVariant;

    final card = Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );

    if (tooltip == null) return card;
    return Tooltip(
      message: tooltip!,
      waitDuration: FinancialTooltips.waitDuration,
      child: card,
    );
  }
}
