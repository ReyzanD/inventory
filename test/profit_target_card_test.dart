import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/widgets/financial/profit_target_card.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

void main() {
  testWidgets('estimates how many units still need to sell', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetCard(
          target: 10000000,
          achieved: 4000000,
          soldUnits: 80,
          periodLabel: 'Januari 2026',
        ),
      ),
    );

    // Sisa laba 6.000.000 dibagi rata-rata laba 50.000/unit = 120 unit.
    expect(find.textContaining('120 unit lagi'), findsOneWidget);
    expect(find.textContaining('Rp 50.000'), findsOneWidget);
    expect(find.byKey(const Key('profit-target-percent')), findsOneWidget);
  });

  testWidgets('celebrates a reached target instead of counting units', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetCard(
          target: 1000000,
          achieved: 1500000,
          soldUnits: 30,
          periodLabel: 'Januari 2026',
        ),
      ),
    );

    expect(find.textContaining('Target tercapai'), findsOneWidget);
    expect(find.byKey(const Key('profit-target-units')), findsNothing);
  });

  testWidgets('shows a hint when no target is configured', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetCard(
          target: 0,
          achieved: 0,
          periodLabel: 'Januari 2026',
        ),
      ),
    );

    expect(find.textContaining('Belum ada target'), findsOneWidget);
    expect(find.byKey(const Key('profit-target-progress')), findsNothing);
  });

  testWidgets('omits the unit estimate without sales this month', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetCard(
          target: 5000000,
          achieved: 0,
          periodLabel: 'Januari 2026',
        ),
      ),
    );

    expect(find.textContaining('Kurang'), findsOneWidget);
    expect(find.byKey(const Key('profit-target-units')), findsNothing);
  });
}
