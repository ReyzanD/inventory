import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/barcode_scanner_screen.dart';
import 'package:inventory/screens/cashier_stock_screen.dart';
import 'package:inventory/screens/cashier_transactions_import_screen.dart';
import 'package:inventory/screens/expense_management_screen.dart';
import 'package:inventory/screens/financial_reports_screen.dart';
import 'package:inventory/screens/inventory_cost_tracking_screen.dart';
import 'package:inventory/screens/pos_transaction_import_preview_screen.dart';
import 'package:inventory/screens/pos_transaction_list_screen.dart';
import 'package:inventory/screens/restock_suggestions_screen.dart';
import 'package:inventory/screens/shift_history_screen.dart';
import 'package:inventory/screens/supplier_screen.dart';
import 'package:inventory/services/cache_service.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/themes/app_theme.dart';

/// Smoke test for screens that did not have widget coverage yet. Each test
/// pumps the real screen against a temporary database and checks that it
/// loads its data and shows the expected localized text.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  final milk = InventoryItem(
    id: 'milk',
    name: 'Susu Segar',
    description: 'Susu untuk kopi',
    quantity: 3,
    unit: 'L',
    costPerUnit: 18000,
    sellingPricePerUnit: 20000,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
    lowStockThreshold: 5,
  );

  final supplier = Supplier(
    id: 'sup-1',
    name: 'CV Sumber Susu',
    contactName: 'Pak Andi',
    email: 'andi@sumbersusu.co.id',
    phone: '08123456789',
    address: 'Jl. Pasar Baru 12',
    city: 'Bandung',
    country: 'Indonesia',
    taxId: '',
  );

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    CacheService().clearAll();
    dir = await Directory.systemTemp.createTemp('boninv_screens_smoke');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  void setDesktopSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget wrap(Widget child, {InventoryProvider? provider}) {
    final app = MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: InventoryTheme.theme,
      home: child,
    );
    if (provider == null) return app;
    return ChangeNotifierProvider<InventoryProvider>.value(
      value: provider,
      child: app,
    );
  }

  Future<void> pumpAsync(WidgetTester tester, {int rounds = 25}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  Future<void> pumpUntil(
    WidgetTester tester,
    bool Function() condition, {
    int attempts = 200,
  }) async {
    for (var i = 0; i < attempts; i++) {
      if (condition()) return;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    fail('Widget yang ditunggu tidak muncul');
  }

  testWidgets('barcode scanner shows manual entry on desktop', (tester) async {
    setDesktopSize(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await tester.pumpWidget(wrap(const BarcodeScannerScreen()));
      await tester.pump();

      expect(find.text('Scan Barcode'), findsOneWidget);
      expect(find.text('Masukkan Barcode Manual'), findsOneWidget);
      expect(
        find.text('Catatan: pemindai kamera tidak didukung di platform ini'),
        findsOneWidget,
      );

      await tester.tap(find.text('Proses Barcode'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Masukkan barcode terlebih dahulu'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('cashier stock lists items and filters the search', (
    tester,
  ) async {
    setDesktopSize(tester);
    await tester.runAsync(() async {
      await database.insertInventoryItem(milk);
    });
    final provider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => provider.init());

    await tester.pumpWidget(
      wrap(const CashierStockScreen(), provider: provider),
    );
    await pumpUntil(
      tester,
      () => find.text('Susu Segar').evaluate().isNotEmpty,
    );

    expect(find.text('Stok Tersisa'), findsOneWidget);
    expect(find.text('1 bahan'), findsOneWidget);
    expect(find.text('1 stok menipis'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'tidak-ada');
    await tester.pump();
    expect(find.text('Bahan tidak ditemukan'), findsOneWidget);
  });

  testWidgets('inventory cost tracking shows its summary cards', (
    tester,
  ) async {
    setDesktopSize(tester);
    await tester.runAsync(() async {
      await database.insertInventoryItem(milk);
    });
    final provider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => provider.init());

    await tester.pumpWidget(
      wrap(const InventoryCostTrackingScreen(), provider: provider),
    );
    await tester.pump();

    expect(find.text('Pelacakan Biaya Inventori'), findsOneWidget);
    expect(find.text('Bulanan'), findsOneWidget);
    expect(find.text('Total Biaya'), findsOneWidget);
    expect(find.text('Rata-rata'), findsOneWidget);
  });

  testWidgets('restock suggestions shows its empty state', (tester) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const RestockSuggestionsScreen()));
    await pumpUntil(
      tester,
      () =>
          find.text('Stok cukup untuk 30 hari ke depan').evaluate().isNotEmpty,
    );

    expect(find.text('Saran Restock'), findsOneWidget);
  });

  testWidgets('shift history shows its empty state', (tester) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const ShiftHistoryScreen()));
    await pumpUntil(
      tester,
      () => find.text('Belum ada shift yang ditutup').evaluate().isNotEmpty,
    );

    expect(find.text('Riwayat Shift'), findsOneWidget);
  });

  testWidgets('supplier screen lists suppliers and opens the detail screen', (
    tester,
  ) async {
    setDesktopSize(tester);
    await tester.runAsync(() async {
      await database.insertSupplier(supplier);
    });

    await tester.pumpWidget(wrap(const SupplierScreen()));
    await pumpUntil(
      tester,
      () => find.text('CV Sumber Susu').evaluate().isNotEmpty,
    );

    expect(find.text('Supplier'), findsOneWidget);
    expect(find.text('CV Sumber Susu'), findsOneWidget);

    await tester.pumpWidget(wrap(SupplierDetailScreen(supplier: supplier)));
    await pumpAsync(tester);

    expect(find.text('CV Sumber Susu'), findsOneWidget);
    expect(find.text('Item dari supplier ini'), findsOneWidget);
    expect(find.text('Pembelian dari supplier ini'), findsOneWidget);
  });

  testWidgets('expense screen shows its empty state', (tester) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const ExpenseManagementScreen()));
    await pumpUntil(
      tester,
      () => find.text('Tidak ada pengeluaran').evaluate().isNotEmpty,
    );

    expect(find.text('Pengeluaran'), findsOneWidget);
  });

  testWidgets('pos transaction list shows its empty state', (tester) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const PosTransactionListScreen()));
    await pumpUntil(
      tester,
      () => find.text('Belum ada transaksi').evaluate().isNotEmpty,
    );

    expect(find.text('Daftar Transaksi POS'), findsOneWidget);
  });

  testWidgets('financial reports screen opens with its export actions', (
    tester,
  ) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const FinancialReportsScreen()));
    await pumpAsync(tester);

    expect(find.text('Laporan Keuangan'), findsOneWidget);
    expect(
      find.byKey(const Key('financial-reports-accountant-button')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('financial-reports-csv-button')),
      findsOneWidget,
    );
  });

  testWidgets('transaction import preview edits and removes a transaction', (
    tester,
  ) async {
    setDesktopSize(tester);
    final transaction = PosTransaction(
      id: 't1',
      items: [
        PosTransactionItem(
          productId: 'p1',
          productName: 'Kopi Susu',
          quantity: 1,
          unitPrice: 10000,
          totalItemPrice: 10000,
        ),
      ],
      subtotal: 10000,
      tax: 0,
      discount: 0,
      total: 10000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: DateTime(2026, 1, 1, 10),
    );

    await tester.pumpWidget(
      wrap(PosTransactionImportPreviewScreen(transactions: [transaction])),
    );
    await tester.pump();

    expect(find.text('Tinjau & Edit Transaksi'), findsOneWidget);
    expect(find.text('Transaksi 1'), findsOneWidget);
    expect(
      find.byKey(const Key('import-transactions-confirm')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Hapus transaksi'));
    await tester.pump();

    expect(find.text('Tidak ada transaksi untuk diimpor'), findsOneWidget);
    final confirm = tester.widget<FilledButton>(
      find.byKey(const Key('import-transactions-confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('cashier import screen shows its picker card', (tester) async {
    setDesktopSize(tester);
    await tester.pumpWidget(wrap(const CashierTransactionsImportScreen()));
    await pumpAsync(tester, rounds: 10);

    expect(find.text('Impor Transaksi Kasir'), findsOneWidget);
    expect(find.text('Laporan dari kasir'), findsOneWidget);
    expect(find.text('Pilih File Laporan Shift'), findsOneWidget);
  });
}
