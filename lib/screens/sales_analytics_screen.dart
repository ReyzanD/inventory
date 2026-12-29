import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/sales_analytics_service.dart';
import '../themes/app_theme.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/common/date_range_selector.dart';
import '../widgets/shell/shell_models.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Analisis penjualan untuk pemilik: produk terlaris, jam dan hari tersibuk,
/// serta margin terendah.
class SalesAnalyticsScreen extends StatefulWidget {
  const SalesAnalyticsScreen({super.key});

  @override
  State<SalesAnalyticsScreen> createState() => _SalesAnalyticsScreenState();
}

class _SalesAnalyticsScreenState extends State<SalesAnalyticsScreen> {
  SalesAnalytics? _data;
  bool _loading = true;
  DateTime _start = DateTime.now().subtract(const Duration(days: 30));
  DateTime _end = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final service = await LocalDatabaseService.shared.posTransactionService;
      final data = await SalesAnalyticsService(service).load(
        start: DateTime(_start.year, _start.month, _start.day),
        end: DateTime(_end.year, _end.month, _end.day, 23, 59, 59),
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ErrorHandler.showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _data;
    return Scaffold(
      appBar: PageHeader(
        title: l10n.analyticsTitle,
        actions: [
          DateRangeSelector(
            startDate: _start,
            endDate: _end,
            onDateRangeSelected: (range) {
              if (range == null) return;
              setState(() {
                _start = range.start;
                _end = range.end;
              });
              _load();
            },
          ),
        ],
      ),
      body: _loading || data == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final bestCard = _rankingCard(
                  key: const Key('analytics-best-card'),
                  title: l10n.analyticsBest,
                  stats: data.bestSellers,
                );
                final worstCard = _rankingCard(
                  key: const Key('analytics-worst-card'),
                  title: l10n.analyticsWorst,
                  stats: data.worstSellers,
                );

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildSummaryLine(context, l10n, data),
                    const SizedBox(height: 16),
                    _buildHourlyCard(context, l10n, data),
                    const SizedBox(height: 16),
                    if (isWide)
                      Row(
                        key: const Key('analytics-ranking-grid'),
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: bestCard),
                          const SizedBox(width: 16),
                          Expanded(child: worstCard),
                        ],
                      )
                    else ...[
                      bestCard,
                      const SizedBox(height: 12),
                      worstCard,
                    ],
                    const SizedBox(height: 12),
                    _marginCard(context, l10n, data.lowestMargin),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildSummaryLine(
    BuildContext context,
    AppLocalizations l10n,
    SalesAnalytics data,
  ) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        style: theme.textTheme.titleSmall?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: '${l10n.shiftSummarySales}: '),
          TextSpan(
            text: CurrencyUtils.formatRupiah(data.totalRevenue),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontFeatures: _tabularFigures,
            ),
          ),
          TextSpan(
            text:
                ' · ${data.transactionCount} '
                '${l10n.shiftSummaryTransactions}',
            style: const TextStyle(fontFeatures: _tabularFigures),
          ),
        ],
      ),
      key: const Key('analytics-summary-line'),
    );
  }

  Widget _cardTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: InventoryTheme.brandEmerald,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyCard(
    BuildContext context,
    AppLocalizations l10n,
    SalesAnalytics data,
  ) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final salesByHour = data.salesByHour;
    final values = [
      for (var hour = 0; hour < 24; hour++) salesByHour[hour] ?? 0.0,
    ];
    final maxValue = values.fold<double>(0, math.max);
    final maxY = _niceCeiling(maxValue);
    final interval = maxY / 4;
    final onlyHourZero =
        (salesByHour[0] ?? 0) > 0 &&
        values.skip(1).every((value) => value <= 0);
    final showAllHours = MediaQuery.sizeOf(context).width >= 760;

    return Card(
      key: const Key('analytics-hourly-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle(context, l10n.analyticsByHour),
            if (onlyHourZero) ...[
              const SizedBox(height: 10),
              Row(
                key: const Key('analytics-hour-zero-caption'),
                children: [
                  Icon(Icons.info_outline, size: 16, color: muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.analyticsHourZeroCaption,
                      style: TextStyle(fontSize: 12.5, color: muted),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 56,
                        interval: interval,
                        getTitlesWidget: (value, meta) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            _compactRupiah(value),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: muted,
                              fontFeatures: _tabularFigures,
                            ),
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final hour = value.round();
                          if (hour < 0 || hour > 23) {
                            return const SizedBox.shrink();
                          }
                          final hidden = !showAllHours && hour % 3 != 0;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              hidden ? '' : '$hour',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: muted,
                                fontFeatures: _tabularFigures,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var hour = 0; hour < 24; hour++)
                      BarChartGroupData(
                        x: hour,
                        barRods: [
                          BarChartRodData(
                            toY: salesByHour[hour] ?? 0,
                            width: 8,
                            color: InventoryTheme.brandEmerald,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rankingCard({
    required Key key,
    required String title,
    required List<ProductSalesStat> stats,
  }) {
    return Card(
      key: key,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle(context, title),
            const SizedBox(height: 12),
            if (stats.isEmpty)
              _emptyText()
            else
              for (var i = 0; i < stats.length; i++)
                _rankRow(
                  context,
                  index: i,
                  name: stats[i].productName,
                  trailing: Text(
                    '${stats[i].quantity}×',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontFeatures: _tabularFigures,
                    ),
                  ),
                  showDivider: i < stats.length - 1,
                ),
          ],
        ),
      ),
    );
  }

  Widget _marginCard(
    BuildContext context,
    AppLocalizations l10n,
    List<ProductSalesStat> stats,
  ) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      key: const Key('analytics-margin-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardTitle(context, l10n.analyticsMargin),
            const SizedBox(height: 6),
            Text(
              l10n.analyticsMarginHint,
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
            const SizedBox(height: 8),
            if (stats.isEmpty)
              _emptyText()
            else
              for (var i = 0; i < stats.length; i++)
                _rankRow(
                  context,
                  index: i,
                  name: stats[i].productName,
                  trailing: _marginTrailing(context, stats[i]),
                  showDivider: i < stats.length - 1,
                ),
          ],
        ),
      ),
    );
  }

  Widget _marginTrailing(BuildContext context, ProductSalesStat stat) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final unitMargin = stat.quantity > 0
        ? stat.margin / stat.quantity
        : stat.margin;
    final marginPct = stat.revenue > 0 ? (stat.margin / stat.revenue) * 100 : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${CurrencyUtils.formatRupiah(unitMargin)}/unit',
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
            fontFeatures: _tabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Margin ${marginPct.toStringAsFixed(1)}%',
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 12,
            color: muted,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }

  Widget _rankRow(
    BuildContext context, {
    required int index,
    required String name,
    required Widget trailing,
    required bool showDivider,
  }) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final isTop = index == 0;
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isTop
                  ? InventoryTheme.brandEmerald
                  : theme.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isTop ? const Color(0xFF04231A) : muted,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }

  Widget _emptyText() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        AppLocalizations.of(context)?.chatAnswerNoSalesPeriod ?? 'Belum ada penjualan pada periode ini.',
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  static double _niceCeiling(double value) {
    if (value <= 0) return 4;
    final exponent = (math.log(value) / math.ln10).floor();
    final magnitude = math.pow(10, exponent).toDouble();
    final fraction = value / magnitude;
    final nice = fraction <= 1
        ? 1
        : fraction <= 2
        ? 2
        : fraction <= 5
        ? 5
        : 10;
    return nice * magnitude;
  }

  static String _compactRupiah(double amount) {
    if (amount >= 1e9) return '${_trimDecimal(amount / 1e9)}B';
    if (amount >= 1e6) return '${_trimDecimal(amount / 1e6)}M';
    if (amount >= 1e3) return '${_trimDecimal(amount / 1e3)}K';
    return amount.round().toString();
  }

  static String _trimDecimal(double value) {
    final text = value.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}
