import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/financial_kpi_metric.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import 'financial_tooltips.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Six KPI tiles in a 3×2 responsive grid: revenue, HPP (COGS), gross profit
/// on the top row; expenses, net profit, and margin on the bottom row.
///
/// Wide desktop windows show three columns, medium windows two, and small
/// windows one. Nilai besar seperti `Rp 150.000.000` diskalakan agar tidak
/// terpotong. Laba kotor (setelah HPP) dibedakan dari laba bersih (setelah
/// HPP dan pengeluaran).
class FinancialSummaryCards extends StatelessWidget {
  final double revenue;

  /// Harga pokok penjualan (HPP) periode ini.
  final double cogs;

  final double expenses;

  /// Laba kotor: pendapatan dikurangi HPP. Bila null, dianggap sama dengan
  /// [profit] agar pemanggil lama tetap kompatibel.
  final double? grossProfit;

  /// Laba bersih: laba kotor dikurangi pengeluaran.
  final double profit;
  final double profitMargin;

  /// Membuka rincian saat sebuah kartu diketuk.
  final ValueChanged<FinancialKpiMetric>? onKpiTap;

  /// Nilai metrik pada periode sebanding sebelumnya, untuk chip perubahan.
  final Map<FinancialKpiMetric, double>? previousValues;

  const FinancialSummaryCards({
    super.key,
    required this.revenue,
    required this.cogs,
    required this.expenses,
    this.grossProfit,
    required this.profit,
    required this.profitMargin,
    this.onKpiTap,
    this.previousValues,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final columns = viewportWidth >= 1024
        ? 3
        : viewportWidth >= 600
        ? 2
        : 1;
    final gross = grossProfit ?? profit;
    final neutralValue = theme.colorScheme.onSurface;
    final emerald = _emerald(isDark);
    final rose = _rose(isDark);

    _DeltaInfo? delta(FinancialKpiMetric metric, double current) {
      final previous = previousValues?[metric];
      if (previous == null) return null;
      if (previous == 0) {
        return current == 0
            ? null
            : _DeltaInfo(
                label: l10n?.newValue ?? 'Baru',
                isUp: true,
                isNew: true,
              );
      }
      final change = (current - previous) / previous.abs() * 100;
      if (change.abs() < 0.05) {
        return _DeltaInfo(
          label: l10n?.sameValue ?? 'Sama',
          isUp: true,
          isFlat: true,
        );
      }
      return _DeltaInfo(
        label: '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
        isUp: change > 0,
      );
    }

    final cards = [
      _KpiCard(
        key: const Key('financial-kpi-revenue'),
        title: l10n?.revenue ?? 'Pendapatan',
        value: CurrencyUtils.formatRupiah(revenue),
        icon: AppIcons.revenue,
        iconColor: _blue(isDark),
        valueColor: neutralValue,
        tooltip: FinancialTooltips.revenue(l10n),
        delta: delta(FinancialKpiMetric.revenue, revenue),
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.revenue),
      ),
      _KpiCard(
        key: const Key('financial-kpi-cogs'),
        title: l10n?.cogsShort ?? 'HPP',
        value: CurrencyUtils.formatRupiah(cogs),
        icon: AppIcons.cost,
        iconColor: _amber(isDark),
        valueColor: neutralValue,
        tooltip: FinancialTooltips.cogs(l10n),
        delta: delta(FinancialKpiMetric.cogs, cogs),
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.cogs),
      ),
      _KpiCard(
        key: const Key('financial-kpi-gross-profit'),
        title: l10n?.grossProfit ?? 'Laba Kotor',
        subtitle: l10n?.grossProfitFormula ?? 'Pendapatan − HPP',
        value: CurrencyUtils.formatRupiah(gross),
        icon: AppIcons.profit,
        iconColor: gross >= 0 ? emerald : rose,
        valueColor: neutralValue,
        tooltip: FinancialTooltips.grossProfit(l10n),
        delta: delta(FinancialKpiMetric.grossProfit, gross),
        deltaIsGoodWhenUp: true,
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.grossProfit),
      ),
      _KpiCard(
        key: const Key('financial-kpi-expenses'),
        title: l10n?.expenses ?? 'Pengeluaran',
        value: CurrencyUtils.formatRupiah(expenses),
        icon: AppIcons.cost,
        iconColor: rose,
        valueColor: neutralValue,
        tooltip: FinancialTooltips.expenses(l10n),
        delta: delta(FinancialKpiMetric.expenses, expenses),
        deltaIsGoodWhenUp: false,
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.expenses),
      ),
      _KpiCard(
        key: const Key('financial-kpi-profit'),
        title: l10n?.netProfit ?? 'Laba Bersih',
        subtitle: l10n?.netProfitFormula ?? 'Laba Kotor − Pengeluaran',
        value: CurrencyUtils.formatRupiah(profit),
        icon: AppIcons.profit,
        iconColor: profit >= 0 ? emerald : rose,
        valueColor: neutralValue,
        tooltip: FinancialTooltips.netProfit(l10n),
        delta: delta(FinancialKpiMetric.netProfit, profit),
        deltaIsGoodWhenUp: true,
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.netProfit),
      ),
      _KpiCard(
        key: const Key('financial-kpi-margin'),
        title: l10n?.profitMarginKpi ?? 'Margin Laba',
        value: '${profitMargin.toStringAsFixed(2)}%',
        icon: AppIcons.chart,
        iconColor: profitMargin >= 0 ? emerald : rose,
        valueColor: neutralValue,
        tooltip: FinancialTooltips.profitMargin(l10n),
        delta: delta(FinancialKpiMetric.margin, profitMargin),
        deltaIsGoodWhenUp: true,
        onTap: onKpiTap == null
            ? null
            : () => onKpiTap!(FinancialKpiMetric.margin),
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
        mainAxisExtent: 132,
      ),
      itemBuilder: (context, index) => cards[index],
    );
  }

  static Color _emerald(bool isDark) =>
      isDark ? const Color(0xFF34D399) : const Color(0xFF059669);

  static Color _rose(bool isDark) =>
      isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);

  static Color _blue(bool isDark) =>
      isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

  static Color _amber(bool isDark) =>
      isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
}

