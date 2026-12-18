// Harness screenshot UI desktop (1440x900) untuk redesign.
// Jalankan: flutter test --update-goldens tool/ui_shots_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart' as provider;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/models/shift_report.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/pos_product_provider.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/models/financial_kpi_metric.dart';
import 'package:inventory/screens/add_edit_expense_screen.dart';
import 'package:inventory/screens/add_inventory_item_screen.dart';
import 'package:inventory/screens/add_product_screen.dart';
import 'package:inventory/screens/backup_restore_screen.dart';
import 'package:inventory/screens/cashier_transactions_import_screen.dart';
import 'package:inventory/screens/financial_kpi_detail_screen.dart';
import 'package:inventory/screens/financial_reports_screen.dart';
import 'package:inventory/screens/first_run_setup_screen.dart';
import 'package:inventory/screens/inventory_cost_tracking_screen.dart';
import 'package:inventory/screens/pos_transaction_import_preview_screen.dart';
import 'package:inventory/screens/pos_transaction_list_screen.dart';
import 'package:inventory/screens/responsive_dashboard_screen.dart';
import 'package:inventory/screens/restock_suggestions_screen.dart';
import 'package:inventory/screens/splash_screen.dart';
import 'package:inventory/screens/supplier_screen.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/shell/app_sidebar.dart';

class _StubSettingsService extends SettingsService {
  AppSettings settings;

  _StubSettingsService(this.settings);

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<bool> saveSettings(AppSettings newSettings) async {
    settings = newSettings;
    return true;
  }
}

Future<void> _loadFonts() async {
  const dir = '/home/luicy/CODE/flutter/bin/cache/artifacts/material_fonts';
  final roboto = FontLoader('Roboto');
  for (final name in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
    'Roboto-Italic.ttf',
  ]) {
    final file = File('$dir/$name');
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      roboto.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await roboto.load();
  // Beberapa widget memakai TextStyle tanpa fontFamily; timpa font default test.
  for (final family in ['FlutterTest', 'Ahem']) {
    final fallback = FontLoader(family);
    for (final name in ['Roboto-Regular.ttf', 'Roboto-Bold.ttf']) {
      final file = File('$dir/$name');
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        fallback.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
    }
    await fallback.load();
  }
  final icons = FontLoader('MaterialIcons');
  final iconFile = File('$dir/MaterialIcons-Regular.otf');
  if (iconFile.existsSync()) {
    final bytes = await iconFile.readAsBytes();
    icons.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await icons.load();
}

Future<void> _pumpAsync(WidgetTester tester, {int rounds = 25}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
  }
}

