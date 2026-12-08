import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/pos_transaction.dart';
import 'chart_legend.dart';
import 'financial_chart_empty_state.dart';

/// Exact color for the "Lain-lain" payment bucket. The legend dot and the donut
/// section both read this map, so they can never drift apart.
const Color kOtherPaymentMethodColor = Color(0xFF1D8CF8);

Color revenuePaymentMethodColor(PaymentMethod method) {
  return switch (method) {
    PaymentMethod.cash => const Color(0xFF10B981),
    PaymentMethod.card => const Color(0xFF8B5CF6),
    PaymentMethod.transfer => const Color(0xFFF59E0B),
    PaymentMethod.eWallet => const Color(0xFFEC4899),
    PaymentMethod.other => kOtherPaymentMethodColor,
  };
}

String paymentMethodLabel(PaymentMethod method) {
  return switch (method) {
    PaymentMethod.cash => 'Tunai',
    PaymentMethod.card => 'Kartu',
    PaymentMethod.transfer => 'Transfer',
    PaymentMethod.eWallet => 'E-Wallet',
    PaymentMethod.other => 'Lain-lain',
  };
}

class RevenuePaymentChart extends StatelessWidget {
  final Map<PaymentMethod, double> revenueByMethod;

  const RevenuePaymentChart({super.key, required this.revenueByMethod});

  @override
  Widget build(BuildContext context) {
    if (revenueByMethod.isEmpty) {
      return const FinancialChartEmptyState(
        key: Key('financial-revenue-empty-state'),
        icon: Icons.donut_large_outlined,
        title: 'Tidak ada data',
        message: 'Belum ada pendapatan pada periode ini.',
      );
    }

    final total = revenueByMethod.values.fold<double>(0, (a, b) => a + b);
    final entries = revenueByMethod.entries.toList(growable: false);

    final sections = entries
        .map((entry) {
          final color = revenuePaymentMethodColor(entry.key);
          final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;
          return PieChartSectionData(
            value: entry.value,
            title: '${percentage.toStringAsFixed(1)}%',
            color: color,
            radius: 58,
            titleStyle: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: _labelColor(color),
            ),
          );
        })
        .toList(growable: false);

    final legend = ChartLegend(
      entries: [
        for (final entry in entries)
          ChartLegendEntry(
            label: paymentMethodLabel(entry.key),
            value: entry.value,
            color: revenuePaymentMethodColor(entry.key),
            dotKey: Key('revenue-legend-dot-${entry.key.name}'),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final pie = PieChart(
          PieChartData(
            sections: sections,
            sectionsSpace: 2,
            centerSpaceRadius: 44,
            startDegreeOffset: -90,
            borderData: FlBorderData(show: false),
          ),
        );

        if (constraints.maxWidth < 460) {
          return Column(
            children: [
              Expanded(flex: 3, child: pie),
              const SizedBox(height: 10),
              Flexible(flex: 2, child: SingleChildScrollView(child: legend)),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: pie),
            const SizedBox(width: 20),
            Expanded(flex: 2, child: SingleChildScrollView(child: legend)),
          ],
        );
      },
    );
  }

  static Color _labelColor(Color background) {
    return background.computeLuminance() > 0.45 ? Colors.black87 : Colors.white;
  }
}
