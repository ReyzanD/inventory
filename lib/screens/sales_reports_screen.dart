import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../models/shift_report.dart';
import '../services/financial_service.dart';
import '../services/local_database_service.dart';
import '../services/pos_export_service.dart';
import '../services/shift_report_pdf_service.dart';
import '../services/waste_service.dart';
import '../themes/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/financial/revenue_payment_chart.dart'
    show paymentMethodLabel;
import '../widgets/shell/shell_models.dart';
import 'financial_reports_screen.dart';

/// Layar Laporan dengan dua tab: Laporan Penjualan dan Laporan Kasir.
///
/// Laporan Penjualan merangkum omzet hari ini, tujuh hari sebelumnya, dan
/// riwayat transaksi. Laporan Kasir menampilkan rekap shift yang sudah
/// ditutup beserta rinciannya. Laporan keuangan lengkap (laba rugi dan arus
/// kas) dibuka lewat tombol **Lihat Laporan Lengkap**.
class SalesReportsScreen extends StatefulWidget {
  const SalesReportsScreen({super.key});

  @override
  State<SalesReportsScreen> createState() => _SalesReportsScreenState();
}

class _ReportsData {
  final List<PosTransaction> transactions;
  final List<ShiftReport> shiftReports;
  final double todaySales;
  final int todayCount;
  final double todayCogs;
  final double yesterdaySales;
  final List<MapEntry<DateTime, double>> previousDays;

  const _ReportsData({
    required this.transactions,
    required this.shiftReports,
    required this.todaySales,
    required this.todayCount,
    required this.todayCogs,
    required this.yesterdaySales,
    required this.previousDays,
  });
}

class _SalesReportsScreenState extends State<SalesReportsScreen> {
  final LocalDatabaseService _database = LocalDatabaseService.shared;
  final PosExportService _exportService = PosExportService();