Future<void> _seed(LocalDatabaseService db) async {
  final now = DateTime.now();
  // Jam dini hari supaya transaksi hari ini selalu dianggap sudah lewat,
  // berapa pun jam tes dijalankan.
  final today = DateTime(now.year, now.month, now.day, 0, 5);

  await db.insertInventoryItem(
    InventoryItem(
      id: 'inv-1',
      name: 'Susu UHT',
      description: 'Susu segar 1 liter',
      quantity: 12,
      unit: 'liter',
      costPerUnit: 18000,
      dateAdded: now.subtract(const Duration(days: 20)),
      category: 'Bahan Baku',
      lowStockThreshold: 5,
      expiryDate: now.add(const Duration(days: 8)),
    ),
  );
  await db.insertInventoryItem(
    InventoryItem(
      id: 'inv-2',
      name: 'Biji Kopi Arabika',
      description: 'Roasted beans 1 kg',
      quantity: 3,
      unit: 'kg',
      costPerUnit: 145000,
      dateAdded: now.subtract(const Duration(days: 30)),
      category: 'Bahan Baku',
      lowStockThreshold: 5,
      expiryDate: now.add(const Duration(days: 60)),
    ),
  );
  await db.insertInventoryItem(
    InventoryItem(
      id: 'inv-3',
      name: 'Gula Aren Cair',
      description: 'Gula aren 1 liter',
      quantity: 20,
      unit: 'liter',
      costPerUnit: 22000,
      dateAdded: now.subtract(const Duration(days: 10)),
      category: 'Bahan Baku',
      lowStockThreshold: 4,
      expiryDate: now.add(const Duration(days: 25)),
    ),
  );
  await db.insertInventoryItem(
    InventoryItem(
      id: 'inv-4',
      name: 'Es Batu',
      description: 'Kristal es 10 kg',
      quantity: 2,
      unit: 'kg',
      costPerUnit: 8000,
      dateAdded: now.subtract(const Duration(days: 2)),
      category: 'Bahan Baku',
      lowStockThreshold: 5,
    ),
  );

  await db.insertProduct(
    Product(
      id: 'prod-1',
      name: 'Es Kopi Susu',
      description: 'Kopi susu gula aren',
      sellingPrice: 18000,
      components: [
        ProductComponent(
          inventoryItemId: 'inv-1',
          quantityNeeded: 0.15,
          unit: 'liter',
        ),
      ],
      dateCreated: now.subtract(const Duration(days: 25)),
      category: 'Minuman',
      barcode: '8991234567890',
    ),
  );
  await db.insertProduct(
    Product(
      id: 'prod-2',
      name: 'Americano',
      description: 'Kopi hitam dingin',
      sellingPrice: 15000,
      components: [
        ProductComponent(
          inventoryItemId: 'inv-2',
          quantityNeeded: 0.018,
          unit: 'kg',
        ),
      ],
      dateCreated: now.subtract(const Duration(days: 25)),
      category: 'Minuman',
    ),
  );
  await db.insertProduct(
    Product(
      id: 'prod-3',
      name: 'Croissant Butter',
      description: 'Roti mentega panggang',
      sellingPrice: 25000,
      components: [],
      dateCreated: now.subtract(const Duration(days: 15)),
      category: 'Makanan',
    ),
  );
  await db.insertProduct(
    Product(
      id: 'prod-4',
      name: 'Matcha Latte',
      description: 'Matcha dengan susu',
      sellingPrice: 22000,
      components: [
        ProductComponent(
          inventoryItemId: 'inv-1',
          quantityNeeded: 0.2,
          unit: 'liter',
        ),
      ],
      dateCreated: now.subtract(const Duration(days: 12)),
      category: 'Minuman',
    ),
  );

  await db.insertSupplier(
    Supplier(
      id: 'sup-1',
      name: 'CV Sumber Kopi',
      contactName: 'Budi Santoso',
      email: 'budi@sumberkopi.id',
      phone: '081234567890',
      address: 'Jl. Merdeka No. 12',
      city: 'Bandung',
      country: 'Indonesia',
      taxId: '01.234.567.8-901.000',
      dateCreated: now.subtract(const Duration(days: 60)),
      dateUpdated: now.subtract(const Duration(days: 5)),
    ),
  );
  await db.insertSupplier(
    Supplier(
      id: 'sup-2',
      name: 'Toko Bahan Segar',
      contactName: 'Siti Aminah',
      email: 'siti@bahansegar.id',
      phone: '082198765432',
      address: 'Jl. Pasar Baru No. 3',
      city: 'Bandung',
      country: 'Indonesia',
      taxId: '',
      dateCreated: now.subtract(const Duration(days: 45)),
      dateUpdated: now.subtract(const Duration(days: 3)),
    ),
  );

  final expenseService = await db.expenseService;
  await expenseService.insertExpense(
    Expense(
      id: 'exp-1',
      description: 'Listrik toko',
      amount: 450000,
      category: ExpenseCategory.utilities,
      expenseDate: today.subtract(const Duration(days: 1)),
      dateCreated: today.subtract(const Duration(days: 1)),
    ),
  );
  await expenseService.insertExpense(
    Expense(
      id: 'exp-2',
      description: 'Gaji barista',
      amount: 1500000,
      category: ExpenseCategory.salary,
      expenseDate: today.subtract(const Duration(days: 2)),
      dateCreated: today.subtract(const Duration(days: 2)),
    ),
  );

  final posService = await db.posTransactionService;
  await posService.insertPosTransaction(
    PosTransaction(
      id: 'tx-1',
      items: [
        PosTransactionItem(
          productId: 'prod-1',
          productName: 'Es Kopi Susu',
          quantity: 2,
          unitPrice: 18000,
          totalItemPrice: 36000,
          unitCogs: 9000,
        ),
        PosTransactionItem(
          productId: 'prod-3',
          productName: 'Croissant Butter',
          quantity: 1,
          unitPrice: 25000,
          totalItemPrice: 25000,
          unitCogs: 12000,
        ),
      ],
      subtotal: 61000,
      tax: 0,
      discount: 0,
      total: 61000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: today,
    ),
  );
  await posService.insertPosTransaction(
    PosTransaction(
      id: 'tx-2',
      items: [
        PosTransactionItem(
          productId: 'prod-2',
          productName: 'Americano',
          quantity: 1,
          unitPrice: 15000,
          totalItemPrice: 15000,
          unitCogs: 6000,
        ),
      ],
      subtotal: 15000,
      tax: 0,
      discount: 0,
      total: 15000,
      paymentMethod: PaymentMethod.other,
      transactionDate: today.add(const Duration(minutes: 30)),
    ),
  );
  await posService.insertPosTransaction(
    PosTransaction(
      id: 'tx-3',
      items: [
        PosTransactionItem(
          productId: 'prod-4',
          productName: 'Matcha Latte',
          quantity: 3,
          unitPrice: 22000,
          totalItemPrice: 66000,
          unitCogs: 11000,
        ),
      ],
      subtotal: 66000,
      tax: 0,
      discount: 0,
      total: 66000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: today.subtract(const Duration(days: 1)),
    ),
  );

  final shiftService = await db.shiftReportService;
  await shiftService.insertShiftReport(
    ShiftReport(
      id: 'shift-1',
      startedAt: today.subtract(const Duration(hours: 2)),
      closedAt: today.add(const Duration(hours: 6)),
      cashierName: 'Rizal',
      storeName: 'Kopi Bonanno',
      transactionCount: 2,
      totalSales: 76000,
      cashSales: 61000,
      drawerExpenses: 15000,
      openingCash: 100000,
      expectedCash: 146000,
      countedCash: 146000,
      cogs: 30000,
      grossProfit: 46000,
      paymentBreakdown: const {'cash': 61000, 'other': 15000},
    ),
  );

  final posProductService = await db.posProductService;
  await posProductService.insertPosProduct(
    Product(
      id: 'prod-1',
      name: 'Es Kopi Susu',
      description: 'Kopi susu gula aren',
      sellingPrice: 18000,
      components: [],
      dateCreated: now,
      category: 'Minuman',
    ),
  );
  await posProductService.insertPosProduct(
    Product(
      id: 'prod-2',
      name: 'Americano',
      description: 'Kopi hitam dingin',
      sellingPrice: 15000,
      components: [],
      dateCreated: now,
      category: 'Minuman',
    ),
  );
  await posProductService.insertPosProduct(
    Product(
      id: 'prod-3',
      name: 'Croissant Butter',
      description: 'Roti mentega panggang',
      sellingPrice: 25000,
      components: [],
      dateCreated: now,
      category: 'Makanan',
    ),
  );
  await posProductService.insertPosProduct(
    Product(
      id: 'prod-4',
      name: 'Matcha Latte',
      description: 'Matcha dengan susu',
      sellingPrice: 22000,
      components: [],
      dateCreated: now,
      category: 'Minuman',
    ),
  );
}

