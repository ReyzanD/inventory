import 'package:flutter/material.dart';
import '../services/local_database_service.dart';
import '../services/financial_service.dart';
import '../services/financial_pdf_service.dart';
import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../utils/error_handler.dart';
import '../widgets/financial/pl_report_widget.dart';
import '../widgets/financial/cash_flow_report_widget.dart';
import '../widgets/financial/report_type_selector.dart';
import '../widgets/common/date_range_selector.dart';
import '../widgets/common/pdf_export_button.dart';
import 'package:printing/printing.dart';

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  FinancialService? _financialService;

  bool _isLoading = true;
  bool _isGeneratingPdf = false;
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedReport = 'pl'; // 'pl' or 'cashflow'

  // P&L Data
  double _revenue = 0.0;
  double _cogs = 0.0;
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

      setState(() {
        _revenue = summary['revenue'] as double;
        _cogs = (summary['cogs'] as num?)?.toDouble() ?? 0.0;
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
        customMessage: 'Failed to load financial data',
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
        customMessage: 'Failed to generate PDF report',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isGeneratingPdf = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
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
                    child: _selectedReport == 'pl'
                        ? PLReportWidget(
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
                        : CashFlowReportWidget(
                            revenue: _revenue,
                            expenses: _expenses,
                            operatingCashFlow: _operatingCashFlow,
                            investingCashFlow: _investingCashFlow,
                            financingCashFlow: _financingCashFlow,
                            netCashFlow: _netCashFlow,
                            startDate: _startDate,
                            endDate: _endDate,
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
