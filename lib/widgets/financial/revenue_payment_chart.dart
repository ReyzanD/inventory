import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';

class RevenuePaymentChart extends StatelessWidget {
  final Map<PaymentMethod, double> revenueByMethod;

  const RevenuePaymentChart({
    Key? key,
    required this.revenueByMethod,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (revenueByMethod.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Tidak ada data'),
        ),
      );
    }

    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.grey,
    ];

    int index = 0;
    final sections = revenueByMethod.entries.map((entry) {
      final color = colors[index % colors.length];
      final total = revenueByMethod.values.fold(0.0, (a, b) => a + b);
      final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;
      
      final section = PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
      index++;
      return section;
    }).toList();

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 40,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: revenueByMethod.entries.map((entry) {
              final color = colors[entry.key.index % colors.length];
              final paymentMethodName = _getPaymentMethodName(entry.key);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        paymentMethodName,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(
                      CurrencyUtils.formatRupiah(entry.value),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getPaymentMethodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Tunai';
      case PaymentMethod.card:
        return 'Kartu';
      case PaymentMethod.transfer:
        return 'Transfer';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.other:
        return 'Lain-lain';
    }
  }
}

