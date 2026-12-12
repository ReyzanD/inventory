import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/widgets/financial/financial_summary_cards.dart';
import 'package:inventory/widgets/financial/pl_report_widget.dart';
import 'package:inventory/widgets/financial/profit_target_card.dart';
import 'package:inventory/widgets/financial/report_type_selector.dart';

Widget _wrapEnglish(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('KPI cards use English labels and tooltips', (tester) async {
    await tester.pumpWidget(
      _wrapEnglish(
        const FinancialSummaryCards(
          revenue: 200000,
          cogs: 21600,
          expenses: 50000,
          grossProfit: 178400,
          profit: 128400,
          profitMargin: 64.2,
        ),
      ),
    );

    expect(find.text('Revenue'), findsOneWidget);
    expect(find.text('Gross Profit'), findsOneWidget);
    expect(find.text('Net Profit'), findsOneWidget);
    expect(find.text('Profit Margin'), findsOneWidget);
    expect(find.text('Revenue − COGS'), findsOneWidget);
    expect(
      find.byTooltip(
        'Revenue − COGS. Profit from sales before operating costs.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('profit and loss report is translated', (tester) async {
    await tester.pumpWidget(
      _wrapEnglish(
        const PLReportWidget(
          revenue: 200000,
          expenses: 50000,
          cogs: 21600,
          profit: 128400,
          profitMargin: 64.2,
          revenueByMethod: {},
          expensesByCategory: {},
        ),
      ),
    );

    expect(find.text('PROFIT & LOSS REPORT'), findsOneWidget);
    expect(find.text('GROSS PROFIT'), findsOneWidget);
    expect(find.text('NET PROFIT / LOSS'), findsOneWidget);
    expect(find.text('All Periods'), findsOneWidget);
  });

  testWidgets('report selector and profit target follow English locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapEnglish(
        Column(
          children: [
            ReportTypeSelector(
              selectedReport: 'pl',
              onReportTypeChanged: (_) {},
            ),
            const ProfitTargetCard(
              target: 0,
              achieved: 0,
              periodLabel: 'This Month',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Profit & Loss'), findsOneWidget);
    expect(find.text('Cash Flow'), findsOneWidget);
    expect(find.text('Profit Target'), findsOneWidget);
    expect(find.text('No profit target yet.'), findsOneWidget);
  });
}
