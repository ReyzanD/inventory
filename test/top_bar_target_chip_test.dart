import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/profit_target_service.dart';
import 'package:inventory/utils/profit_target.dart';
import 'package:inventory/widgets/shell/app_top_bar.dart';

Widget _wrap(ProfitTargetProgress? progress, {VoidCallback? onTargetTap}) =>
    MaterialApp(
      home: Scaffold(
        body: AppTopBar(
          onSearch: () {},
          onNotifications: () {},
          storeName: 'Kopi Senja',
          roleLabel: 'Pemilik',
          isCashier: false,
          targetProgress: progress,
          onTargetTap: onTargetTap,
        ),
      ),
    );

void main() {
  testWidgets('shows the target percentage when a target is set', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetProgress(
          target: 1000000,
          period: ProfitTargetPeriod.monthly,
          profit: 620000,
          soldUnits: 10,
        ),
      ),
    );

    expect(find.byKey(const Key('top-bar-target-chip')), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);
  });

  testWidgets('hides the chip when no target is configured', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetProgress(
          target: 0,
          period: ProfitTargetPeriod.monthly,
          profit: 0,
          soldUnits: 0,
        ),
      ),
    );

    expect(find.byKey(const Key('top-bar-target-chip')), findsNothing);
  });

  testWidgets('hides the chip while progress is still unread', (tester) async {
    await tester.pumpWidget(_wrap(null));

    expect(find.byKey(const Key('top-bar-target-chip')), findsNothing);
  });

  testWidgets('tapping the chip opens the financial dashboard', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _wrap(
        const ProfitTargetProgress(
          target: 1000000,
          period: ProfitTargetPeriod.monthly,
          profit: 250000,
          soldUnits: 5,
        ),
        onTargetTap: () => taps++,
      ),
    );

    await tester.tap(find.byKey(const Key('top-bar-target-chip')));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('caps the chip at 100% once the target is passed', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const ProfitTargetProgress(
          target: 500000,
          period: ProfitTargetPeriod.weekly,
          profit: 900000,
          soldUnits: 12,
        ),
      ),
    );

    expect(find.text('100%'), findsOneWidget);
  });
}
