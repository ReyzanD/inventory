import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/expense.dart';
import '../../utils/currency_utils.dart';

class ExpensesCategoryChart extends StatelessWidget {
  final Map<ExpenseCategory, double> expensesByCategory;

  const ExpensesCategoryChart({
    Key? key,
    required this.expensesByCategory,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (expensesByCategory.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Tidak ada data'),
        ),
      );
    }

    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.pink,
      Colors.brown,
      Colors.teal,
      Colors.grey,
    ];

    final sections = expensesByCategory.entries.map((entry) {
      final color = colors[entry.key.index % colors.length];
      final total = expensesByCategory.values.fold(0.0, (a, b) => a + b);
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
            children: expensesByCategory.entries.map((entry) {
              final color = colors[entry.key.index % colors.length];
              final categoryName = _getExpenseCategoryName(entry.key);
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
                        categoryName,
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

  String _getExpenseCategoryName(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.rent:
        return 'Sewa';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.salary:
        return 'Gaji';
      case ExpenseCategory.supplies:
        return 'Supplies';
      case ExpenseCategory.marketing:
        return 'Marketing';
      case ExpenseCategory.maintenance:
        return 'Maintenance';
      case ExpenseCategory.transportation:
        return 'Transportasi';
      case ExpenseCategory.other:
        return 'Lain-lain';
    }
  }
}