ThemeData _withRoboto(ThemeData theme) {
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: 'Roboto'),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() async {
    sqflite.databaseFactory = databaseFactoryFfi;
    await _loadFonts();
  });

  setUp(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('boninv_ui_shots');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
    await _seed(database);
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    required bool dark,
    String role = 'owner',
    bool shiftOpen = true,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = AppSettings(
      storeName: 'Kopi Bonanno',
      cashierName: 'Rizal',
      storeRole: role,
      setupCompleted: true,
      shiftStartedAtMillis:
          shiftOpen ? DateTime.now().millisecondsSinceEpoch : 0,
      shiftOpeningCash: 100000,
    );
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(_StubSettingsService(settings)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: UncontrolledProviderScope(
          container: container,
          child: provider.MultiProvider(
            providers: [
              provider.ChangeNotifierProvider.value(value: inventoryProvider),
              provider.ChangeNotifierProvider.value(value: posProvider),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _withRoboto(InventoryTheme.theme),
              darkTheme: _withRoboto(InventoryTheme.darkTheme),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ResponsiveDashboardScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester);
  }

  Future<void> shot(WidgetTester tester, String path) async {
    await expectLater(
      find.byKey(const Key('shot')),
      matchesGoldenFile(path),
    );
  }

  Future<void> openMenu(WidgetTester tester, String label) async {
    Finder item() => find.descendant(
          of: find.byType(AppSidebar),
          matching: find.text(label),
        );
    var tries = 0;
    while (item().evaluate().isEmpty && tries < 8) {
      await tester.dragFrom(const Offset(140, 650), const Offset(0, -250));
      await tester.pump(const Duration(milliseconds: 150));
      tries++;
    }
    await tester.ensureVisible(item().first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(item().first);
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester);
  }

  Future<void> captureScreen(
    WidgetTester tester,
    String folder,
    String menuLabel,
  ) async {
    for (final dark in [false, true]) {
      await pumpShell(tester, dark: dark);
      if (menuLabel != 'Dashboard') {
        await openMenu(tester, menuLabel);
      }
      await shot(tester, 'shots_raw/$folder/${dark ? 3 : 1}.png');
      await tester.dragFrom(const Offset(800, 500), const Offset(0, -450));
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, 'shots_raw/$folder/${dark ? 4 : 2}.png');
    }
  }

  testWidgets('owner menu screens', (tester) async {
    final screens = <String, String>{
      'dashboard': 'Dashboard',
      'inventori': 'Inventori',
      'stock-opname': 'Stock Opname',
      'produk': 'Produk',
      'supplier': 'Supplier',
      'daftar-belanja-supplier': 'Daftar Belanja Supplier',
      'analisis-penjualan': 'Analisis Penjualan',
      'pos': 'POS',
      'dashboard-keuangan': 'Dashboard Keuangan',
      'laporan': 'Laporan',
      'pengeluaran': 'Pengeluaran',
      'riwayat-transaksi': 'Riwayat Transaksi',
      'data-untuk-kasir': 'Data untuk Kasir',
      'impor-transaksi-kasir': 'Impor Transaksi Kasir',
      'riwayat-shift': 'Riwayat Shift',
      'notifikasi': 'Notifikasi',
      'pengaturan': 'Pengaturan',
    };
    for (final entry in screens.entries) {
      try {
        await captureScreen(tester, entry.key, entry.value);
      } catch (e) {
        // ignore: avoid_print
        print('FAILED ${entry.key}: $e');
      }
    }
  });

  Future<void> pumpStandalone(
    WidgetTester tester,
    Widget screen, {
    required bool dark,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = AppSettings(
      storeName: 'Kopi Bonanno',
      cashierName: 'Rizal',
      setupCompleted: true,
      shiftStartedAtMillis: DateTime.now().millisecondsSinceEpoch,
      shiftOpeningCash: 100000,
    );
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(_StubSettingsService(settings)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: UncontrolledProviderScope(
          container: container,
          child: provider.MultiProvider(
            providers: [
              provider.ChangeNotifierProvider.value(value: inventoryProvider),
              provider.ChangeNotifierProvider.value(value: posProvider),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _withRoboto(InventoryTheme.theme),
              darkTheme: _withRoboto(InventoryTheme.darkTheme),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: screen,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester);
  }

  Future<void> captureStandalone(
    WidgetTester tester,
    String folder,
    Widget Function() build,
  ) async {
    for (final dark in [false, true]) {
      await pumpStandalone(tester, build(), dark: dark);
      await shot(tester, 'shots_raw/$folder/${dark ? 3 : 1}.png');
      await tester.dragFrom(const Offset(800, 500), const Offset(0, -450));
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, 'shots_raw/$folder/${dark ? 4 : 2}.png');
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester, rounds: 12);
  }

  Future<void> tapTextContaining(WidgetTester tester, String text) async {
    final finder = find.textContaining(text);
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester, rounds: 12);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(finder.first);
    await tester.pump(const Duration(milliseconds: 100));
    await _pumpAsync(tester, rounds: 12);
  }

  Future<void> captureDialog(
    WidgetTester tester,
    String folder,
    String menuLabel,
    Future<void> Function() open, {
    String role = 'owner',
    bool shiftOpen = true,
  }) async {
    for (final dark in [false, true]) {
      await pumpShell(
        tester,
        dark: dark,
        role: role,
        shiftOpen: shiftOpen,
      );
      if (menuLabel != 'Dashboard') {
        await openMenu(tester, menuLabel);
      }
      await open();
      await _pumpAsync(tester, rounds: 10);
      await shot(tester, 'shots_raw/$folder/${dark ? 3 : 1}.png');
      await tester.dragFrom(const Offset(720, 450), const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, 'shots_raw/$folder/${dark ? 4 : 2}.png');
    }
  }

  testWidgets('cashier screens', (tester) async {
    final screens = <String, String>{
      'kasir-pos': 'POS',
      'kasir-stok': 'Stok',
      'kasir-data-toko': 'Data Toko',
      'kasir-riwayat-transaksi': 'Riwayat Transaksi',
      'kasir-tutup-kasir': 'Tutup Kasir',
    };
    for (final entry in screens.entries) {
      try {
        for (final dark in [false, true]) {
          await pumpShell(tester, dark: dark, role: 'cashier');
          await openMenu(tester, entry.value);
          await shot(tester, 'shots_raw/${entry.key}/${dark ? 3 : 1}.png');
          await tester.dragFrom(const Offset(800, 500), const Offset(0, -450));
          await tester.pump(const Duration(milliseconds: 300));
          await shot(tester, 'shots_raw/${entry.key}/${dark ? 4 : 2}.png');
        }
      } catch (e) {
        // ignore: avoid_print
        print('FAILED ${entry.key}: $e');
      }
    }
  });

  testWidgets('form and detail screens', (tester) async {
    final now = DateTime.now();
    final posTxService = await database.posTransactionService;
    final expenseService = await database.expenseService;
    final product = Product(
      id: 'prod-1',
      name: 'Es Kopi Susu',
      description: 'Kopi susu gula aren',
      sellingPrice: 18000,
      components: [
        ProductComponent(
          inventoryItemId: 'inv-1',
          quantityNeeded: 0.15,
          unit: 'liter',
        ),
      ],
      dateCreated: now.subtract(const Duration(days: 25)),
      category: 'Minuman',
      barcode: '8991234567890',
    );
    final item = InventoryItem(
      id: 'inv-2',
      name: 'Biji Kopi Arabika',
      description: 'Roasted beans 1 kg',
      quantity: 3,
      unit: 'kg',
      costPerUnit: 18000,
      dateAdded: now.subtract(const Duration(days: 20)),
      category: 'Bahan Baku',
      lowStockThreshold: 5,
      expiryDate: now.add(const Duration(days: 8)),
    );
    final supplier = Supplier(
      id: 'sup-1',
      name: 'CV Sumber Kopi',
      contactName: 'Budi Santoso',
      email: 'budi@sumberkopi.id',
      phone: '081234567890',
      address: 'Jl. Merdeka No. 12',
      city: 'Bandung',
      country: 'Indonesia',
      taxId: '01.234.567.8-901.000',
      dateCreated: now.subtract(const Duration(days: 60)),
      dateUpdated: now.subtract(const Duration(days: 5)),
    );
    final expense = Expense(
      id: 'exp-1',
      description: 'Listrik toko',
      amount: 450000,
      category: ExpenseCategory.utilities,
      expenseDate: now.subtract(const Duration(days: 1)),
      dateCreated: now.subtract(const Duration(days: 1)),
    );
    final transactions = [
      PosTransaction(
        id: 'tx-1',
        items: [
          PosTransactionItem(
            productId: 'prod-1',
            productName: 'Es Kopi Susu',
            quantity: 2,
            unitPrice: 18000,
            totalItemPrice: 36000,
          ),
        ],
        subtotal: 36000,
        tax: 0,
        discount: 0,
        total: 36000,
        paymentMethod: PaymentMethod.cash,
        transactionDate: now,
      ),
    ];
    final screens = <String, Widget Function()>{
      'tambah-produk': () => const AddProductScreen(),
      'edit-produk': () => AddProductScreen(product: product),
      'tambah-bahan': () => const AddInventoryItemScreen(),
      'edit-bahan': () => AddInventoryItemScreen(inventoryItem: item),
      'tambah-pengeluaran': () => const AddEditExpenseScreen(),
      'edit-pengeluaran': () => AddEditExpenseScreen(expense: expense),
      'backup-restore': () => const BackupRestoreScreen(),
      'first-run-setup': () => const FirstRunSetupScreen(),
      'impor-transaksi-kasir-file': () =>
          const CashierTransactionsImportScreen(),
      'pratinjau-impor-transaksi': () =>
          PosTransactionImportPreviewScreen(transactions: transactions),
      'laporan-keuangan-lengkap': () => const FinancialReportsScreen(),
      'saran-restock': () => const RestockSuggestionsScreen(),
      'pelacakan-hpp': () => const InventoryCostTrackingScreen(),
      'detail-kpi-keuangan': () => FinancialKpiDetailScreen(
        financialService: FinancialService(
          posTransactionService: posTxService,
          expenseService: expenseService,
        ),
        metric: FinancialKpiMetric.revenue,
        periodLabel: 'Bulan Ini',
        startDate: DateTime(now.year, now.month, 1),
        endDate: now,
      ),
      'detail-supplier': () => SupplierDetailScreen(supplier: supplier),
      'daftar-transaksi-pos': () => const PosTransactionListScreen(),
    };
    for (final entry in screens.entries) {
      try {
        await captureStandalone(tester, entry.key, entry.value);
      } catch (e) {
        // ignore: avoid_print
        print('FAILED ${entry.key}: $e');
      }
    }
  });

  testWidgets('splash screen', (tester) async {
    for (final dark in [false, true]) {
      await pumpStandalone(tester, const SplashScreen(), dark: dark);
      await shot(tester, 'shots_raw/splash/${dark ? 3 : 1}.png');
      await shot(tester, 'shots_raw/splash/${dark ? 4 : 2}.png');
    }
  });

  testWidgets('clickable widgets and dialogs', (tester) async {
    final dialogs = <String, Future<void> Function()>{
      'pos-keranjang': () async {
        await tapText(tester, 'Es Kopi Susu');
        await tapText(tester, 'Americano');
        await tapText(tester, 'Croissant Butter');
      },
      'pos-metode-pembayaran': () async {
        await tapText(tester, 'Es Kopi Susu');
        await tapText(tester, 'PROSES TRANSAKSI');
      },
      'pos-penjualan-manual': () async {
        await tapKey(tester, 'pos-manual-sale-button');
      },
      'pos-pengeluaran-manual': () async {
        await tapKey(tester, 'pos-manual-expense-button');
      },
      'pos-struk': () async {
        await tapText(tester, 'Es Kopi Susu');
        await tapText(tester, 'PROSES TRANSAKSI');
        await tapText(tester, 'Tunai');
        await tapKey(tester, 'pos-payment-confirm');
      },
      'pos-referensi-pembayaran': () async {
        await tapText(tester, 'Es Kopi Susu');
        await tapText(tester, 'PROSES TRANSAKSI');
        await tapText(tester, 'Transfer');
        await tapKey(tester, 'pos-payment-confirm');
      },
      'pos-mulai-shift': () async {},
      'inventori-buang-stok': () async {
        await tapKey(tester, 'inventory-waste-button');
      },
      'laporan-rekap-hari-ini': () async {
        await tapKey(tester, 'report-today-recap-button');
      },
      'pos-tahan-bill': () async {
        await tapText(tester, 'Es Kopi Susu');
        await tapText(tester, 'Tahan Bill');
      },
      'pos-bill-terbuka': () async {
        await tapText(tester, 'Bill Terbuka');
      },
      'produk-resep': () async {
        await tapTextContaining(tester, 'Atur Resep');
      },
      'inventori-detail': () async {
        await tapText(tester, 'Susu UHT');
      },
      'supplier-tambah': () async {
        await tapKey(tester, 'supplier-add-button');
      },
      'pengaturan-pin-pemilik': () async {
        await tapText(tester, 'Atur PIN');
      },
      'laporan-tab-kasir': () async {
        await tapKey(tester, 'sales-reports-tab-cashier');
      },
      'laporan-detail-shift': () async {
        await tapKey(tester, 'sales-reports-tab-cashier');
        await tapKey(tester, 'shift-report-card-shift-1');
      },
      'detail-transaksi-pos': () async {
        await tester.tap(find.byTooltip('Daftar Transaksi').first);
        await tester.pump(const Duration(milliseconds: 100));
        await _pumpAsync(tester, rounds: 25);
        await tester.tap(find.byType(Card).first);
        await tester.pump(const Duration(milliseconds: 100));
        await _pumpAsync(tester, rounds: 12);
      },
    };
    final menus = <String, String>{
      'pos-keranjang': 'POS',
      'pos-metode-pembayaran': 'POS',
      'pos-struk': 'POS',
      'pos-referensi-pembayaran': 'POS',
      'pos-mulai-shift': 'POS',
      'inventori-buang-stok': 'Inventori',
      'laporan-rekap-hari-ini': 'Laporan',
      'pos-penjualan-manual': 'POS',
      'pos-pengeluaran-manual': 'POS',
      'pos-tahan-bill': 'POS',
      'pos-bill-terbuka': 'POS',
      'produk-resep': 'Produk',
      'inventori-detail': 'Inventori',
      'supplier-tambah': 'Supplier',
      'pengaturan-pin-pemilik': 'Pengaturan',
      'laporan-tab-kasir': 'Laporan',
      'laporan-detail-shift': 'Laporan',
      'detail-transaksi-pos': 'POS',
    };
    for (final entry in dialogs.entries) {
      try {
        await captureDialog(
          tester,
          entry.key,
          menus[entry.key]!,
          entry.value,
          shiftOpen: entry.key != 'pos-mulai-shift',
        );
      } catch (e) {
        // ignore: avoid_print
        print('FAILED ${entry.key}: $e');
      }
    }
  });
}
