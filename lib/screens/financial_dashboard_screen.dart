import 'package:flutter/material.dart';
import '../services/local_database_service.dart';
import '../services/financial_service.dart';
import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../utils/app_icons.dart';
import '../utils/error_handler.dart';
import 'financial_reports_screen.dart';
import 'package:intl/intl.dart';
import '../widgets/financial/financial_summary_cards.dart';
import '../widgets/financial/revenue_payment_chart.dart';
import '../widgets/financial/expenses_category_chart.dart';
import '../widgets/shell/shell_models.dart';

class FinancialDashboardScreen extends StatefulWidget {
  const FinancialDashboardScreen({super.key});

  @override
  State<FinancialDashboardScreen> createState() => _FinancialDashboardScreenState();
}

class _FinancialDashboardScreenState extends State<FinancialDashboardScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  FinancialService? _financialService;
  
  bool _isLoading = true;
  Map<String, dynamic>? _financialSummary;
  DateTime? _startDate;
  DateTime? _endDate;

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
        _financialSummary = summary;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e, customMessage: 'Failed to load financial data');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadFinancialData();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
    _loadFinancialData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageHeader(
        title: 'Dashboard Keuangan',
        subtitle: 'Pendapatan, pengeluaran, dan profit pada periode ini.',
        actions: [
          IconButton(
            icon: Icon(AppIcons.filter),
            onPressed: _selectDateRange,
            tooltip: 'Filter Tanggal',
          ),
          if (_startDate != null || _endDate != null)
            IconButton(
              icon: Icon(AppIcons.cancel),
              onPressed: _clearDateFilter,
              tooltip: 'Hapus Filter',
            ),
          IconButton(
            icon: Icon(AppIcons.report),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FinancialReportsScreen(),
                ),
              );
            },
            tooltip: 'Laporan Keuangan',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _financialSummary == null
              ? const Center(child: Text('No financial data available'))
              : RefreshIndicator(
                  onRefresh: _loadFinancialData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date range indicator
                        if (_startDate != null || _endDate != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(AppIcons.expiryDate, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  'Periode: ${_startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : 'Awal'} - ${_endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : 'Akhir'}',
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),

                        // Financial Summary Cards
                        FinancialSummaryCards(
                          revenue: _financialSummary!['revenue'] as double,
                          expenses: _financialSummary!['expenses'] as double,
                          profit: _financialSummary!['profit'] as double,
                          profitMargin: _financialSummary!['profitMargin'] as double,
                        ),

                        const SizedBox(height: 16),

                        // Revenue by Payment Method
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(AppIcons.payment, color: Colors.purple),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Pendapatan per Metode Pembayaran',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                RevenuePaymentChart(
                                  revenueByMethod: _financialSummary!['revenueByPaymentMethod'] as Map<PaymentMethod, double>,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Expenses by Category
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(AppIcons.money, color: Colors.orange),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Pengeluaran per Kategori',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                ExpensesCategoryChart(
                                  expensesByCategory: _financialSummary!['expensesByCategory'] as Map<ExpenseCategory, double>,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

}

