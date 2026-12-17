import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/pos_product_provider.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/responsive_dashboard_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:provider/provider.dart' as provider;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:inventory/services/local_database_service.dart';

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

class _StubInventoryService implements IInventoryService {
  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => const [];

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async => null;

  @override
  Future<void> addInventoryItem(InventoryItem item) async {}

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<List<Product>> getAllProducts() async => const [];

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_reports_layout');
    await databaseFactory.setDatabasesPath(dir.path);
    await LocalDatabaseService().database;
  });

  tearDown(() async {
    await (await LocalDatabaseService().database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  // Regresi: DateRangeSelector dulu memakai Expanded di AppBar.actions, tempat
  // lebarnya tak terbatas. Layout gagal dan memunculkan assertion semantics
  // '!semantics.parentDataDirty' saat menu Laporan dibuka.
  testWidgets('opening Laporan lays out and exposes semantics', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final semantics = tester.ensureSemantics();

    final service = _StubSettingsService(AppSettings());
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((ref) => SettingsNotifier(service)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: provider.MultiProvider(
          providers: [
            provider.ChangeNotifierProvider<InventoryProvider>(
              create: (_) =>
                  InventoryProvider.forTesting(_StubInventoryService()),
            ),
            provider.ChangeNotifierProvider<PosProductProvider>(
              create: (_) => PosProductProvider(),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ResponsiveDashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('Laporan').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }

    // Tab laporan baru terbuka lebih dulu: Laporan Penjualan dan Laporan Kasir.
    expect(find.text('Laporan Penjualan'), findsOneWidget);
    expect(find.text('Laporan Kasir'), findsOneWidget);
    expect(find.text('Nilai Penjualan Hari Ini'), findsOneWidget);

    // Laporan keuangan lengkap (laba rugi/arus kas) dibuka dari tombol ini.
    await tester.tap(find.text('Lihat Laporan Lengkap'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }

    expect(find.text('Laporan Keuangan'), findsOneWidget);
    expect(find.text('Laba Rugi'), findsOneWidget);

    // Tombol tanggal dan PDF duduk di AppBar hijau tua; teksnya dulu memakai
    // warna primary sehingga tidak terbaca.
    final dateLabel = tester.renderObject<RenderParagraph>(
      find.text('Pilih tanggal'),
    );
    expect(dateLabel.text.style?.color, Colors.white);
    final pdfLabel = tester.renderObject<RenderParagraph>(
      find.text('Export PDF'),
    );
    expect(pdfLabel.text.style?.color, Colors.white);

    semantics.dispose();
  });
}
