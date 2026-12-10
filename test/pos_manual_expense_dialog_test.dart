import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/widgets/pos/manual_expense_dialog.dart';

void main() {
  Future<ManualExpenseInput?> openAndSubmit(
    WidgetTester tester, {
    required Future<void> Function() fill,
  }) async {
    ManualExpenseInput? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await ManualExpenseDialog.show(context);
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await fill();
    await tester.tap(find.byKey(const Key('manual-expense-submit')));
    await tester.pumpAndSettle();

    return result;
  }

  testWidgets('mengembalikan keterangan, nominal, dan kategori bawaan', (
    tester,
  ) async {
    final result = await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-expense-description-field')),
          'Beli es batu',
        );
        await tester.enterText(
          find.byKey(const Key('manual-expense-amount-field')),
          '15000',
        );
        await tester.pump();
      },
    );

    expect(result, isNotNull);
    expect(result!.description, 'Beli es batu');
    expect(result.amount, 15000);
    expect(result.category, ExpenseCategory.supplies);
  });

  testWidgets('kategori bisa diganti ke Lain-lain', (tester) async {
    final result = await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-expense-description-field')),
          'Beli plastik',
        );
        await tester.enterText(
          find.byKey(const Key('manual-expense-amount-field')),
          '8000',
        );

        await tester.tap(find.byKey(const Key('manual-expense-category-field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lain-lain').last);
        await tester.pumpAndSettle();
      },
    );

    expect(result, isNotNull);
    expect(result!.category, ExpenseCategory.other);
  });

  testWidgets('menolak keterangan kosong dan nominal nol', (tester) async {
    final result = await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-expense-amount-field')),
          '0',
        );
        await tester.pump();
      },
    );

    expect(result, isNull);
    expect(find.text('Keterangan wajib diisi'), findsOneWidget);
    expect(find.text('Nominal harus lebih dari 0'), findsOneWidget);
  });
}
