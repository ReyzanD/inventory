import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider, Consumer, Provider;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/inventory_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/pos_product_provider.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/pos_screen.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/settings_service.dart';

class _StubSettingsService extends SettingsService {
  final AppSettings settings;

  _StubSettingsService([AppSettings? settings])
    : settings =
          settings ??
          AppSettings(
            shiftStartedAtMillis: DateTime(2026, 1, 1).millisecondsSinceEpoch,
            shiftOpeningCash: 100000,
          );

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<bool> saveSettings(AppSettings newSettings) async => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  final inventoryItem = InventoryItem(
    id: 'beans',
    name: 'Biji Kopi',
    description: '',
    quantity: 3,
    unit: 'kg',
    costPerUnit: 120000,
    sellingPricePerUnit: null,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Bahan Baku',
  );

  final product = Product(
    id: 'kopi',
    name: 'Kopi',
    description: '',
    sellingPrice: 20000,
    components: [
      ProductComponent(inventoryItemId: 'beans', quantityNeeded: 18, unit: 'g'),
    ],
    dateCreated: DateTime(2026, 1, 1),
    category: 'Minuman',
  );

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_pos_sale');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
    await database.insertInventoryItem(inventoryItem);
    await database.insertProduct(product);
    final posProducts = await database.posProductService;
    await posProducts.insertPosProduct(product);
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpUntil(
    WidgetTester tester,
    Future<bool> Function() condition,
  ) async {
    for (var attempt = 0; attempt < 300; attempt++) {
      if (await condition()) return;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    fail('Kondisi tidak tercapai dalam batas waktu');
  }

  testWidgets('penjualan memotong stok memakai konversi unit resep', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(_StubSettingsService()),
          ),
        ],
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: inventoryProvider),
            ChangeNotifierProvider.value(value: posProvider),
          ],
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const POSScreen(),
          ),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Kopi').evaluate().isNotEmpty,
    );

    final before = await tester.runAsync(
      () => database.getInventoryItemById('beans'),
    );
    expect(before!.quantity, closeTo(3.0, 0.000001));

    await tester.tap(find.text('Kopi').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PROSES TRANSAKSI'), findsOneWidget);

    await tester.tap(find.text('PROSES TRANSAKSI'));
    await pumpUntil(
      tester,
      () async => find.text('Tunai').evaluate().isNotEmpty,
    );

    await tester.tap(find.byKey(const Key('pos-payment-confirm')));
    await pumpUntil(
      tester,
      () async => find.text('Transaksi Selesai').evaluate().isNotEmpty,
    );

    // Struk dan dialog memakai nomor transaksi harian yang mudah dibaca.
    expect(find.text('#001'), findsOneWidget);

    final stored = await tester.runAsync(
      () => database.getInventoryItemById('beans'),
    );

    // 18 g dari 3 kg = 0,018 kg; sisa 2,982 kg.
    expect(stored!.quantity, closeTo(2.982, 0.0001));

    // Riwayat stok mencatat pengurangan 0,018 kg dalam satuan inventori.
    final logs = await tester.runAsync(() async {
      final service = await database.transactionService;
      return service.getTransactionsByItemId('beans');
    });
    final deduction = logs!.firstWhere(
      (entry) => entry.type == TransactionType.deduction,
    );
    expect(deduction.quantity, closeTo(0.018, 0.000001));
    expect(deduction.unit, 'kg');
    expect(deduction.reason, 'Used in product: Kopi');

    // HPP per unit disalin ke transaksi: 18 g × Rp120.000/kg = Rp2.160.
    final transactions = await tester.runAsync(() async {
      final service = await database.posTransactionService;
      return service.getAllPosTransactions();
    });
    expect(transactions!.single.orderNumber, 1);
    expect(transactions.single.receiptNumber, '#001');
    expect(transactions.single.items.single.unitCogs, closeTo(2160, 0.0001));

    final cogsBefore = await tester.runAsync(() async {
      final financial = FinancialService(
        posTransactionService: await database.posTransactionService,
        expenseService: await database.expenseService,
        productLoader: database.getAllProducts,
        inventoryLoader: database.getAllInventoryItems,
      );
      return financial.getCostOfGoodsSold();
    });
    expect(cogsBefore, closeTo(2160, 0.0001));

    // Mengubah harga bahan hari ini tidak boleh mengubah HPP transaksi lama.
    final cogsAfterPriceChange = await tester.runAsync(() async {
      await database.updateInventoryItem(
        InventoryItem(
          id: inventoryItem.id,
          name: inventoryItem.name,
          description: inventoryItem.description,
          quantity: inventoryItem.quantity,
          unit: inventoryItem.unit,
          costPerUnit: 900000,
          sellingPricePerUnit: inventoryItem.sellingPricePerUnit,
          dateAdded: inventoryItem.dateAdded,
          category: inventoryItem.category,
        ),
      );
      final financial = FinancialService(
        posTransactionService: await database.posTransactionService,
        expenseService: await database.expenseService,
        productLoader: database.getAllProducts,
        inventoryLoader: database.getAllInventoryItems,
      );
      return financial.getCostOfGoodsSold();
    });
    expect(cogsAfterPriceChange, closeTo(2160, 0.0001));

    // Biarkan timer notifikasi stok yang terjadwal selesai sebelum test tutup.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    inventoryProvider.dispose();
    posProvider.dispose();
  });

  testWidgets('penjualan tidak tersimpan bila stok gagal dipotong', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final brokenProduct = Product(
      id: 'rusak',
      name: 'Rusak',
      description: '',
      sellingPrice: 10000,
      components: [
        ProductComponent(
          inventoryItemId: 'tidak-ada',
          quantityNeeded: 1,
          unit: 'g',
        ),
      ],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    await tester.runAsync(() async {
      await database.insertProduct(brokenProduct);
      final posProducts = await database.posProductService;
      await posProducts.insertPosProduct(brokenProduct);
    });

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(_StubSettingsService()),
          ),
        ],
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: inventoryProvider),
            ChangeNotifierProvider.value(value: posProvider),
          ],
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const POSScreen(),
          ),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Rusak').evaluate().isNotEmpty,
    );

    await tester.tap(find.text('Rusak').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PROSES TRANSAKSI'));
    await pumpUntil(
      tester,
      () async => find.text('Tunai').evaluate().isNotEmpty,
    );
    await tester.tap(find.byKey(const Key('pos-payment-confirm')));
    await pumpUntil(
      tester,
      () async =>
          find.textContaining('Transaksi tidak disimpan').evaluate().isNotEmpty,
    );

    final transactions = await tester.runAsync(() async {
      final service = await database.posTransactionService;
      return service.getAllPosTransactions();
    });
    expect(transactions, isEmpty);

    // Tunggu toast error (auto-close 4 detik) selesai sebelum tree dibuang.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
    inventoryProvider.dispose();
    posProvider.dispose();
  });

  testWidgets('transaksi tidak bisa diselesaikan sebelum shift dimulai', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(_StubSettingsService(AppSettings())),
          ),
        ],
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: inventoryProvider),
            ChangeNotifierProvider.value(value: posProvider),
          ],
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const POSScreen(),
          ),
        ),
      ),
    );

    await pumpUntil(
      tester,
      () async => find.text('Kopi').evaluate().isNotEmpty,
    );

    await tester.tap(find.text('Kopi').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PROSES TRANSAKSI'));
    await tester.pump(const Duration(milliseconds: 400));

    // Checkout tanpa shift memunculkan tawaran memulai shift.
    expect(
      find.byKey(const Key('pos-start-shift-prompt-dialog')),
      findsOneWidget,
    );
    expect(find.text('Mulai Shift Dulu?'), findsOneWidget);
    expect(find.text('Tunai'), findsNothing);

    final transactions = await tester.runAsync(() async {
      final service = await database.posTransactionService;
      return service.getAllPosTransactions();
    });
    expect(transactions, isEmpty);

    // Batal: shift tetap belum aktif dan transaksi tetap tidak tersimpan.
    await tester.tap(find.text('Batal'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const Key('pos-start-shift-prompt-dialog')),
      findsNothing,
    );
    expect(find.text('Tunai'), findsNothing);

    // Setuju memulai shift: shift aktif lalu transaksi berlanjut ke pembayaran.
    await tester.tap(find.text('PROSES TRANSAKSI'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.byKey(const Key('pos-prompt-start-shift-confirm')),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.enterText(
      find.byKey(const Key('start-shift-cash-field')),
      '100000',
    );
    await tester.tap(find.byKey(const Key('start-shift-confirm')));
    await pumpUntil(
      tester,
      () async => find.text('Tunai').evaluate().isNotEmpty,
    );

    // Dialog pembayaran hanya terbuka setelah shift berhasil dimulai.
    expect(find.text('Tunai'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
