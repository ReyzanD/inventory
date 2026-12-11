import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/screens/add_edit_expense_screen.dart';
import 'package:inventory/screens/financial_dashboard_screen.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/utils/currency_utils.dart';
import 'package:inventory/utils/financial_period.dart';
import 'package:inventory/widgets/financial/expenses_category_chart.dart';
import 'package:inventory/widgets/financial/financial_summary_cards.dart';
import 'package:inventory/widgets/financial/revenue_payment_chart.dart';

class _FakeFinancialService implements FinancialService {
  Map<String, dynamic> summary;
  DateTime? lastStart;
  DateTime? lastEnd;
  int calls = 0;
  int soldUnits = 0;

  _FakeFinancialService(this.summary);

  @override
  Future<Map<String, dynamic>> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    calls++;
    lastStart = startDate;
    lastEnd = endDate;
    return summary;
  }

  @override
  Future<int> getSoldUnitCount({DateTime? startDate, DateTime? endDate}) async {
    return soldUnits;
  }

  @override
  Future<double> getTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return summary['revenue'] as double;
  }

  @override
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return summary['expenses'] as double;
  }

  @override
  Future<double> getCostOfGoodsSold({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return (summary['cogs'] as num?)?.toDouble() ?? 0;
  }

  @override
  Future<double> getGrossProfit({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return (summary['grossProfit'] as num?)?.toDouble() ??
        summary['profit'] as double;
  }

  @override
  Future<double> getProfit({DateTime? startDate, DateTime? endDate}) async {
    return summary['profit'] as double;
  }

  @override
  Future<double> getProfitMargin({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return summary['profitMargin'] as double;
  }

  @override
  Future<Map<PaymentMethod, double>> getRevenueByPaymentMethod({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return summary['revenueByPaymentMethod'] as Map<PaymentMethod, double>;
  }

  @override
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return summary['expensesByCategory'] as Map<ExpenseCategory, double>;
  }
}

Map<String, dynamic> _summary({
  Map<ExpenseCategory, double>? expensesByCategory,
}) {
  return {
    'revenue': 12500000.0,
    'expenses': 5000000.0,
    'profit': 7500000.0,
    'profitMargin': 60.0,
    'revenueByPaymentMethod': <PaymentMethod, double>{
      PaymentMethod.cash: 10000000.0,
      PaymentMethod.other: 2500000.0,
    },
    'expensesByCategory':
        expensesByCategory ??
        <ExpenseCategory, double>{
          ExpenseCategory.rent: 3000000.0,
          ExpenseCategory.supplies: 2000000.0,
        },
  };
}

Widget _wrapApp(
  Widget child, {
  ThemeData? theme,
  Size surfaceSize = const Size(1280, 900),
}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? InventoryTheme.theme,
      home: child,
    ),
  );
}

