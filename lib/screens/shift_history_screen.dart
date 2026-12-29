import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart' show PaymentMethod;
import '../models/shift_report.dart';
import '../services/local_database_service.dart';
import '../services/shift_report_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/financial/revenue_payment_chart.dart'
    show paymentMethodLabel;
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Daftar rekap shift yang sudah ditutup, lengkap dengan selisih kas.
///
/// Pemilik memakai layar ini untuk melihat apakah uang fisik yang diserahkan
/// kasir cocok dengan uang kas yang seharusnya.
class ShiftHistoryScreen extends StatefulWidget {
  const ShiftHistoryScreen({super.key});

  @override
  State<ShiftHistoryScreen> createState() => _ShiftHistoryScreenState();
}

class _ShiftHistoryScreenState extends State<ShiftHistoryScreen> {
  final LocalDatabaseService _database = LocalDatabaseService.shared;
  ShiftReportService? _service;
  List<ShiftReport> _reports = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final service = _service ??= await _database.shiftReportService;
      final reports = await service.getAllShiftReports();
      if (!mounted) return;
      setState(() {
        _reports = reports;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.shiftHistoryLoadFailed ??
            'Gagal memuat riwayat shift',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: PageHeader(
        title: l10n.shiftHistoryTitle,
        subtitle: l10n.shiftHistorySubtitle,
        actions: [
          IconButton(
            tooltip: l10n.shiftReloadTooltip,
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off,
                      size: 56,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.shiftHistoryEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.shiftHistoryEmptyHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSummary(context),
                          const SizedBox(height: 16),
                          for (final report in _reports) ...[
                            _ShiftReportCard(report: report),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;
    final totalVariance = _reports.fold<double>(
      0,
      (sum, report) => sum + report.variance,
    );
    final withVariance = _reports.where((report) => report.hasVariance).length;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _summaryItem(
                context,
                '${_reports.length}',
                l10n.shiftClosedCountLabel,
                context.appColors.accent,
              ),
            ),
            Expanded(
              child: _summaryItem(
                context,
                '$withVariance',
                l10n.shiftsWithVarianceLabel,
                withVariance == 0 ? emerald : rose,
              ),
            ),
            Expanded(
              child: _summaryItem(
                context,
                CurrencyUtils.formatRupiah(totalVariance),
                l10n.totalVarianceLabel,
                totalVariance.abs() < 0.5
                    ? theme.colorScheme.onSurface
                    : (totalVariance > 0 ? emerald : rose),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: _tabularFigures,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ShiftReportCard extends StatelessWidget {
  final ShiftReport report;

  const _ShiftReportCard({required this.report});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;
    final varianceColor = !report.hasVariance
        ? theme.colorScheme.onSurfaceVariant
        : (report.variance > 0 ? emerald : rose);
    final varianceLabel = !report.hasVariance
        ? l10n.shiftVarianceMatches
        : (report.variance > 0 ? l10n.cashOverLabel : l10n.cashShortLabel);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: varianceColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            report.hasVariance
                ? Icons.error_outline
                : Icons.check_circle_outline,
            color: varianceColor,
            size: 20,
          ),
        ),
        title: Text(
          report.cashierName.isEmpty
              ? l10n.shiftCashierFallbackTitle
              : 'Shift ${report.cashierName}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(
          '${dateFormat.format(report.startedAt)} → '
          '${dateFormat.format(report.closedAt)} · '
          '${report.transactionCount} transaksi',
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: _tabularFigures,
          ),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              varianceLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: varianceColor,
              ),
            ),
            Text(
              CurrencyUtils.formatRupiah(report.variance),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: varianceColor,
                fontFeatures: _tabularFigures,
              ),
            ),
          ],
        ),
        children: [
          _row(context, l10n.shiftRevenueLabel, report.totalSales),
          if (report.hasPaymentBreakdown || report.hasItemsByPayment) ...[
            const SizedBox(height: 8),
            Text(
              l10n.paymentMethodBreakdown,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final key in ShiftReport.sortedPaymentKeys({
              ...report.paymentBreakdown.keys,
              ...report.itemsByPayment.keys,
            })) ...[
              if (report.paymentBreakdown[key] != null)
                _row(
                  context,
                  _paymentLabel(key, l10n),
                  report.paymentBreakdown[key]!,
                ),
              for (final item in ShiftReport.sortedItems(
                report.itemsByPayment[key] ?? const {},
              ))
                _itemRow(context, item.key, item.value),
            ],
            const SizedBox(height: 4),
          ],
          _row(context, l10n.shiftCashSalesLabel, report.cashSales),
          if (report.drawerExpenses > 0)
            _row(
              context,
              l10n.shiftDrawerExpensesLabel,
              -report.drawerExpenses,
            ),
          _row(context, l10n.openingCashShort, report.openingCash),
          _row(context, l10n.shiftExpectedCashLabel, report.expectedCash),
          _row(context, l10n.countedCashShort, report.countedCash),
          const Divider(height: 20),
          _row(context, l10n.cogsShort, report.cogs),
          _row(context, l10n.shiftGrossProfitLabel, report.grossProfit, bold: true),
        ],
      ),
    );
  }

  Widget _itemRow(BuildContext context, String name, int qty) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 2, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '×$qty',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );
  }

  String _paymentLabel(String key, AppLocalizations l10n) {
    for (final method in PaymentMethod.values) {
      if (method.name == key) return paymentMethodLabel(method, l10n);
    }
    return key;
  }

  Widget _row(
    BuildContext context,
    String label,
    double value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            CurrencyUtils.formatRupiah(value),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
