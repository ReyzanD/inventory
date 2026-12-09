import 'package:flutter/material.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';

/// Four KPI tiles in one responsive grid: revenue, expenses, profit, margin.
///
/// Desktop (`>= 1024 px`) shows four columns, medium windows two, and small
/// windows one. The profit margin lives here instead of a full-width banner.
class FinancialSummaryCards extends StatelessWidget {
  final double revenue;
  final double expenses;
  final double profit;
  final double profitMargin;

  const FinancialSummaryCards({
    super.key,
    required this.revenue,
    required this.expenses,
    required this.profit,
    required this.profitMargin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final columns = viewportWidth >= 1024
        ? 4
        : viewportWidth >= 600
        ? 2
        : 1;

    final cards = [
      _KpiCard(
        key: const Key('financial-kpi-revenue'),
        title: 'Pendapatan',
        value: CurrencyUtils.formatRupiah(revenue),
        icon: AppIcons.revenue,
        color: _positive(isDark),
      ),
      _KpiCard(
        key: const Key('financial-kpi-expenses'),
        title: 'Pengeluaran',
        value: CurrencyUtils.formatRupiah(expenses),
        icon: AppIcons.cost,
        color: _negative(isDark),
      ),
      _KpiCard(
        key: const Key('financial-kpi-profit'),
        title: 'Profit',
        value: CurrencyUtils.formatRupiah(profit),
        icon: AppIcons.profit,
        color: profit >= 0 ? _positive(isDark) : _negative(isDark),
      ),
      _KpiCard(
        key: const Key('financial-kpi-margin'),
        title: 'Profit Margin',
        value: '${profitMargin.toStringAsFixed(2)}%',
        icon: AppIcons.chart,
        color: profitMargin >= 0 ? _positive(isDark) : _negative(isDark),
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

  const _KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurfaceVariant;

    return Card(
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
  }
}
