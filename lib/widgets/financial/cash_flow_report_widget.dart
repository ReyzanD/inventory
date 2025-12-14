import 'package:flutter/material.dart';
import '../../utils/currency_utils.dart';
import 'package:intl/intl.dart';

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
    Key? key,
    required this.revenue,
    required this.expenses,
    required this.operatingCashFlow,
    required this.investingCashFlow,
    required this.financingCashFlow,
    required this.netCashFlow,
    this.startDate,
    this.endDate,
  }) : super(key: key);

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
                'LAPORAN ARUS KAS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                startDate != null && endDate != null
                    ? 'Periode: ${DateFormat('dd MMMM yyyy', 'id_ID').format(startDate!)} - ${DateFormat('dd MMMM yyyy', 'id_ID').format(endDate!)}'
                    : 'Semua Periode',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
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
                  'Arus Kas dari Operasi',
                  [
                    _CashFlowItem('Pendapatan', revenue),
                    _CashFlowItem('Pengeluaran Operasional', -expenses),
                  ],
                  operatingCashFlow,
                ),
                const SizedBox(height: 24),
                _buildCashFlowSection(
                  'Arus Kas dari Investasi',
                  [],
                  investingCashFlow,
                ),
                const SizedBox(height: 24),
                _buildCashFlowSection(
                  'Arus Kas dari Pendanaan',
                  [],
                  financingCashFlow,
                ),
                const Divider(height: 32),
                _buildCashFlowRow(
                  'Kenaikan / Penurunan Kas Bersih',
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
    String title,
    List<_CashFlowItem> items,
    double total,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (items.isNotEmpty)
          ...items.map((item) => Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      CurrencyUtils.formatRupiah(item.amount),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )),
        const Divider(),
        _buildCashFlowRow('Total $title', total),
      ],
    );
  }

  Widget _buildCashFlowRow(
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
                ? (amount >= 0 ? Colors.green[700] : Colors.red[700])
                : Colors.grey[800],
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

