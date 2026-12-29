import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/financial_service.dart';
import '../services/financial_csv_export_service.dart';
import '../services/financial_pdf_service.dart';
import '../services/pos_export_service.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../utils/financial_period.dart';
import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../services/waste_service.dart';
import '../services/accountant_export_service.dart';
import '../utils/error_handler.dart';
import '../widgets/financial/pl_report_widget.dart';
import '../widgets/financial/cash_flow_report_widget.dart';
import '../widgets/financial/report_type_selector.dart';
import '../widgets/common/date_range_selector.dart';
import '../widgets/common/pdf_export_button.dart';
import 'package:printing/printing.dart';
import '../themes/app_colors.dart';

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;
  FinancialService? _financialService;

  bool _isLoading = true;
  bool _isGeneratingPdf = false;
  bool _isExportingCsv = false;
  Map<String, dynamic>? _previousSummary;
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedReport = 'pl'; // 'pl' or 'cashflow'

  // P&L Data
  double _revenue = 0.0;
  double _cogs = 0.0;
  double _waste = 0.0;
  double _expenses = 0.0;
  double _profit = 0.0;
  double _profitMargin = 0.0;
  Map<PaymentMethod, double> _revenueByMethod = {};
  Map<ExpenseCategory, double> _expensesByCategory = {};

  // Cash Flow Data
  double _operatingCashFlow = 0.0;
  double _investingCashFlow = 0.0;
  double _financingCashFlow = 0.0;
  double _netCashFlow = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  /// Ekspor satu bulan (bulan dari tanggal mulai filter) sebagai zip CSV.
  Future<void> _exportAccountant() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final file = await AccountantExportService().exportMonth(
        _startDate ?? DateTime.now(),
      );
      if (!mounted) return;
      await PosExportService().shareExportFile(file, text: l10n.exportDone);
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
    }
  }

  Future<void> _initializeService() async {
    try {
      final posService = await _databaseService.posTransactionService;
      final expenseService = await _databaseService.expenseService;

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
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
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

      setState(() {
        _previousSummary = previous;
        _revenue = summary['revenue'] as double;
        _cogs = (summary['cogs'] as num?)?.toDouble() ?? 0.0;
        _waste = (summary['waste'] as num?)?.toDouble() ?? 0.0;
        _expenses = summary['expenses'] as double;
        _profit = summary['profit'] as double;
        _profitMargin = summary['profitMargin'] as double;
        _revenueByMethod =
            summary['revenueByPaymentMethod'] as Map<PaymentMethod, double>;
        _expensesByCategory =
            summary['expensesByCategory'] as Map<ExpenseCategory, double>;

        // Calculate cash flow
        _operatingCashFlow =
            _revenue - _expenses; // Simplified: revenue - expenses
        _investingCashFlow = 0.0; // No investing activities tracked yet
        _financingCashFlow = 0.0; // No financing activities tracked yet
        _netCashFlow =
            _operatingCashFlow + _investingCashFlow + _financingCashFlow;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.loadFinancialFailed ??
            'Gagal memuat data keuangan',
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onDateRangeSelected(DateTimeRange? range) {
    setState(() {
      if (range != null) {
        _startDate = range.start;
        _endDate = range.end;
      } else {
        _startDate = null;
        _endDate = null;
      }
    });
    _loadFinancialData();
  }

  void _clearDateFilter() {
    _onDateRangeSelected(null);
  }

  Future<void> _exportCsv() async {
    if (_isExportingCsv || _financialService == null) return;
    setState(() => _isExportingCsv = true);
    try {
      final csv = FinancialCsvExportService().buildStatementCsv(
        revenue: _revenue,
        cogs: _cogs,
        expenses: _expenses,
        profit: _profit,
        profitMargin: _profitMargin,
        previous: _previousSummary,
        startDate: _startDate,
        endDate: _endDate,
      );
      final stamp = DateTime.now();
      final filename =
          'laporan_${_selectedReport}_${stamp.year}'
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
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.csvExportFailed ??
            'Gagal mengekspor CSV',
      );
    } finally {
      if (mounted) setState(() => _isExportingCsv = false);
    }
  }

  Future<void> _generatePdfReport() async {
    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final pdf = _selectedReport == 'pl'
          ? await FinancialPdfService.generatePLReport(
              revenue: _revenue,
              expenses: _expenses,
              cogs: _cogs,
              profit: _profit,
              profitMargin: _profitMargin,
              revenueByMethod: _revenueByMethod,
              expensesByCategory: _expensesByCategory,
              startDate: _startDate,
              endDate: _endDate,
            )
          : await FinancialPdfService.generateCashFlowReport(
              revenue: _revenue,
              expenses: _expenses,
              operatingCashFlow: _operatingCashFlow,
              investingCashFlow: _investingCashFlow,
              financingCashFlow: _financingCashFlow,
              netCashFlow: _netCashFlow,
              startDate: _startDate,
              endDate: _endDate,
            );

      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.reportExportFailed ??
            'Gagal mengekspor laporan',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  Widget _buildComparison(BuildContext context, {required bool cashFlow}) {
    final previous = _previousSummary;
    if (previous == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;

    final previousRevenue = (previous['revenue'] as num).toDouble();
    final previousExpenses = (previous['expenses'] as num).toDouble();
    final previousProfit = (previous['profit'] as num).toDouble();
    final previousCogs = (previous['cogs'] as num?)?.toDouble() ?? 0;

    final rows = <(String, double, double, bool)>[
      (l10n?.revenue ?? 'Pendapatan', _revenue, previousRevenue, true),
      if (!cashFlow) (l10n?.cogsShort ?? 'HPP', _cogs, previousCogs, false),
      (l10n?.expenses ?? 'Pengeluaran', _expenses, previousExpenses, false),
      if (cashFlow)
        (
          l10n?.netCashFlow ?? 'Arus kas bersih',
          _netCashFlow,
          previousRevenue - previousExpenses,
          true,
        )
      else
        (l10n?.netProfitLower ?? 'Laba bersih', _profit, previousProfit, true),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.comparisonTitle ?? 'Perbandingan dengan periode sebelumnya',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            for (final row in rows) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      row.$1,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ),
                  Text(
                    CurrencyUtils.formatRupiah(row.$2),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 76,
                    child: _deltaText(
                      row.$2,
                      row.$3,
                      row.$4,
                      emerald,
                      rose,
                      muted,
                      l10n,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 2),
            Text(
              l10n?.comparisonHint ??
                  'Persentase dihitung dari nilai periode sebelumnya.',
              style: TextStyle(fontSize: 13, color: muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deltaText(
    double current,
    double previous,
    bool upIsGood,
    Color emerald,
    Color rose,
    Color muted,
    AppLocalizations? l10n,
  ) {
    if (previous == 0) {
      return Text(
        current == 0 ? '-' : (l10n?.newValue ?? 'Baru'),
        textAlign: TextAlign.end,
        style: TextStyle(fontSize: 13, color: muted),
      );
    }
    final change = (current - previous) / previous.abs() * 100;
    if (change.abs() < 0.05) {
      return Text(
        l10n?.sameValue ?? 'Sama',
        textAlign: TextAlign.end,
        style: TextStyle(fontSize: 13, color: muted),
      );
    }
    final isGood = (change > 0) == upIsGood;
    return Text(
      '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
      textAlign: TextAlign.end,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isGood ? emerald : rose,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.financialReportsTitle ?? 'Laporan Keuangan'),
        // Tombol di AppBar duduk di atas hijau tua, sedangkan gaya bawaan
        // OutlinedButton/ElevatedButton memakai warna primary dan outline abu
        // dari color scheme terang — teksnya jadi hijau di atas hijau. Di sini
        // keduanya dipaksa putih agar terbaca.
        actions: [
          Theme(
            data: Theme.of(context).copyWith(
              outlinedButtonTheme: OutlinedButtonThemeData(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
              ),
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const Key('financial-reports-accountant-button'),
                  onPressed: _isLoading ? null : _exportAccountant,
                  color: Colors.white,
                  tooltip: l10n?.exportAccountant ?? 'Ekspor untuk akuntan',
                  icon: const Icon(Icons.archive_outlined),
                ),
                IconButton(
                  key: const Key('financial-reports-csv-button'),
                  onPressed: _isExportingCsv || _isLoading ? null : _exportCsv,
                  color: Colors.white,
                  tooltip: l10n?.exportCsv ?? 'Ekspor CSV',
                  icon: _isExportingCsv
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(AppIcons.csv),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: DateRangeSelector(
                    startDate: _startDate,
                    endDate: _endDate,
                    onDateRangeSelected: _onDateRangeSelected,
                    onClear: _clearDateFilter,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: PdfExportButton(
                    onExport: _generatePdfReport,
                    isLoading: _isGeneratingPdf || _isLoading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Report type selector
                ReportTypeSelector(
                  selectedReport: _selectedReport,
                  onReportTypeChanged: (value) {
                    setState(() {
                      _selectedReport = value;
                    });
                  },
                ),
                // Report content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_previousSummary != null &&
                            _selectedReport == 'pl') ...[
                          _buildComparison(context, cashFlow: false),
                          const SizedBox(height: 16),
                        ],
                        _selectedReport == 'pl'
                            ? PLReportWidget(
                                revenue: _revenue,
                                expenses: _expenses,
                                cogs: _cogs,
                                waste: _waste,
                                profit: _profit,
                                profitMargin: _profitMargin,
                                revenueByMethod: _revenueByMethod,
                                expensesByCategory: _expensesByCategory,
                                startDate: _startDate,
                                endDate: _endDate,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_previousSummary != null) ...[
                                    _buildComparison(context, cashFlow: true),
                                    const SizedBox(height: 16),
                                  ],
                                  CashFlowReportWidget(
                                    revenue: _revenue,
                                    expenses: _expenses,
                                    operatingCashFlow: _operatingCashFlow,
                                    investingCashFlow: _investingCashFlow,
                                    financingCashFlow: _financingCashFlow,
                                    netCashFlow: _netCashFlow,
                                    startDate: _startDate,
                                    endDate: _endDate,
                                  ),
                                ],
                              ),
                      ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
