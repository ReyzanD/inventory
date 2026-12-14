import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/sales_analytics_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/common/date_range_selector.dart';
import '../widgets/shell/shell_models.dart';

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
      final service = await LocalDatabaseService().posTransactionService;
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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${l10n.shiftSummarySales}: '
                  '${CurrencyUtils.formatRupiah(data.totalRevenue)} • '
                  '${data.transactionCount} ${l10n.shiftSummaryTransactions}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.analyticsByHour,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                SizedBox(
                  height: 160,
                  child: BarChart(
                    BarChartData(
                      barGroups: [
                        for (var hour = 0; hour < 24; hour++)
                          BarChartGroupData(
                            x: hour,
                            barRods: [
                              BarChartRodData(
                                toY: data.salesByHour[hour] ?? 0,
                                width: 6,
                              ),
                            ],
                          ),
                      ],
                      titlesData: const FlTitlesData(
                        topTitles: AxisTitles(),
                        rightTitles: AxisTitles(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _section(l10n.analyticsBest, data.bestSellers),
                _section(l10n.analyticsWorst, data.worstSellers),
                _section(l10n.analyticsMargin, data.lowestMargin, margin: true),
              ],
            ),
    );
  }

  Widget _section(
    String title,
    List<ProductSalesStat> stats, {
    bool margin = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            if (stats.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text('-'),
              ),
            for (final stat in stats)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(child: Text(stat.productName)),
                    Text(
                      margin
                          ? CurrencyUtils.formatRupiah(stat.margin)
                          : '${stat.quantity}×',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
