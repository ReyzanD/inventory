import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/expense.dart';
import 'chart_legend.dart';
import 'financial_chart_empty_state.dart';

Color expenseCategoryColor(ExpenseCategory category) {
  return switch (category) {
    ExpenseCategory.rent => const Color(0xFF2563EB),
    ExpenseCategory.utilities => const Color(0xFFF59E0B),
    ExpenseCategory.salary => const Color(0xFF10B981),
    ExpenseCategory.supplies => const Color(0xFF8B5CF6),
    ExpenseCategory.marketing => const Color(0xFFEC4899),
    ExpenseCategory.maintenance => const Color(0xFF64748B),
    ExpenseCategory.transportation => const Color(0xFF06B6D4),
    ExpenseCategory.other => const Color(0xFFEF4444),
  };
}

String expenseCategoryLabel(
  ExpenseCategory category, [
  AppLocalizations? l10n,
]) {
  return switch (category) {
    ExpenseCategory.rent => l10n?.expenseCategoryRent ?? 'Sewa',
    ExpenseCategory.utilities => l10n?.expenseCategoryUtilities ?? 'Utilitas',
    ExpenseCategory.salary => l10n?.expenseCategorySalary ?? 'Gaji',
    ExpenseCategory.supplies => l10n?.expenseCategorySupplies ?? 'Perlengkapan',
    ExpenseCategory.marketing =>
      l10n?.expenseCategoryMarketing ?? 'Pemasaran',
    ExpenseCategory.maintenance =>
      l10n?.expenseCategoryMaintenance ?? 'Pemeliharaan',
    ExpenseCategory.transportation =>
      l10n?.expenseCategoryTransportation ?? 'Transportasi',
    ExpenseCategory.other => l10n?.expenseCategoryOther ?? 'Lain-lain',
  };
}

class ExpensesCategoryChart extends StatelessWidget {
  final Map<ExpenseCategory, double> expensesByCategory;
  final VoidCallback? onAddExpense;

  const ExpensesCategoryChart({
    super.key,
    required this.expensesByCategory,
    this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (expensesByCategory.isEmpty) {
      return FinancialChartEmptyState(
        key: const Key('financial-expenses-empty-state'),
        icon: Icons.receipt_long_outlined,
        title: l10n?.noFinancialData ?? 'Tidak ada data',
        message: l10n?.noExpensesInPeriod ?? 'Belum ada pengeluaran pada periode ini.',
        actionLabel: l10n?.recordExpenseAction ?? '+ Catat Pengeluaran',
        actionKey: const Key('financial-expenses-empty-action'),
        onAction: onAddExpense,
      );
    }

    final total = expensesByCategory.values.fold<double>(0, (a, b) => a + b);
    final entries = expensesByCategory.entries.toList(growable: false);

    final sections = entries
        .map((entry) {
          final color = expenseCategoryColor(entry.key);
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
            label: expenseCategoryLabel(entry.key, l10n),
            value: entry.value,
            color: expenseCategoryColor(entry.key),
            dotKey: Key('expense-legend-dot-${entry.key.name}'),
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