class _DeltaInfo {
  final String label;
  final bool isUp;
  final bool isNew;
  final bool isFlat;

  const _DeltaInfo({
    required this.label,
    required this.isUp,
    this.isNew = false,
    this.isFlat = false,
  });
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color valueColor;
  final String? tooltip;

  /// Petunjuk rumus singkat untuk metrik turunan (mis. `Pendapatan − HPP`).
  final String? subtitle;

  final VoidCallback? onTap;
  final _DeltaInfo? delta;

  /// Metrik biaya seperti pengeluaran justru bagus saat turun.
  final bool deltaIsGoodWhenUp;

  const _KpiCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.valueColor,
    this.tooltip,
    this.subtitle,
    this.onTap,
    this.delta,
    this.deltaIsGoodWhenUp = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurfaceVariant;

    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: iconColor, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: labelColor,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.chevron_right, size: 16, color: labelColor),
                ],
              ),
              const Spacer(),
              // Skalakan ke bawah alih-alih memotong nominal Rupiah yang besar.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                    letterSpacing: -0.3,
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: labelColor),
                ),
              ],
              if (delta != null) ...[
                const SizedBox(height: 2),
                _DeltaChip(delta: delta!, isGoodWhenUp: deltaIsGoodWhenUp),
              ],
            ],
          ),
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

class _DeltaChip extends StatelessWidget {
  final _DeltaInfo delta;
  final bool isGoodWhenUp;

  const _DeltaChip({required this.delta, required this.isGoodWhenUp});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (delta.isFlat || delta.isNew) {
      return Text(
        delta.label,
        style: TextStyle(
          fontSize: 13,
          color: muted,
          fontFeatures: _tabularFigures,
        ),
      );
    }

    final isGood = delta.isUp == isGoodWhenUp;
    final color = isGood
        ? (isDark ? const Color(0xFF34D399) : const Color(0xFF059669))
        : (isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          delta.isUp ? Icons.arrow_upward : Icons.arrow_downward,
          size: 12,
          color: color,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            '${delta.label} ${l10n?.vsPreviousPeriod ?? 'vs periode lalu'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: _tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}