void main() {
  group('financial period ranges', () {
    final now = DateTime(2026, 12, 8, 15, 30);

    test('today covers the current day only', () {
      final range = financialPeriodRange(FinancialPeriod.today, now: now);
      expect(range.start, DateTime(2026, 12, 8));
      expect(range.end, DateTime(2026, 12, 8, 23, 59, 59, 999));
    });

    test('this week runs from Monday through Sunday', () {
      final range = financialPeriodRange(FinancialPeriod.thisWeek, now: now);
      expect(range.start, DateTime(2026, 12, 7));
      expect(range.end, DateTime(2026, 12, 13, 23, 59, 59, 999));
    });

    test('this month covers the full current month', () {
      final range = financialPeriodRange(FinancialPeriod.thisMonth, now: now);
      expect(range.start, DateTime(2026, 12, 1));
      expect(range.end, DateTime(2026, 12, 31, 23, 59, 59, 999));
    });

    test('last month covers the full previous month', () {
      final range = financialPeriodRange(FinancialPeriod.lastMonth, now: now);
      expect(range.start, DateTime(2026, 11, 1));
      expect(range.end, DateTime(2026, 11, 30, 23, 59, 59, 999));
    });

    test('this year covers January through December', () {
      final range = financialPeriodRange(FinancialPeriod.thisYear, now: now);
      expect(range.start, DateTime(2026, 1, 1));
      expect(range.end, DateTime(2026, 12, 31, 23, 59, 59, 999));
    });

    test('all time has no bounds and labels stay in Bahasa Indonesia', () {
      final range = financialPeriodRange(FinancialPeriod.allTime, now: now);
      expect(range.start, isNull);
      expect(range.end, isNull);
      expect(financialPeriodLabel(FinancialPeriod.today), 'Hari Ini');
      expect(financialPeriodLabel(FinancialPeriod.thisWeek), 'Minggu Ini');
      expect(financialPeriodLabel(FinancialPeriod.thisMonth), 'Bulan Ini');
      expect(financialPeriodLabel(FinancialPeriod.lastMonth), 'Bulan Lalu');
      expect(financialPeriodLabel(FinancialPeriod.thisYear), 'Tahun Ini');
      expect(financialPeriodLabel(FinancialPeriod.allTime), 'Semua Waktu');
    });
  });

  testWidgets(
    'five KPI cards share one row on desktop with margin as the 5th',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapApp(
          const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: FinancialSummaryCards(
                revenue: 12500000,
                expenses: 5000000,
                grossProfit: 9000000,
                profit: 7500000,
                profitMargin: 60,
              ),
            ),
          ),
        ),
      );

      final revenue = find.byKey(const Key('financial-kpi-revenue'));
      final expenses = find.byKey(const Key('financial-kpi-expenses'));
      final grossProfit = find.byKey(const Key('financial-kpi-gross-profit'));
      final profit = find.byKey(const Key('financial-kpi-profit'));
      final margin = find.byKey(const Key('financial-kpi-margin'));

      expect(revenue, findsOneWidget);
      expect(expenses, findsOneWidget);
      expect(grossProfit, findsOneWidget);
      expect(profit, findsOneWidget);
      expect(margin, findsOneWidget);

      final revenueRect = tester.getRect(revenue);
      final expensesRect = tester.getRect(expenses);
      final grossProfitRect = tester.getRect(grossProfit);
      final profitRect = tester.getRect(profit);
      final marginRect = tester.getRect(margin);

      expect(revenueRect.top, expensesRect.top);
      expect(revenueRect.top, grossProfitRect.top);
      expect(revenueRect.top, profitRect.top);
      expect(revenueRect.top, marginRect.top);
      expect(revenueRect.right, lessThan(expensesRect.left));
      expect(expensesRect.right, lessThan(grossProfitRect.left));
      expect(grossProfitRect.right, lessThan(profitRect.left));
      expect(profitRect.right, lessThan(marginRect.left));

      expect(find.text('Pendapatan'), findsOneWidget);
      expect(find.text('Pengeluaran'), findsOneWidget);
      expect(find.text('Laba Kotor'), findsOneWidget);
      expect(find.text('Laba Bersih'), findsOneWidget);
      expect(find.text('Margin Laba'), findsOneWidget);
      expect(find.text('60.00%'), findsOneWidget);
      expect(find.text(CurrencyUtils.formatRupiah(12500000)), findsOneWidget);
    },
  );

  testWidgets('KPI grid falls back to two columns on a medium window', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(700, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: FinancialSummaryCards(
              revenue: 12500000,
              expenses: 5000000,
              profit: 7500000,
              profitMargin: 60,
            ),
          ),
        ),
        surfaceSize: const Size(700, 900),
      ),
    );

    final revenueRect = tester.getRect(
      find.byKey(const Key('financial-kpi-revenue')),
    );
    final expensesRect = tester.getRect(
      find.byKey(const Key('financial-kpi-expenses')),
    );
    final profitRect = tester.getRect(
      find.byKey(const Key('financial-kpi-profit')),
    );

    expect(revenueRect.top, expensesRect.top);
    expect(profitRect.top, greaterThan(revenueRect.bottom));
    expect(profitRect.left, revenueRect.left);
  });

  testWidgets('payment legend dots reuse the exact donut section colors', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(
        const Scaffold(
          body: SizedBox(
            width: 760,
            height: 320,
            child: RevenuePaymentChart(
              revenueByMethod: {
                PaymentMethod.cash: 10000000,
                PaymentMethod.other: 2500000,
              },
            ),
          ),
        ),
      ),
    );

    final pieChart = tester.widget<PieChart>(find.byType(PieChart));
    final sectionColors = pieChart.data.sections
        .map((section) => section.color)
        .toSet();

    expect(sectionColors, contains(const Color(0xFF1D8CF8)));
    expect(
      revenuePaymentMethodColor(PaymentMethod.other),
      const Color(0xFF1D8CF8),
    );

    final otherDot = tester.widget<Container>(
      find.byKey(const Key('revenue-legend-dot-other')),
    );
    final otherDecoration = otherDot.decoration! as BoxDecoration;
    expect(otherDecoration.color, const Color(0xFF1D8CF8));

    final cashDot = tester.widget<Container>(
      find.byKey(const Key('revenue-legend-dot-cash')),
    );
    final cashDecoration = cashDot.decoration! as BoxDecoration;
    expect(cashDecoration.color, revenuePaymentMethodColor(PaymentMethod.cash));
  });

  testWidgets('expenses empty state offers a direct add-expense action', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var addTapped = false;

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: SizedBox(
            width: 700,
            height: 300,
            child: ExpensesCategoryChart(
              expensesByCategory: const {},
              onAddExpense: () => addTapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Tidak ada data'), findsOneWidget);
    expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
    expect(
      find.byKey(const Key('financial-expenses-empty-state')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('financial-expenses-empty-action')));
    expect(addTapped, isTrue);
  });

  testWidgets(
    'dashboard header has labelled period/export controls and side-by-side charts',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fake = _FakeFinancialService(_summary());

      await tester.pumpWidget(
        _wrapApp(FinancialDashboardScreen(financialService: fake)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Periode: Hari Ini'), findsOneWidget);
      expect(find.text('Ekspor Laporan'), findsOneWidget);

      final today = DateTime.now();
      expect(fake.lastStart, DateTime(today.year, today.month, today.day));
      expect(
        fake.lastEnd,
        DateTime(today.year, today.month, today.day, 23, 59, 59, 999),
      );

      final revenueChart = find.byKey(
        const Key('financial-revenue-chart-card'),
      );
      final expensesChart = find.byKey(
        const Key('financial-expenses-chart-card'),
      );
      expect(revenueChart, findsOneWidget);
      expect(expensesChart, findsOneWidget);

      final revenueRect = tester.getRect(revenueChart);
      final expensesRect = tester.getRect(expensesChart);
      expect(revenueRect.top, expensesRect.top);
      expect(revenueRect.right, lessThan(expensesRect.left));

      for (final key in const [
        'financial-kpi-revenue',
        'financial-kpi-expenses',
        'financial-kpi-profit',
        'financial-kpi-margin',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget);
      }
      expect(find.text('60.00%'), findsOneWidget);

      await tester.tap(find.byKey(const Key('financial-period-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bulan Lalu'));
      await tester.pumpAndSettle();

      expect(find.text('Periode: Bulan Lalu'), findsOneWidget);
      final now = DateTime.now();
      expect(fake.lastStart, DateTime(now.year, now.month - 1, 1));
      expect(fake.lastEnd, DateTime(now.year, now.month, 0, 23, 59, 59, 999));

      await tester.tap(find.byKey(const Key('financial-period-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Minggu Ini'));
      await tester.pumpAndSettle();

      expect(find.text('Periode: Minggu Ini'), findsOneWidget);
      final monday = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      expect(fake.lastStart, monday);
      expect(
        fake.lastEnd,
        DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59, 999),
      );
    },
  );

  testWidgets('opening from the target chip applies the target period range', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final fake = _FakeFinancialService(_summary());
    final start = DateTime(2026, 12, 7);
    final end = DateTime(2026, 12, 13, 23, 59, 59, 999);

    await tester.pumpWidget(
      _wrapApp(
        FinancialDashboardScreen(
          financialService: fake,
          initialStart: start,
          initialEnd: end,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fake.lastStart, start);
    expect(fake.lastEnd, end);
    expect(find.text('Periode: Rentang Tanggal'), findsOneWidget);
  });

  testWidgets('dashboard routes the empty-state action to add expense', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final fake = _FakeFinancialService(_summary(expensesByCategory: const {}));

    await tester.pumpWidget(
      _wrapApp(FinancialDashboardScreen(financialService: fake)),
    );
    await tester.pumpAndSettle();

    final action = find.byKey(const Key('financial-expenses-empty-action'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();

    expect(find.byType(AddEditExpenseScreen), findsOneWidget);
  });
}
