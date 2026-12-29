import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../models/expense.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import 'expenses_category_chart.dart';
import 'financial_tooltips.dart';
import 'revenue_payment_chart.dart';
import 'package:intl/intl.dart';
import '../../themes/app_colors.dart';

class PLReportWidget extends StatelessWidget {
  final double revenue;
  final double expenses;

  /// Harga pokok penjualan (HPP) periode ini.
  final double cogs;

  /// Harga pokok limbah (tumpah/kedaluwarsa), terpisah dari HPP.
  final double waste;

  /// Laba bersih (pendapatan - HPP - limbah - pengeluaran).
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
    this.waste = 0,
    required this.profit,
    required this.profitMargin,
    required this.revenueByMethod,
    required this.expensesByCategory,
    this.startDate,
    this.endDate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allPeriods = l10n?.allPeriods ?? 'Semua Periode';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Center(
          child: Column(
            children: [
              Text(
                l10n?.profitLossReportTitle ?? 'LAPORAN LABA RUGI',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                startDate != null && endDate != null
                    ? l10n?.periodLabel(
                            '${DateFormat('dd MMMM yyyy', 'id_ID').format(startDate!)} - ${DateFormat('dd MMMM yyyy', 'id_ID').format(endDate!)}',
                          ) ??
                          'Periode: ${DateFormat('dd MMMM yyyy', 'id_ID').format(startDate!)} - ${DateFormat('dd MMMM yyyy', 'id_ID').format(endDate!)}'
                    : allPeriods,
                style: TextStyle(fontSize: 14, color: context.appColors.muted),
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
                context,
                  l10n?.revenue ?? 'Pendapatan',
                  revenue,
                  isHeader: true,
                  tooltip: FinancialTooltips.revenue(l10n),
                ),
                const Divider(),
                _buildPLRow(
                context,
                  l10n?.cogsFull ?? 'Harga Pokok Penjualan (HPP)',
                  cogs,
                  tooltip: FinancialTooltips.cogs(l10n),
                ),
                if (waste > 0)
                  _buildPLRow(
                context,
                    l10n?.wasteReportTitle ?? 'Limbah',
                    waste,
                  ),
                _buildPLRow(
                context,
                  l10n?.grossProfitUpper ?? 'LABA KOTOR',
                  revenue - cogs - waste,
                  isSubtotal: true,
                  tooltip: FinancialTooltips.grossProfit(l10n),
                ),
                _buildPLRow(
                context,
                  l10n?.expenses ?? 'Pengeluaran',
                  expenses,
                  tooltip: FinancialTooltips.expenses(l10n),
                ),
                const Divider(height: 2),
                _buildPLRow(
                context,
                  l10n?.netProfitUpper ?? 'LABA / RUGI BERSIH',
                  profit,
                  isTotal: true,
                  isPositive: profit >= 0,
                  tooltip: FinancialTooltips.netProfit(l10n),
                ),
                const SizedBox(height: 16),
                Tooltip(
                  message: FinancialTooltips.profitMargin(l10n),
                  waitDuration: FinancialTooltips.waitDuration,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n?.profitMarginLabel ?? 'Profit Margin',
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
                                ? context.appColors.success
                                : context.appColors.danger,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (profitMargin < -100) ...[
                  const SizedBox(height: 10),
                  Container(
                    key: const Key('pl-negative-margin-note'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.appColors.warningSurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: context.appColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n?.negativeMarginNote ??
                                'Biaya lebih besar daripada pendapatan. Margin di bawah -100% berarti total biaya melebihi seluruh penjualan.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: context.appColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Revenue Breakdown
        if (revenueByMethod.isNotEmpty) ...[
          Text(
            l10n?.revenueByPaymentMethod ?? 'Pendapatan per Metode Pembayaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: revenueByMethod.entries.map((entry) {
                return ListTile(
                  leading: Icon(AppIcons.payment),
                  title: Text(paymentMethodLabel(entry.key, l10n)),
                  trailing: Text(
                    CurrencyUtils.formatRupiah(entry.value),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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
            l10n?.expensesByCategory ?? 'Pengeluaran per Kategori',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: expensesByCategory.entries.map((entry) {
                return ListTile(
                  leading: Icon(AppIcons.money),
                  title: Text(expenseCategoryLabel(entry.key, l10n)),
                  trailing: Text(
                    CurrencyUtils.formatRupiah(entry.value),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: context.appColors.danger,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
    BuildContext context,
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
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 18 : 16,
                fontWeight: isTotal || isHeader || isSubtotal
                    ? FontWeight.bold
                    : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyUtils.formatRupiah(amount),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: isTotal
                  ? (isPositive
                        ? context.appColors.success
                        : context.appColors.danger)
                  : context.appColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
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
