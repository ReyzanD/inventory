import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../services/waste_service.dart';
import '../services/financial_service.dart';
import '../services/financial_csv_export_service.dart';
import '../services/financial_pdf_service.dart';
import '../services/pos_export_service.dart';
import '../services/profit_target_service.dart';
import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../models/financial_kpi_metric.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import '../utils/date_range_utils.dart';
import '../utils/error_handler.dart';
import '../utils/financial_period.dart';
import '../utils/profit_target.dart';
import 'add_edit_expense_screen.dart';
import 'financial_kpi_detail_screen.dart';
import 'inventory_screen.dart';
import 'notification_screen.dart';
import 'pos_screen.dart';
import 'restock_suggestions_screen.dart';
import 'settings_screen.dart';
import '../widgets/financial/financial_summary_cards.dart';
import '../widgets/financial/revenue_payment_chart.dart';
import '../widgets/financial/expenses_category_chart.dart';
import '../widgets/financial/profit_target_card.dart';
import '../widgets/financial/operational_action_queue.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

class FinancialDashboardScreen extends StatefulWidget {
  /// Optional service used by widget tests and previews. Production screens
  /// leave this null and initialize the service from the local database.
  final FinancialService? financialService;

  /// Rentang awal, dipakai saat layar dibuka dari chip target di top bar agar
  /// filter periode langsung cocok dengan periode target.
  final DateTime? initialStart;
  final DateTime? initialEnd;

  const FinancialDashboardScreen({
    super.key,
    this.financialService,
    this.initialStart,
    this.initialEnd,
  });

  @override
  State<FinancialDashboardScreen> createState() =>
      _FinancialDashboardScreenState();
}

