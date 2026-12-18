import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';
import 'package:intl/intl.dart';
import '../../themes/app_colors.dart';

class CashFlowReportWidget extends StatelessWidget {
  final double revenue;
  final double expenses;
  final double operatingCashFlow;
  final double investingCashFlow;
  final double financingCashFlow;
  final double netCashFlow;
  final DateTime? startDate;
  final DateTime? endDate;

  const CashFlowReportWidget({
    super.key,
    required this.revenue,
    required this.expenses,
    required this.operatingCashFlow,
    required this.investingCashFlow,
    required this.financingCashFlow,
    required this.netCashFlow,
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
                l10n?.cashFlowReportTitle ?? 'LAPORAN ARUS KAS',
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
        // Cash Flow Statement Card
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildCashFlowSection(
                  context,
                  l10n?.cashFlowOperating ?? 'Arus Kas dari Operasi',
                  [
                    _CashFlowItem(l10n?.revenue ?? 'Pendapatan', revenue),
                    _CashFlowItem(
                      l10n?.totalExpenses ?? 'Pengeluaran Operasional',
                      -expenses,
                    ),
                  ],
                  operatingCashFlow,
                ),
                const SizedBox(height: 24),
                _buildCashFlowSection(
                  context,
                  l10n?.cashFlowInvesting ?? 'Arus Kas dari Investasi',
                  [],
                  investingCashFlow,
                ),
                const SizedBox(height: 24),
                _buildCashFlowSection(
                  context,
                  l10n?.cashFlowFinancing ?? 'Arus Kas dari Pendanaan',
                  [],
                  financingCashFlow,
                ),
                const Divider(height: 32),
                _buildCashFlowRow(
                  context,
                  l10n?.cashFlowChange ?? 'Kenaikan / Penurunan Kas Bersih',
                  netCashFlow,
                  isTotal: true,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashFlowSection(
    BuildContext context,
    String title,
    List<_CashFlowItem> items,
    double total,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (items.isNotEmpty)
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.label, style: TextStyle(fontSize: 14)),
                  Text(
                    CurrencyUtils.formatRupiah(item.amount),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        const Divider(),
        _buildCashFlowRow(context, 'Total $title', total),
      ],
    );
  }

  Widget _buildCashFlowRow(
    BuildContext context,
    String label,
    double amount, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
          ),
        ),
        Text(
          CurrencyUtils.formatRupiah(amount),
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal
                ? (amount >= 0
                      ? context.appColors.success
                      : context.appColors.danger)
                : context.appColors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _CashFlowItem {
  final String label;
  final double amount;

  _CashFlowItem(this.label, this.amount);
}
