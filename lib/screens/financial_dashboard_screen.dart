import 'dart:async';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../services/financial_service.dart';
import '../services/financial_pdf_service.dart';
import '../services/profit_target_service.dart';
import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../utils/app_icons.dart';
import '../utils/error_handler.dart';
import '../utils/financial_period.dart';
import '../utils/profit_target.dart';
import 'add_edit_expense_screen.dart';
import '../widgets/financial/financial_summary_cards.dart';
import '../widgets/financial/revenue_payment_chart.dart';
import '../widgets/financial/expenses_category_chart.dart';
import '../widgets/financial/profit_target_card.dart';
import '../widgets/shell/shell_models.dart';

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
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  final MenuController _periodMenuController = MenuController();

  FinancialService? _financialService;
  FinancialPeriod _period = FinancialPeriod.today;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = true;
  bool _isExporting = false;
  Map<String, dynamic>? _financialSummary;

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

      if (!mounted) return;
      setState(() {
        _financialSummary = summary;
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
        customMessage: 'Gagal memuat data keuangan',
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
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
      helpText: 'Pilih Periode Laporan',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Simpan',
      fieldStartLabelText: 'Tanggal Mulai',
      fieldEndLabelText: 'Tanggal Akhir',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _period = FinancialPeriod.custom;
      _startDate = picked.start;
      _endDate = picked.end;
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
        customMessage: 'Gagal mengekspor laporan',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  String get _periodLabel {
    if (_period == FinancialPeriod.custom) {
      return 'Rentang Tanggal';
    }
    return financialPeriodLabel(_period);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageHeader(
        title: 'Dashboard Keuangan',
        subtitle: 'Pendapatan, pengeluaran, dan profit pada periode ini.',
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
                      Text(financialPeriodLabel(period)),
                    ],
                  ),
                ),
              const Divider(height: 1),
              MenuItemButton(
                key: const Key('financial-period-custom'),
                onPressed: _pickCustomRange,
                child: const Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Icon(Icons.date_range, size: 16),
                    ),
                    Text('Pilih Rentang Tanggal...'),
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
                    Text('Periode: $_periodLabel'),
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
            label: const Text('Ekspor Laporan'),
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

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = _financialSummary;
    if (summary == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.donut_large_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tidak ada data keuangan pada periode ini',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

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
                FinancialSummaryCards(
                  revenue: summary['revenue'] as double,
                  expenses: summary['expenses'] as double,
                  // Ringkasan dari service versi lama tidak punya HPP; anggap
                  // tidak ada HPP agar kartu tetap bisa dirender.
                  grossProfit:
                      (summary['grossProfit'] as num?)?.toDouble() ??
                      (summary['profit'] as num).toDouble(),
                  profit: summary['profit'] as double,
                  profitMargin: summary['profitMargin'] as double,
                ),
                const SizedBox(height: 20),
                ProfitTargetCard(
                  target: _profitTarget,
                  achieved: _targetPeriodProfit,
                  soldUnits: _targetPeriodSoldUnits,
                  periodLabel: profitTargetRangeLabel(_profitTargetPeriod),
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

  Widget _buildCharts(Map<String, dynamic> summary) {
    final revenueCard = _buildChartCard(
      key: const Key('financial-revenue-chart-card'),
      icon: AppIcons.payment,
      iconColor: const Color(0xFF8B5CF6),
      title: 'Pendapatan per Metode Pembayaran',
      child: RevenuePaymentChart(
        revenueByMethod:
            summary['revenueByPaymentMethod'] as Map<PaymentMethod, double>,
      ),
    );

    final expensesCard = _buildChartCard(
      key: const Key('financial-expenses-chart-card'),
      icon: AppIcons.money,
      iconColor: const Color(0xFFF59E0B),
      title: 'Pengeluaran per Kategori',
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