class _FinancialDashboardScreenState extends State<FinancialDashboardScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;
  final MenuController _periodMenuController = MenuController();

  FinancialService? _financialService;
  FinancialPeriod _period = FinancialPeriod.today;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = true;
  bool _isExporting = false;
  bool _isExportingCsv = false;
  Map<String, dynamic>? _financialSummary;
  Map<String, dynamic>? _previousSummary;

  InventoryProvider? _inventoryProvider;
  Timer? _reloadTimer;

  /// Target dan laba periode berjalan untuk kartu progres target keuntungan.
  double _profitTarget = 0;
  ProfitTargetPeriod _profitTargetPeriod = ProfitTargetPeriod.monthly;
  double _targetPeriodProfit = 0;
  int _targetPeriodSoldUnits = 0;

  @override
  void initState() {
    super.initState();
    _applyInitialRange();

    if (widget.financialService != null) {
      _financialService = widget.financialService;
      _loadFinancialData();
    } else {
      _initializeService();
    }
  }

  void _applyInitialRange() {
    final start = widget.initialStart;
    final end = widget.initialEnd;
    if (start == null || end == null) {
      final range = financialPeriodRange(_period);
      _startDate = range.start;
      _endDate = range.end;
      return;
    }

    // Periode target harian/mingguan tidak punya preset, jadi pakai rentang
    // kustom agar angkanya persis sama dengan target.
    _period = FinancialPeriod.custom;
    _startDate = start;
    _endDate = end;
  }

  @override
  void didUpdateWidget(covariant FinancialDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final start = widget.initialStart;
    final end = widget.initialEnd;
    if (start == null || end == null) return;
    if (start == oldWidget.initialStart && end == oldWidget.initialEnd) return;

    _applyInitialRange();
    setState(() {});
    _loadFinancialData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Injected services (tests/previews) do not need a provider listener.
    if (widget.financialService != null) return;

    final provider = Provider.of<InventoryProvider>(context, listen: false);
    if (identical(provider, _inventoryProvider)) return;
    _inventoryProvider?.removeListener(_scheduleReload);
    _inventoryProvider = provider;
    provider.addListener(_scheduleReload);
    if (provider.inventoryItems.isEmpty && !provider.isLoadingInventory) {
      provider.loadInventoryItems();
    }
  }

  /// Stok/produk berubah berarti angka pendapatan/HPP/biaya bisa berubah.
  void _scheduleReload() {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _loadFinancialData();
    });
  }

  @override
  void dispose() {
    _reloadTimer?.cancel();
    _inventoryProvider?.removeListener(_scheduleReload);
    _periodMenuController.close();
    super.dispose();
  }

  Future<void> _initializeService() async {
    try {
      final posService = await _databaseService.posTransactionService;
      final expenseService = await _databaseService.expenseService;

      if (!mounted) return;
      setState(() {
        _financialService = FinancialService(
          posTransactionService: posService,
          expenseService: expenseService,
          productLoader: () => _databaseService.getAllProducts(),
          inventoryLoader: () => _databaseService.getAllInventoryItems(),
          wasteLoader: () => WasteService().getAll(),
        );
      });

      _loadFinancialData();
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, error);
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFinancialData() async {
    if (_financialService == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final summary = await _financialService!.getFinancialSummary(
        startDate: _startDate,
        endDate: _endDate,
      );

      // Periode sebelumnya dipakai untuk chip perubahan pada kartu KPI.
      // Kegagalannya tidak boleh menggagalkan angka periode berjalan.
      Map<String, dynamic>? previous;
      final previousRange = previousPeriodRange(
        start: _startDate,
        end: _endDate,
      );
      if (previousRange != null) {
        try {
          previous = await _financialService!.getFinancialSummary(
            startDate: previousRange.start,
            endDate: previousRange.end,
          );
        } catch (_) {
          previous = null;
        }
      }

      if (!mounted) return;
      setState(() {
        _financialSummary = summary;
        _previousSummary = previous;
        _targetPeriodProfit = (summary['profit'] as num).toDouble();
        _isLoading = false;
      });

      // Target dimuat setelah data utama tampil: penyimpanan preferensi yang
      // lambat/tidak tersedia tidak boleh menahan dashboard di status loading.
      await _loadProfitTarget();
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.loadFinancialFailed ??
            'Gagal memuat data keuangan',
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Baca target keuntungan periode berjalan untuk kartu progres, memakai
  /// loader yang sama dengan dashboard utama.
  Future<void> _loadProfitTarget() async {
    final progress = await ProfitTargetService(
      financialService: () async => _financialService!,
    ).load();
    if (!mounted || progress == null) return;

    setState(() {
      _profitTarget = progress.target;
      _profitTargetPeriod = progress.period;
      _targetPeriodProfit = progress.profit;
      _targetPeriodSoldUnits = progress.soldUnits;
    });
  }

  void _applyPeriod(FinancialPeriod period) {
    if (period == FinancialPeriod.custom) {
      _pickCustomRange();
      return;
    }

    final range = financialPeriodRange(period);
    setState(() {
      _period = period;
      _startDate = range.start;
      _endDate = range.end;
    });
    _loadFinancialData();
  }

  Future<void> _pickCustomRange() async {
    final firstDate = DateTime(2020);
    final lastDate = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialPickerDateRange(
        start: _startDate,
        end: _endDate,
        firstDate: firstDate,
        lastDate: lastDate,
      ),
      helpText:
          AppLocalizations.of(context)?.selectReportPeriod ??
          'Pilih Periode Laporan',
      cancelText: AppLocalizations.of(context)?.cancel ?? 'Batal',
      confirmText: AppLocalizations.of(context)?.applyFilter ?? 'Terapkan',
      saveText: AppLocalizations.of(context)?.save ?? 'Simpan',
      fieldStartLabelText:
          AppLocalizations.of(context)?.startDate ?? 'Tanggal Mulai',
      fieldEndLabelText:
          AppLocalizations.of(context)?.endDate ?? 'Tanggal Akhir',
    );

    if (picked == null || !mounted) return;

    final range = inclusiveDateRange(picked.start, picked.end);
    setState(() {
      _period = FinancialPeriod.custom;
      _startDate = range.start;
      _endDate = range.end;
    });
    _loadFinancialData();
  }

  /// Pilih satu hari saja tanpa harus mengetuk tanggal yang sama dua kali di
  /// pemilih rentang.
  Future<void> _pickSingleDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText:
          AppLocalizations.of(context)?.selectSingleDate ??
          'Pilih Satu Tanggal',
      cancelText: AppLocalizations.of(context)?.cancel ?? 'Batal',
      confirmText: AppLocalizations.of(context)?.applyFilter ?? 'Terapkan',
    );

    if (picked == null || !mounted) return;

    final range = inclusiveDateRange(picked, picked);
    setState(() {
      _period = FinancialPeriod.custom;
      _startDate = range.start;
      _endDate = range.end;
    });
    _loadFinancialData();
  }

  Future<void> _openAddExpense() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => const AddEditExpenseScreen()),
    );
    if (!mounted) return;
    if (saved == true) {
      _loadFinancialData();
    }
  }

  /// Buka POS dari keadaan kosong agar kasir bisa mencatat penjualan.
  Future<void> _openPos() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const POSScreen()));
    if (mounted) _loadFinancialData();
  }

  /// Buka satu layar rincian KPI yang dipakai bersama oleh semua kartu.
  void _openKpiDetail(FinancialKpiMetric metric) {
    final service = _financialService;
    if (service == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FinancialKpiDetailScreen(
          financialService: service,
          metric: metric,
          startDate: _startDate,
          endDate: _endDate,
          periodLabel: _periodLabel,
        ),
      ),
    );
  }

  void _openLowStockInventory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const InventoryScreen(initialShowLowStockOnly: true),
      ),
    );
  }

  void _openExpiryInventory() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NotificationScreen()));
  }

  void _openRestockSuggestions() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RestockSuggestionsScreen()));
  }

  /// Buka Pengaturan dan langsung menuju bagian Target Keuntungan.
  Future<void> _openProfitTargetSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(focusProfitTarget: true),
      ),
    );
    if (mounted) _loadProfitTarget();
  }

  Future<void> _exportReport() async {
    final summary = _financialSummary;
    if (summary == null || _isExporting) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final pdf = await FinancialPdfService.generatePLReport(
        revenue: summary['revenue'] as double,
        expenses: summary['expenses'] as double,
        cogs: (summary['cogs'] as num?)?.toDouble() ?? 0,
        profit: summary['profit'] as double,
        profitMargin: summary['profitMargin'] as double,
        revenueByMethod:
            summary['revenueByPaymentMethod'] as Map<PaymentMethod, double>,
        expensesByCategory:
            summary['expensesByCategory'] as Map<ExpenseCategory, double>,
        startDate: _startDate,
        endDate: _endDate,
      );
      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.reportExportFailed ??
            'Gagal mengekspor laporan',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _exportCsv() async {
    final service = _financialService;
    final summary = _financialSummary;
    if (service == null || summary == null || _isExportingCsv) return;

    setState(() => _isExportingCsv = true);
    try {
      final breakdown = await service.getFinancialBreakdown(
        startDate: _startDate,
        endDate: _endDate,
      );
      final csv = FinancialCsvExportService().buildReportCsv(
        breakdown: breakdown,
        summary: summary,
        previous: _previousSummary,
        startDate: _startDate,
        endDate: _endDate,
      );
      final stamp = DateTime.now();
      final filename =
          'laporan_keuangan_${stamp.year}'
          '${stamp.month.toString().padLeft(2, '0')}'
          '${stamp.day.toString().padLeft(2, '0')}.csv';
      final exporter = PosExportService();
      final file = await exporter.saveExportFile(csv, filename);
      if (!mounted) return;
      await exporter.shareExportFile(
        file,
        text:
            AppLocalizations.of(context)?.financialCsvShareText ??
            'Laporan keuangan (CSV)',
      );
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.csvExportFailed ??
            'Gagal mengekspor CSV',
      );
    } finally {
      if (mounted) setState(() => _isExportingCsv = false);
    }
  }

  String get _periodLabel {
    final l10n = AppLocalizations.of(context);
    if (_period == FinancialPeriod.custom) {
      return l10n?.dateRange ?? 'Rentang Tanggal';
    }
    return financialPeriodLabel(_period, l10n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageHeader(
        title: l10n?.financialDashboardTitle ?? 'Dashboard Keuangan',
        subtitle:
            l10n?.financialDashboardSubtitle ??
            'Pendapatan, pengeluaran, dan profit pada periode ini.',
        actions: [
          MenuAnchor(
            controller: _periodMenuController,
            menuChildren: [
              for (final period in const [
                FinancialPeriod.today,
                FinancialPeriod.thisWeek,
                FinancialPeriod.thisMonth,
                FinancialPeriod.thisYear,
                FinancialPeriod.lastMonth,
                FinancialPeriod.allTime,
              ])
                MenuItemButton(
                  key: Key('financial-period-${period.name}'),
                  onPressed: () => _applyPeriod(period),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: _period == period
                            ? const Icon(Icons.check, size: 16)
                            : null,
                      ),
                      Text(financialPeriodLabel(period, l10n)),
                    ],
                  ),
                ),
              const Divider(height: 1),
              MenuItemButton(
                key: const Key('financial-period-single-day'),
                onPressed: _pickSingleDay,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 22,
                      child: Icon(Icons.today_outlined, size: 16),
                    ),
                    Text(
                      l10n?.selectSingleDate ?? 'Pilih Satu Tanggal...',
                    ),
                  ],
                ),
              ),
              MenuItemButton(
                key: const Key('financial-period-custom'),
                onPressed: _pickCustomRange,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 22,
                      child: Icon(Icons.date_range, size: 16),
                    ),
                    Text(l10n?.selectDateRange ?? 'Pilih Rentang Tanggal...'),
                  ],
                ),
              ),
            ],
            builder: (context, controller, _) {
              return OutlinedButton.icon(
                key: const Key('financial-period-selector'),
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                icon: Icon(AppIcons.expiryDate, size: 18),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n?.periodLabel(_periodLabel) ??
                          'Periode: $_periodLabel',
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.arrow_drop_down, size: 18),
                  ],
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
          ),
          IconButton(
            key: const Key('financial-csv-export-button'),
            tooltip: l10n?.exportCsv ?? 'Ekspor CSV',
            onPressed: _isExportingCsv || _financialSummary == null
                ? null
                : _exportCsv,
            icon: _isExportingCsv
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(AppIcons.csv),
          ),
          OutlinedButton.icon(
            key: const Key('financial-export-button'),
            onPressed: _isExporting || _financialSummary == null
                ? null
                : _exportReport,
            icon: _isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(AppIcons.download, size: 18),
            label: Text(l10n?.exportReport ?? 'Ekspor Laporan'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  String _formatDateRangeLabel(AppLocalizations? l10n) {
    final start = _startDate;
    final end = _endDate;
    if (start == null || end == null) {
      return l10n?.periodAllTime ?? 'Semua Waktu';
    }
    final locale = Localizations.maybeLocaleOf(context)?.toLanguageTag();
    final formatter = DateFormat('d MMM yyyy', locale);
    final sameDay =
        start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
    if (sameDay) {
      return formatter.format(start);
    }
    return '${formatter.format(start)} – ${formatter.format(end)}';
  }

  Widget _buildPeriodSummaryBar(BuildContext context, int transactionCount) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rangeLabel = _formatDateRangeLabel(l10n);
    final txCountLabel =
        l10n?.financialTransactionCount(transactionCount) ??
        '$transactionCount transaksi';

    return Container(
      key: const Key('financial-active-period-bar'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.date_range_outlined,
                size: 16,
                color: context.appColors.accent,
              ),
              const SizedBox(width: 6),
              Text(
                '${l10n?.financialActivePeriodSummary ?? 'Periode aktif'}: $_periodLabel',
                key: const Key('financial-active-period-label'),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          Text(
            rangeLabel,
            key: const Key('financial-active-period-range'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              txCountLabel,
              key: const Key('financial-transaction-count'),
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = _financialSummary;
    if (summary == null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPeriodSummaryBar(context, 0),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.donut_large_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context)?.noFinancialDataInPeriod ??
                          'Tidak ada data keuangan pada periode ini',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final transactionCount = (summary['transactionCount'] as num?)?.toInt() ?? 0;

    return RefreshIndicator(
      onRefresh: _loadFinancialData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPeriodSummaryBar(context, transactionCount),
                const SizedBox(height: 14),
                FinancialSummaryCards(
                  revenue: summary['revenue'] as double,
                  cogs: (summary['cogs'] as num?)?.toDouble() ?? 0,
                  expenses: summary['expenses'] as double,
                  // Ringkasan dari service versi lama tidak punya HPP; anggap
                  // tidak ada HPP agar kartu tetap bisa dirender.
                  grossProfit:
                      (summary['grossProfit'] as num?)?.toDouble() ??
                      (summary['profit'] as num).toDouble(),
                  profit: summary['profit'] as double,
                  profitMargin: summary['profitMargin'] as double,
                  onKpiTap: _openKpiDetail,
                  previousValues: _previousMetricValues,
                ),
                const SizedBox(height: 20),
                ProfitTargetCard(
                  target: _profitTarget,
                  achieved: _targetPeriodProfit,
                  soldUnits: _targetPeriodSoldUnits,
                  periodLabel: profitTargetRangeLabel(_profitTargetPeriod),
                  onConfigureTarget: _openProfitTargetSettings,
                ),
                const SizedBox(height: 20),
                OperationalActionQueue(
                  items: _inventoryProvider?.inventoryItems ?? const [],
                  onLowStockTap: _openLowStockInventory,
                  onExpiryTap: _openExpiryInventory,
                  onRestockTap: _openRestockSuggestions,
                ),
                const SizedBox(height: 20),
                _buildCharts(summary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<FinancialKpiMetric, double>? get _previousMetricValues {
    final previous = _previousSummary;
    if (previous == null) return null;
    return {
      FinancialKpiMetric.revenue: (previous['revenue'] as num).toDouble(),
      FinancialKpiMetric.cogs: (previous['cogs'] as num?)?.toDouble() ?? 0,
      FinancialKpiMetric.grossProfit:
          (previous['grossProfit'] as num?)?.toDouble() ?? 0,
      FinancialKpiMetric.expenses: (previous['expenses'] as num).toDouble(),
      FinancialKpiMetric.netProfit: (previous['profit'] as num).toDouble(),
      FinancialKpiMetric.margin:
          (previous['profitMargin'] as num?)?.toDouble() ?? 0,
    };
  }

  Widget _buildCharts(Map<String, dynamic> summary) {
    final revenueCard = _buildChartCard(
      key: const Key('financial-revenue-chart-card'),
      icon: AppIcons.payment,
      iconColor: const Color(0xFF8B5CF6),
      title:
          AppLocalizations.of(context)?.revenueByPaymentMethod ??
          'Pendapatan per Metode Pembayaran',
      child: RevenuePaymentChart(
        revenueByMethod:
            summary['revenueByPaymentMethod'] as Map<PaymentMethod, double>,
        onOpenPos: _openPos,
      ),
    );

    final expensesCard = _buildChartCard(
      key: const Key('financial-expenses-chart-card'),
      icon: AppIcons.money,
      iconColor: const Color(0xFFF59E0B),
      title:
          AppLocalizations.of(context)?.expensesByCategory ??
          'Pengeluaran per Kategori',
      child: ExpensesCategoryChart(
        expensesByCategory:
            summary['expensesByCategory'] as Map<ExpenseCategory, double>,
        onAddExpense: _openAddExpense,
      ),
    );

    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    if (!isDesktop) {
      return Column(
        children: [revenueCard, const SizedBox(height: 20), expensesCard],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: revenueCard),
        const SizedBox(width: 20),
        Expanded(child: expensesCard),
      ],
    );
  }

  Widget _buildChartCard({
    required Key key,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);

    return Card(
      key: key,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(height: 250, child: child),
          ],
        ),
      ),
    );
  }
}
