import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/widgets/financial/financial_summary_cards.dart';
import 'package:inventory/widgets/financial/pl_report_widget.dart';

const _grossProfitTooltip =
    'Pendapatan − HPP. Untung dari penjualan sebelum biaya operasional.';
const _revenueTooltip =
    'Total penjualan periode ini, belum dikurangi HPP dan biaya operasional.';
const _netProfitTooltip =
    'Laba kotor − pengeluaran. Untung akhir setelah semua biaya.';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('id'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  Future<void> hover(WidgetTester tester, Finder finder) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();
    await gesture.moveTo(tester.getCenter(finder));
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('kartu KPI keuangan menampilkan tooltip saat hover', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const FinancialSummaryCards(
          revenue: 200000,
          expenses: 50000,
          grossProfit: 178400,
          profit: 128400,
          profitMargin: 64.2,
        ),
      ),
    );

    await hover(tester, find.byKey(const Key('financial-kpi-gross-profit')));
    expect(find.text(_grossProfitTooltip), findsOneWidget);
  });

  testWidgets('kartu pendapatan dan laba bersih punya tooltip', (tester) async {
    await tester.pumpWidget(
      wrap(
        const FinancialSummaryCards(
          revenue: 200000,
          expenses: 50000,
          grossProfit: 178400,
          profit: 128400,
          profitMargin: 64.2,
        ),
      ),
    );

    expect(find.byTooltip(_revenueTooltip), findsOneWidget);
    expect(find.byTooltip(_netProfitTooltip), findsOneWidget);
  });

  testWidgets('baris laporan laba rugi menampilkan tooltip saat hover', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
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

    await hover(tester, find.text('LABA KOTOR'));
    expect(find.text(_grossProfitTooltip), findsOneWidget);
  });
}
