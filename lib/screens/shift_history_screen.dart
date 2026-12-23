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
  final LocalDatabaseService _database = LocalDatabaseService();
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
        customMessage: 'Gagal memuat riwayat shift',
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history_toggle_off,
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.shiftHistoryEmpty,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.shiftHistoryEmptyHint,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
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
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final totalVariance = _reports.fold<double>(
      0,
      (sum, report) => sum + report.variance,
    );
    final withVariance = _reports.where((report) => report.hasVariance).length;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _summaryItem(
                context,
                '${_reports.length}',
                'Shift ditutup',
                context.appColors.accent,
              ),
            ),
            Expanded(
              child: _summaryItem(
                context,
                '$withVariance',
                'Ada selisih',
                withVariance == 0
                    ? const Color(0xFF059669)
                    : const Color(0xFFDC2626),
              ),
            ),
            Expanded(
              child: _summaryItem(
                context,
                CurrencyUtils.formatRupiah(totalVariance),
                'Total selisih',
                totalVariance.abs() < 0.5
                    ? theme.colorScheme.onSurface
                    : (totalVariance > 0
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626)),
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
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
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
    final isDark = theme.brightness == Brightness.dark;
    final emerald = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
    final rose = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final varianceColor = !report.hasVariance
        ? theme.colorScheme.onSurfaceVariant
        : (report.variance > 0 ? emerald : rose);
    final varianceLabel = !report.hasVariance
        ? 'Sesuai'
        : (report.variance > 0 ? 'Kas lebih' : 'Kas kurang');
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
              ? 'Shift kasir'
              : 'Shift ${report.cashierName}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Text(
          '${dateFormat.format(report.startedAt)} → '
          '${dateFormat.format(report.closedAt)} · '
          '${report.transactionCount} transaksi',
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              varianceLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: varianceColor,
              ),
            ),
            Text(
              CurrencyUtils.formatRupiah(report.variance),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: varianceColor,
              ),
            ),
          ],
        ),
        children: [
          _row(context, 'Pendapatan shift', report.totalSales),
          if (report.hasPaymentBreakdown || report.hasItemsByPayment) ...[
            const SizedBox(height: 8),
            Text(
              l10n.paymentMethodBreakdown,
              style: theme.textTheme.bodySmall?.copyWith(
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
          _row(context, 'Penjualan tunai', report.cashSales),
          if (report.drawerExpenses > 0)
            _row(context, 'Pengeluaran dari kas', -report.drawerExpenses),
          _row(context, 'Modal awal', report.openingCash),
          _row(context, 'Uang kas seharusnya', report.expectedCash),
          _row(context, 'Uang fisik dihitung', report.countedCash),
          const Divider(height: 20),
          _row(context, 'HPP', report.cogs),
          _row(context, 'Laba kotor', report.grossProfit, bold: true),
        ],
      ),
    );
  }

  Widget _itemRow(BuildContext context, String name, int qty) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 1, bottom: 1),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '×$qty',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Text(
            CurrencyUtils.formatRupiah(value),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
