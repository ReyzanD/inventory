import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/screens/add_edit_expense_screen.dart';
import 'package:inventory/services/local_database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_expense_edit');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpUntil(
    WidgetTester tester,
    Future<bool> Function() condition,
  ) async {
    for (var attempt = 0; attempt < 200; attempt++) {
      if (await condition()) return;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    fail('Kondisi tidak tercapai dalam batas waktu');
  }

  testWidgets('edit pengeluaran mempertahankan kaitan supplier dan kas', (
    tester,
  ) async {
    final original = Expense(
      id: 'expense-1',
      description: 'Beli gas',
      amount: 15000,
      category: ExpenseCategory.supplies,
      expenseDate: DateTime(2026, 2, 1),
      notes: 'catatan lama',
      dateCreated: DateTime(2026, 2, 1, 9),
      inventoryItemId: 'item-1',
      supplierId: 'supplier-1',
      paidFromDrawer: true,
    );
    await tester.runAsync(() async {
      final service = await database.expenseService;
      await service.insertExpense(original);
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddEditExpenseScreen(expense: original),
                  ),
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah'),
      '2.500',
    );
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));

    await pumpUntil(
      tester,
      () async => find.text('Buka').evaluate().isNotEmpty,
    );

    final stored = await tester.runAsync(() async {
      final service = await database.expenseService;
      final expenses = await service.getAllExpenses();
      return expenses.single;
    });

    expect(stored!.amount, 2500);
    expect(stored.paidFromDrawer, isTrue);
    expect(stored.supplierId, 'supplier-1');
    expect(stored.inventoryItemId, 'item-1');
  });
}