  _ReportsData? _data;
  bool _isLoading = true;
  int _tab = 0;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime _dayStart(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final posService = await _database.posTransactionService;
      final shiftService = await _database.shiftReportService;
      final transactions = await posService.getAllPosTransactions();
      final reports = await shiftService.getAllShiftReports();

      final now = DateTime.now();
      final today = _dayStart(now);
      final yesterdayStart = today.subtract(const Duration(days: 1));

      double sumBetween(DateTime start, DateTime end) {
        var total = 0.0;
        for (final transaction in transactions) {
          final date = transaction.transactionDate;
          if (!date.isBefore(start) && date.isBefore(end)) {
            total += transaction.netTotal;
          }
        }
        return total;
      }

      var todayCount = 0;
      for (final transaction in transactions) {
        if (!transaction.isVoided &&
            !transaction.transactionDate.isBefore(today)) {
          todayCount++;
        }
      }

      final financialService = FinancialService(
        posTransactionService: posService,
        expenseService: await _database.expenseService,
        productLoader: () => _database.getAllProducts(),
        inventoryLoader: () => _database.getAllInventoryItems(),
        wasteLoader: () => WasteService().getAll(),
      );
      final summary = await financialService.getFinancialSummary(
        startDate: today,
        endDate: now,
      );
      final todayCogs = (summary['cogs'] as num?)?.toDouble() ?? 0.0;

      final previousDays = <MapEntry<DateTime, double>>[];
      for (var i = 1; i <= 7; i++) {
        final start = today.subtract(Duration(days: i));
        final end = start.add(const Duration(days: 1));
        final amount = sumBetween(start, end);
        if (amount > 0) previousDays.add(MapEntry(start, amount));
      }

      if (!mounted) return;
      setState(() {
        _data = _ReportsData(
          transactions: transactions,
          shiftReports: reports,
          todaySales: sumBetween(today, now.add(const Duration(days: 1))),
          todayCount: todayCount,
          todayCogs: todayCogs,
          yesterdaySales: sumBetween(
            yesterdayStart,
            yesterdayStart.add(const Duration(days: 1)),
          ),
          previousDays: previousDays,
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: AppLocalizations.of(context)!.reportLoadFailed,
      );
    }
  }

  Future<void> _downloadTransactions() async {
    final data = _data;
    final l10n = AppLocalizations.of(context)!;
    if (data == null || data.transactions.isEmpty || _isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      final csv = await _exportService.exportTransactionsToCsv(
        data.transactions,
      );
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}'
          '${now.day.toString().padLeft(2, '0')}';
      final file = await _exportService.saveExportFile(
        csv,
        'transaksi_$stamp.csv',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.exportDone} ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  void _showTodayRecap() {
    final data = _data;
    if (data == null) return;
    final l10n = AppLocalizations.of(context)!;
    final net = data.todaySales - data.todayCogs;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          title: Text(
            l10n.reportTodayRecap,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogRow(
                  dialogContext,
                  l10n.reportTodaySales,
                  CurrencyUtils.formatRupiah(data.todaySales),
                ),
                _dialogRow(
                  dialogContext,
                  l10n.reportTransactionCount(data.todayCount),
                  '',
                ),
                _dialogRow(
                  dialogContext,
                  l10n.reportSalesCost,
                  CurrencyUtils.formatRupiah(data.todayCogs),
                ),
                const Divider(height: 20),
                _dialogRow(
                  dialogContext,
                  l10n.reportNetIncome,
                  CurrencyUtils.formatRupiah(net),
                  bold: true,
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.reportVsYesterday(
                      CurrencyUtils.formatRupiah(
                        data.todaySales - data.yesterdaySales,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            SizedBox(
              height: 40,
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.close),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _dialogRow(
    BuildContext context,
    String label,
    String value, {
    bool bold = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: bold
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (value.isNotEmpty)
            Text(
              value,
              style: TextStyle(
                fontSize: bold ? 15 : 14,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: theme.colorScheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: PageHeader(
        title: l10n.reports,
        subtitle: l10n.navDescReports,
        actions: [
          IconButton(
            key: const Key('sales-reports-refresh-button'),
            tooltip: l10n.shiftReloadTooltip,
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Builder(
              builder: (context) {
                final theme = Theme.of(context);
                final isDark = theme.brightness == Brightness.dark;
                return Container(
                  key: const Key('sales-reports-tab-bar'),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: isDark ? 0.55 : 0.7,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _tabPill(
                          key: const Key('sales-reports-tab-sales'),
                          label: l10n.reportSalesTab,
                          selected: _tab == 0,
                          onTap: () => setState(() => _tab = 0),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _tabPill(
                          key: const Key('sales-reports-tab-cashier'),
                          label: l10n.reportCashierTab,
                          selected: _tab == 1,
                          onTap: () => setState(() => _tab = 1),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _isLoading || _data == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _tab == 0
                        ? _buildSalesTab(context, l10n, _data!)
                        : _buildCashierTab(context, l10n, _data!),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tabPill({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      key: key,
      color: selected
          ? theme.colorScheme.primary
          : (isDark
                ? theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.35)
                : Colors.transparent),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : (isDark
                        ? theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.85,
                          )
                        : theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- Penjualan

  Widget _buildSalesTab(
    BuildContext context,
    AppLocalizations l10n,
    _ReportsData data,
  ) {
    final theme = Theme.of(context);
    final net = data.todaySales - data.todayCogs;
    final vsYesterday = data.todaySales - data.yesterdaySales;
    final dayFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.reportTodaySales,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyUtils.formatRupiah(data.todaySales),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          l10n.reportTransactionCount(data.todayCount),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.reportSalesCost,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyUtils.formatRupiah(data.todayCogs),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.reportNetIncome,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                CurrencyUtils.formatRupiah(net),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: context.appColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.appColors.accentSurface,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Text(
                  l10n.reportVsYesterday(
                    CurrencyUtils.formatRupiah(vsYesterday),
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.appColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.reportLast7Days,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                if (data.previousDays.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.noData, style: theme.textTheme.bodySmall),
                  )
                else
                  for (final day in data.previousDays)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              dayFormat.format(day.key),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          Text(
                            CurrencyUtils.formatRupiah(day.value),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.appColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: 10),
                OutlinedButton(
                  key: const Key('report-view-full-button'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FinancialReportsScreen(),
                      ),
                    );
                  },
                  child: Text(l10n.reportViewFullReport),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.reportTransactionHistory,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('report-download-button'),
                        onPressed: _isDownloading
                            ? null
                            : _downloadTransactions,
                        icon: const Icon(Icons.download, size: 18),
                        label: Text(l10n.reportDownload),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('report-today-recap-button'),
                        onPressed: _showTodayRecap,
                        child: Text(l10n.reportTodayRecap),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (data.transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.reportNoTransactions,
                      style: theme.textTheme.bodySmall,
                    ),
                  )
                else
                  ..._buildTransactionGroups(context, l10n, data.transactions),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTransactionGroups(
    BuildContext context,
    AppLocalizations l10n,
    List<PosTransaction> transactions,
  ) {
    final theme = Theme.of(context);
    final sorted = [...transactions]
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    final groups = <DateTime, List<PosTransaction>>{};
    for (final transaction in sorted) {
      final day = _dayStart(transaction.transactionDate);
      groups.putIfAbsent(day, () => []).add(transaction);
    }
    final headerFormat = DateFormat('EEEE dd/MM/yyyy', 'id_ID');
    final timeFormat = DateFormat('HH:mm');
    final widgets = <Widget>[];
    for (final entry in groups.entries) {
      widgets.add(
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 6, bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: context.appColors.accentSurface,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            headerFormat.format(entry.key),
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
        ),
      );
      for (final transaction in entry.value) {
        final items = transaction.effectiveItems;
        final products = items.map((item) => item.productName).toSet().length;
        final itemCount = items.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );
        final method = paymentMethodLabel(transaction.paymentMethod, l10n);
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 46,
                  child: Text(
                    timeFormat.format(transaction.transactionDate),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.reportProductItemCount(products, itemCount),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (transaction.isVoided || transaction.isRefunded)
                        Text(
                          transaction.isVoided
                              ? l10n.reportVoided
                              : transaction.status.name,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyUtils.formatRupiah(transaction.netTotal),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.accent,
                      ),
                    ),
                    Text(
                      method,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }
    return widgets;
  }

  // -------------------------------------------------------------------- Kasir

  Widget _buildCashierTab(
    BuildContext context,
    AppLocalizations l10n,
    _ReportsData data,
  ) {
    final theme = Theme.of(context);
    if (data.shiftReports.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 60),
          Icon(
            Icons.history_toggle_off,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.reportNoShifts,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    }

    final headerFormat = DateFormat('EEEE, dd MMMM yyyy', 'id_ID');
    final reports = [...data.shiftReports]
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));
    final groups = <DateTime, List<ShiftReport>>{};
    for (final report in reports) {
      groups.putIfAbsent(_dayStart(report.closedAt), () => []).add(report);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        for (final entry in groups.entries) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 4, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.appColors.accentSurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              headerFormat.format(entry.key),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
          for (final report in entry.value) ...[
            _buildShiftCard(context, l10n, report, data.transactions),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _buildShiftCard(
    BuildContext context,
    AppLocalizations l10n,
    ShiftReport report,
    List<PosTransaction> transactions,
  ) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final dateTime = DateFormat('dd/MM/yyyy, HH:mm');

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('shift-report-card-${report.id}'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => _ShiftReportDetailDialog(
            report: report,
            transactions: transactions,
            exportService: _exportService,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report.cashierName.isEmpty
                          ? l10n.reportCashierRole
                          : report.cashierName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.successSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      l10n.reportDone,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${dateTime.format(report.startedAt)} - '
                '${dateTime.format(report.closedAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              _cardRow(
                context,
                l10n.reportTotalSales,
                report.totalSales,
              ),
              _cardRow(
                context,
                l10n.reportTotalOpeningCash,
                report.openingCash,
              ),
              _cardRow(
                context,
                l10n.reportTotalClosingCash,
                report.countedCash,
                bold: true,
              ),
              _cardRow(
                context,
                l10n.reportVariance,
                report.variance,
                bold: true,
                valueColor: report.variance.abs() < 0.5
                    ? null
                    : (report.variance > 0
                          ? colors.success
                          : colors.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardRow(
    BuildContext context,
    String label,
    double value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyUtils.formatRupiah(value),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rincian satu rekap shift: waktu buka/tutup, metode penjualan, ringkasan
/// kas, penyesuaian harga, info transaksi, dan produk terjual.
///
/// Semua bagian bisa disembunyikan dengan tombol **Tidak / Tampil** sebelum
/// laporan dicetak atau dibagikan.
class _ShiftReportDetailDialog extends StatefulWidget {
  final ShiftReport report;
  final List<PosTransaction> transactions;
  final PosExportService exportService;

  const _ShiftReportDetailDialog({
    required this.report,
    required this.transactions,
    required this.exportService,
  });

  @override
  State<_ShiftReportDetailDialog> createState() =>
      _ShiftReportDetailDialogState();
}

class _ShiftReportDetailDialogState extends State<_ShiftReportDetailDialog> {
  bool _showMethods = true;
  final bool _showCustomer = true;
  bool _showPriceAdjustment = true;
  bool _showTransactionInfo = true;
  bool _isExporting = false;

  List<PosTransaction> get _shiftTransactions {
    final report = widget.report;
    return widget.transactions.where((transaction) {
      final date = transaction.transactionDate;
      return !date.isBefore(report.startedAt) && !date.isAfter(report.closedAt);
    }).toList();
  }

  Map<PaymentMethod, double> get _paymentTotals {
    final totals = {for (final method in PaymentMethod.values) method: 0.0};
    // Rekap yang menyimpan rincian pembayaran adalah sumber angka resmi.
    // Ini menjaga total tunai tetap cocok dengan rincian saat transaksi
    // sudah tidak lagi bisa dicocokkan lewat rentang waktu.
    if (widget.report.hasPaymentBreakdown) {
      for (final entry in widget.report.paymentBreakdown.entries) {
        for (final method in PaymentMethod.values) {
          if (method.name == entry.key) {
            totals[method] = entry.value;
            break;
          }
        }
      }
      return totals;
    }
    for (final transaction in _shiftTransactions) {
      if (transaction.isVoided) continue;
      totals[transaction.paymentMethod] =
          (totals[transaction.paymentMethod] ?? 0) + transaction.netTotal;
    }
    return totals;
  }

  /// Total tunai laporan, diselaraskan dengan rincian pembayaran bila ada.
  double get _cashSalesTotal {
    final report = widget.report;
    if (report.hasPaymentBreakdown) {
      return report.paymentBreakdown['cash'] ?? report.cashSales;
    }
    return report.cashSales;
  }

  /// Barang terjual per metode pembayaran. Rekap baru memakai salinan yang
  /// disimpan saat shift ditutup; rekap lama dihitung dari transaksinya.
  Map<String, Map<String, int>> get _itemsByPayment {
    if (widget.report.hasItemsByPayment) return widget.report.itemsByPayment;
    return ShiftReport.itemsByPaymentFromTransactions(_shiftTransactions);
  }

  double _sumTax() => _shiftTransactions
      .where((t) => !t.isVoided)
      .fold(0.0, (sum, t) => sum + t.tax);

  double _sumDiscount() => _shiftTransactions
      .where((t) => !t.isVoided)
      .fold(0.0, (sum, t) => sum + t.discount);

  List<MapEntry<String, int>> _soldProducts() {
    final totals = <String, int>{};
    for (final transaction in _shiftTransactions) {
      if (transaction.isVoided) continue;
      for (final item in transaction.effectiveItems) {
        totals.update(
          item.productName,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  String _formatTime(DateTime value) =>
      DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(value);

  Future<Uint8List> _buildPdf(AppLocalizations l10n) {
    final report = widget.report;
    final lines = <ShiftReportPdfLine>[
      ShiftReportPdfLine(
        l10n.reportOpenTime,
        value: _formatTime(report.startedAt),
      ),
      ShiftReportPdfLine(
        l10n.reportCloseTime,
        value: _formatTime(report.closedAt),
      ),
      ShiftReportPdfLine(
        l10n.reportCashTransactions,
        value: CurrencyUtils.formatRupiah(_cashSalesTotal),
      ),
      ShiftReportPdfLine(
        l10n.reportNonCashTransactions,
        value: CurrencyUtils.formatRupiah(report.totalSales - _cashSalesTotal),
      ),
      ShiftReportPdfLine(
        l10n.reportTotalSales,
        value: CurrencyUtils.formatRupiah(report.totalSales),
        bold: true,
      ),
      ShiftReportPdfLine(l10n.reportPaymentMethods, heading: true),
      if (_showMethods)
        for (final method in PaymentMethod.values) ...[
          ShiftReportPdfLine(
            paymentMethodLabel(method, l10n),
            value: CurrencyUtils.formatRupiah(_paymentTotals[method] ?? 0),
          ),
          for (final item in ShiftReport.sortedItems(
            _itemsByPayment[method.name] ?? const {},
          ))
            ShiftReportPdfLine('   • ${item.key}', value: '×${item.value}'),
        ],
      if (_showCustomer) ...[
        ShiftReportPdfLine(l10n.reportCashSummary, heading: true),
        ShiftReportPdfLine(
          l10n.reportTotalOpeningCash,
          value: CurrencyUtils.formatRupiah(report.openingCash),
        ),
        ShiftReportPdfLine(
          l10n.reportTotalCashSales,
          value: CurrencyUtils.formatRupiah(_cashSalesTotal),
        ),
        ShiftReportPdfLine(
          l10n.reportTotalCashExpenses,
          value: CurrencyUtils.formatRupiah(report.drawerExpenses),
        ),
        ShiftReportPdfLine(
          l10n.reportTotalClosingCash,
          value: CurrencyUtils.formatRupiah(report.countedCash),
          bold: true,
        ),
        ShiftReportPdfLine(
          l10n.reportVariance,
          value: CurrencyUtils.formatRupiah(report.variance),
          bold: true,
        ),
      ],
      if (_showPriceAdjustment) ...[
        ShiftReportPdfLine(l10n.reportPriceAdjustment, heading: true),
        ShiftReportPdfLine(
          l10n.reportTaxReceived,
          value: CurrencyUtils.formatRupiah(_sumTax()),
        ),
        ShiftReportPdfLine(
          l10n.reportPriceAddition,
          value: CurrencyUtils.formatRupiah(0),
        ),
        ShiftReportPdfLine(
          l10n.reportPriceReduction,
          value: CurrencyUtils.formatRupiah(_sumDiscount()),
        ),
      ],
      if (_showTransactionInfo) ...[
        ShiftReportPdfLine(l10n.reportTransactionInfo, heading: true),
        ShiftReportPdfLine(
          l10n.reportCompletedTransactions,
          value: '${report.transactionCount}',
        ),
      ],
      ShiftReportPdfLine(l10n.reportSoldProducts, heading: true),
      for (final product in _soldProducts())
        ShiftReportPdfLine(product.key, value: l10n.reportQty(product.value)),
    ];
    return ShiftReportPdfService.buildShiftReportPdf(
      title: l10n.reportCashierTab,
      subtitle:
          '${report.cashierName.isEmpty ? l10n.reportCashierRole : report.cashierName}'
          ' · ${l10n.reportDone}',
      storeName: report.storeName.isEmpty
          ? l10n.shiftStoreFallback
          : report.storeName,
      lines: lines,
    );
  }

  Future<void> _print() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await _buildPdf(l10n);
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.reportExportFailed,
      );
    }
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final bytes = await _buildPdf(l10n);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'laporan_kasir_${widget.report.id}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.shiftShareFailed,
      );
    }
  }

  Future<void> _download() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final pdf = await _buildPdf(l10n);
      // Simpan sebagai file PDF di folder dokumen aplikasi.
      final file = await widget.exportService.saveExportBytes(
        pdf,
        'laporan_kasir_${widget.report.id}.pdf',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.exportDone} ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.reportExportFailed,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final report = widget.report;

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.cashierName.isEmpty
                              ? l10n.reportCashierRole
                              : report.cashierName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              l10n.reportCashierRole,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.successSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                l10n.reportDone,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('shift-detail-close-button'),
                    onPressed: () => Navigator.pop(context),
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _labelled(
                            l10n.reportOpenTime,
                            _formatTime(report.startedAt),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _labelled(
                            l10n.reportCloseTime,
                            _formatTime(report.closedAt),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _row(l10n.reportCashTransactions, _cashSalesTotal),
                    _row(
                      l10n.reportNonCashTransactions,
                      report.totalSales - _cashSalesTotal,
                    ),
                    const Divider(height: 18),
                    _row(
                      l10n.reportTotalSales,
                      report.totalSales,
                      bold: true,
                      valueColor: context.appColors.accent,
                      labelSize: 14,
                    ),
                    const Divider(height: 24),
                    _sectionHeader(
                      l10n.reportPaymentMethods,
                      toggleKey: const Key('shift-detail-toggle-methods'),
                      shown: _showMethods,
                      onChanged: (value) =>
                          setState(() => _showMethods = value),
                    ),
                    if (_showMethods) ...[
                      const SizedBox(height: 6),
                      for (final method in PaymentMethod.values) ...[
                        _row(
                          paymentMethodLabel(method, l10n),
                          _paymentTotals[method] ?? 0,
                        ),
                        for (final item in ShiftReport.sortedItems(
                          _itemsByPayment[method.name] ?? const {},
                        ))
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 14,
                              bottom: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.key,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Text(
                                  '×${item.value}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                    const Divider(height: 24),
                    Text(
                      l10n.reportCashSummary,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _row(l10n.reportTotalOpeningCash, report.openingCash),
                    _row(l10n.reportTotalCashSales, _cashSalesTotal),
                    _row(l10n.reportTotalCashExpenses, report.drawerExpenses),
                    _row(
                      l10n.reportTotalClosingCash,
                      report.countedCash,
                      bold: true,
                      valueColor: context.appColors.accent,
                    ),
                    const Divider(height: 18),
                    _row(l10n.reportVariance, report.variance, bold: true),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.appColors.accentSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.reportVarianceFormula,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    _sectionHeader(
                      l10n.reportPriceAdjustment,
                      toggleKey: const Key('shift-detail-toggle-price'),
                      shown: _showPriceAdjustment,
                      onChanged: (value) =>
                          setState(() => _showPriceAdjustment = value),
                    ),
                    if (_showPriceAdjustment) ...[
                      const SizedBox(height: 6),
                      _row(l10n.reportTaxReceived, _sumTax()),
                      _row(l10n.reportPriceAddition, 0),
                      _row(l10n.reportPriceReduction, _sumDiscount()),
                    ],
                    const Divider(height: 24),
                    _sectionHeader(
                      l10n.reportTransactionInfo,
                      toggleKey: const Key('shift-detail-toggle-info'),
                      shown: _showTransactionInfo,
                      onChanged: (value) =>
                          setState(() => _showTransactionInfo = value),
                    ),
                    if (_showTransactionInfo) ...[
                      const SizedBox(height: 6),
                      _plainRow(
                        l10n.reportCompletedTransactions,
                        '${report.transactionCount}',
                      ),
                    ],
                    const Divider(height: 24),
                    Text(
                      l10n.reportSoldProducts,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_soldProducts().isEmpty)
                      Text(l10n.noData, style: theme.textTheme.bodySmall)
                    else
                      for (final product in _soldProducts())
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  product.key,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                l10n.reportQty(product.value),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    key: const Key('shift-detail-print-button'),
                    tooltip: l10n.receiptPrint,
                    onPressed: _print,
                    icon: const Icon(Icons.print_outlined),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    key: const Key('shift-detail-share-button'),
                    tooltip: l10n.share,
                    onPressed: _share,
                    icon: const Icon(Icons.share_outlined),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('shift-detail-download-button'),
                      onPressed: _isExporting ? null : _download,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download),
                      label: Text(l10n.reportDownload),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(
    String label, {
    required Key toggleKey,
    required bool shown,
    required ValueChanged<bool> onChanged,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        Container(
          key: toggleKey,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.7,
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _toggleChip(l10n.reportHide, !shown, () => onChanged(false)),
              _toggleChip(l10n.reportShow, shown, () => onChanged(true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toggleChip(String label, bool selected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
          ),
        ),
      ),
    );
  }

  Widget _labelled(String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _row(
    String label,
    double value, {
    bool bold = false,
    Color? valueColor,
    double labelSize = 13,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: labelSize,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyUtils.formatRupiah(value),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: labelSize,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _plainRow(String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
