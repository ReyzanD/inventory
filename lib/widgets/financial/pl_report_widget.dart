import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../models/expense.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import 'financial_tooltips.dart';
import 'package:intl/intl.dart';

class PLReportWidget extends StatelessWidget {
  final double revenue;
  final double expenses;

  /// Harga pokok penjualan (HPP) periode ini.
  final double cogs;

  /// Laba bersih (pendapatan - HPP - pengeluaran).
  final double profit;
  final double profitMargin;
  final Map<PaymentMethod, double> revenueByMethod;
  final Map<ExpenseCategory, double> expensesByCategory;
  final DateTime? startDate;
  final DateTime? endDate;

  const PLReportWidget({
    super.key,
    required this.revenue,
    required this.expenses,
    this.cogs = 0,
    required this.profit,
    required this.profitMargin,
    required this.revenueByMethod,
    required this.expensesByCategory,
    this.startDate,
    this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Center(
          child: Column(
            children: [
              Text(
                'LAPORAN LABA RUGI',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                startDate != null && endDate != null
                    ? 'Periode: ${DateFormat('dd MMMM yyyy', 'id_ID').format(startDate!)} - ${DateFormat('dd MMMM yyyy', 'id_ID').format(endDate!)}'
                    : 'Semua Periode',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        // P&L Statement Card
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildPLRow(
                  'Pendapatan',
                  revenue,
                  isHeader: true,
                  tooltip: FinancialTooltips.revenue,
                ),
                const Divider(),
                _buildPLRow(
                  'Harga Pokok Penjualan (HPP)',
                  cogs,
                  tooltip: FinancialTooltips.cogs,
                ),
                _buildPLRow(
                  'LABA KOTOR',
                  revenue - cogs,
                  isSubtotal: true,
                  tooltip: FinancialTooltips.grossProfit,
                ),
                _buildPLRow(
                  'Pengeluaran',
                  expenses,
                  tooltip: FinancialTooltips.expenses,
                ),
                const Divider(height: 2),
                _buildPLRow(
                  'LABA / RUGI BERSIH',
                  profit,
                  isTotal: true,
                  isPositive: profit >= 0,
                  tooltip: FinancialTooltips.netProfit,
                ),
                const SizedBox(height: 16),
                Tooltip(
                  message: FinancialTooltips.profitMargin,
                  waitDuration: FinancialTooltips.waitDuration,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Profit Margin',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${profitMargin.toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: profitMargin >= 0
                                ? Colors.green[700]
                                : Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Revenue Breakdown
        if (revenueByMethod.isNotEmpty) ...[
          Text(
            'Pendapatan per Metode Pembayaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: revenueByMethod.entries.map((entry) {
                final transaction = PosTransaction(
                  id: '',
                  items: [],
                  subtotal: 0,
                  tax: 0,
                  discount: 0,
                  total: 0,
                  paymentMethod: entry.key,
                  transactionDate: DateTime.now(),
                );
                return ListTile(
                  leading: Icon(AppIcons.payment),
                  title: Text(transaction.paymentMethodName),
                  trailing: Text(
                    CurrencyUtils.formatRupiah(entry.value),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],
        // Expenses Breakdown
        if (expensesByCategory.isNotEmpty) ...[
          Text(
            'Pengeluaran per Kategori',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: expensesByCategory.entries.map((entry) {
                final expense = Expense(
                  id: '',
                  description: '',
                  amount: 0,
                  category: entry.key,
                  expenseDate: DateTime.now(),
                  dateCreated: DateTime.now(),
                );
                return ListTile(
                  leading: Icon(AppIcons.money),
                  title: Text(expense.categoryName),
                  trailing: Text(
                    CurrencyUtils.formatRupiah(entry.value),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.red[700],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPLRow(
    String label,
    double amount, {
    bool isHeader = false,
    bool isSubtotal = false,
    bool isTotal = false,
    bool isPositive = true,
    String? tooltip,
  }) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal || isHeader || isSubtotal
                  ? FontWeight.bold
                  : FontWeight.w500,
            ),
          ),
          Text(
            CurrencyUtils.formatRupiah(amount),
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: isTotal
                  ? (isPositive ? Colors.green[700] : Colors.red[700])
                  : Colors.grey[800],
            ),
          ),
        ],
      ),
    );

    if (tooltip == null) return row;
    return Tooltip(
      message: tooltip,
      waitDuration: FinancialTooltips.waitDuration,
      child: row,
    );
  }
}
