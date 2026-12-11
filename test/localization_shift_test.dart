import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/widgets/pos/start_shift_dialog.dart';

void main() {
  testWidgets('start shift dialog follows the English locale', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => StartShiftDialog.show(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Start Shift'), findsWidgets);
    expect(find.text('Opening cash (Rp)'), findsOneWidget);
    expect(find.textContaining('Enter the cash in the drawer'), findsOneWidget);

    await tester.tap(find.byKey(const Key('start-shift-confirm')));
    await tester.pump();

    expect(find.text('Enter opening cash'), findsOneWidget);
  });
}
