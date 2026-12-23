import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/inventory_transaction.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/stock_opname_screen.dart';
import 'package:inventory/services/cache_service.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/services/local_database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  final beans = InventoryItem(
    id: 'beans',
    name: 'Biji Kopi',
    description: '',
    quantity: 3,
    unit: 'kg',
    costPerUnit: 120000,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
  );
  final cups = InventoryItem(
    id: 'cups',
    name: 'Cup Plastik',
    description: '',
    quantity: 10,
    unit: 'pcs',
    costPerUnit: 1000,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Kemasan',
  );
  final sugar = InventoryItem(
    id: 'sugar',
    name: 'Gula',
    description: '',
    quantity: 5,
    unit: 'kg',
    costPerUnit: 15000,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
  );
  final milk = InventoryItem(
    id: 'milk',
    name: 'Susu',
    description: '',
    quantity: 4,
    unit: 'liter',
    costPerUnit: 20000,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
  );

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    // The provider caches the inventory list between tests; start clean so
    // each test sees the quantities seeded below.
    CacheService().clearAll();
    dir = await Directory.systemTemp.createTemp('boninv_stock_opname');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
    await database.insertInventoryItem(beans);
    await database.insertInventoryItem(cups);
    await database.insertInventoryItem(sugar);
    await database.insertInventoryItem(milk);
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpUntil(
    WidgetTester tester,
    Future<bool> Function() condition,
  ) async {
    for (var attempt = 0; attempt < 400; attempt++) {
      if (await condition()) return;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    fail('Kondisi tidak tercapai dalam batas waktu');
  }

  Future<void> pumpAsync(WidgetTester tester, {int rounds = 10}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  testWidgets('stock opname menyesuaikan hanya bahan yang diisi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final provider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => provider.init());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StockOpnameScreen(),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Biji Kopi').evaluate().isNotEmpty,
    );

    // Stok fisik Biji Kopi 3 kg → 2,5 kg, Cup 10 → 12 pcs, Susu 4 → 0.
    // Gula sengaja dibiarkan kosong: tidak ikut dihitung.
    await tester.enterText(
      find.byKey(const Key('stock-opname-count-beans')),
      '2,5',
    );
    await tester.enterText(
      find.byKey(const Key('stock-opname-count-cups')),
      '12',
    );
    await tester.enterText(
      find.byKey(const Key('stock-opname-count-milk')),
      '0',
    );
    await tester.enterText(
      find.byKey(const Key('stock-opname-note')),
      'Hitung akhir bulan',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('stock-opname-save-button')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Simpan Stock Opname?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stock-opname-confirm-save')));
    await pumpUntil(
      tester,
      () async => provider.getInventoryItemById('beans')?.quantity == 2.5,
    );

    final storedBeans = await tester.runAsync(
      () => database.getInventoryItemById('beans'),
    );
    final storedCups = await tester.runAsync(
      () => database.getInventoryItemById('cups'),
    );
    final storedSugar = await tester.runAsync(
      () => database.getInventoryItemById('sugar'),
    );
    final storedMilk = await tester.runAsync(
      () => database.getInventoryItemById('milk'),
    );
    expect(storedBeans!.quantity, closeTo(2.5, 0.000001));
    expect(storedCups!.quantity, closeTo(12, 0.000001));
    expect(storedSugar!.quantity, closeTo(5, 0.000001));
    expect(storedMilk!.quantity, closeTo(0, 0.000001));

    final logs = await tester.runAsync(() async {
      final service = await database.transactionService;
      return service.getTransactionsByItemId('beans');
    });
    final adjustment = logs!.firstWhere(
      (entry) => entry.reason?.startsWith('Stock opname') ?? false,
    );
    expect(adjustment.type, TransactionType.deduction);
    expect(adjustment.quantity, closeTo(0.5, 0.000001));
    expect(adjustment.unit, 'kg');
    expect(adjustment.reason, 'Stock opname: Hitung akhir bulan');

    final cupLogs = await tester.runAsync(() async {
      final service = await database.transactionService;
      return service.getTransactionsByItemId('cups');
    });
    final cupAdjustment = cupLogs!.firstWhere(
      (entry) => entry.reason?.startsWith('Stock opname') ?? false,
    );
    expect(cupAdjustment.type, TransactionType.addition);
    expect(cupAdjustment.quantity, closeTo(2, 0.000001));
    expect(cupAdjustment.unit, 'pcs');

    final milkLogs = await tester.runAsync(() async {
      final service = await database.transactionService;
      return service.getTransactionsByItemId('milk');
    });
    final milkAdjustment = milkLogs!.firstWhere(
      (entry) => entry.reason?.startsWith('Stock opname') ?? false,
    );
    expect(milkAdjustment.type, TransactionType.deduction);
    expect(milkAdjustment.quantity, closeTo(4, 0.000001));
    expect(milkAdjustment.unit, 'liter');

    final sugarLogs = await tester.runAsync(() async {
      final service = await database.transactionService;
      return service.getTransactionsByItemId('sugar');
    });
    expect(sugarLogs, isEmpty);

    await pumpAsync(tester, rounds: 20);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
    provider.dispose();
  });

  testWidgets('stock opname follows the English locale', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final provider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => provider.init());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StockOpnameScreen(),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Biji Kopi').evaluate().isNotEmpty,
    );

    expect(
      find.text(
        'Count physical stock and adjust the difference against system stock.',
      ),
      findsOneWidget,
    );
    expect(find.text('Search ingredients'), findsOneWidget);
    expect(find.text('Physical stock'), findsWidgets);
    expect(find.text('System stock'), findsWidgets);
    expect(find.text('0 / 4 ingredients'), findsOneWidget);
    expect(find.text('Not counted'), findsNWidgets(4));

    // Save starts disabled with a count indicator.
    expect(find.text('Save (0)'), findsOneWidget);
    final saveButton = tester.widget<FilledButton>(
      find.byKey(const Key('stock-opname-save-button')),
    );
    expect(saveButton.onPressed, isNull);

    // Units are consistent: kg, pcs, and liter shown as L.
    expect(find.text('3 kg', findRichText: true), findsOneWidget);
    expect(find.text('10 pcs', findRichText: true), findsOneWidget);
    expect(find.text('4 L', findRichText: true), findsOneWidget);

    // "Match" fills physical stock with system stock and updates the row.
    await tester.tap(find.byKey(const Key('stock-opname-match-beans')));
    await tester.pump();
    final beansField = tester.widget<TextField>(
      find.byKey(const Key('stock-opname-count-beans')),
    );
    expect(beansField.controller!.text, '3');
    expect(find.text('Matches'), findsOneWidget);
    expect(find.text('0 kg'), findsOneWidget);
    expect(find.text('Save (1)'), findsOneWidget);
    expect(find.text('1 / 4 ingredients'), findsOneWidget);

    await pumpAsync(tester, rounds: 20);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
    provider.dispose();
  });

  testWidgets('stock opname rows stack and stay readable on a narrow window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(620, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final provider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => provider.init());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StockOpnameScreen(),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Biji Kopi').evaluate().isNotEmpty,
    );

    // Stacked layout: no overflow, row labels visible, save still gated.
    expect(tester.takeException(), isNull);
    expect(find.text('Simpan (0)'), findsOneWidget);
    expect(find.text('Stok sistem'), findsNWidgets(4));
    expect(find.byKey(const Key('stock-opname-match-beans')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('stock-opname-count-beans')),
      '2',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('−1 kg'), findsOneWidget);
    expect(find.text('Simpan (1)'), findsOneWidget);

    await pumpAsync(tester, rounds: 20);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
    provider.dispose();
  });
}
