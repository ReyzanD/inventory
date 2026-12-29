import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart' as provider;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/pos_product_provider.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/cashier_closing_screen.dart';
import 'package:inventory/screens/pos_screen.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/settings_service.dart';

/// Regresi: kasir bisa memulai shift langsung dari POS tanpa keluar ke menu
/// Shift, dan modal awal tersimpan di pengaturan.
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_pos_shift');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  /// Biarkan query sqflite (yang memakai timer nyata) selesai di dalam
  /// fake-async milik widget test.
  Future<void> pumpAsync(WidgetTester tester, {int rounds = 20}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  Future<void> pumpPos(
    WidgetTester tester,
    _StubSettingsService settingsService,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(settingsService),
        ),
      ],
    );
    addTearDown(container.dispose);

    final inventoryProvider = InventoryProvider.forTesting(InventoryService());
    await tester.runAsync(() => inventoryProvider.init());
    final posProvider = PosProductProvider();
    await tester.runAsync(() => posProvider.loadImportedProducts());

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: provider.MultiProvider(
          providers: [
            provider.ChangeNotifierProvider.value(value: inventoryProvider),
            provider.ChangeNotifierProvider.value(value: posProvider),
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
    await tester.pump(const Duration(milliseconds: 100));
    await pumpAsync(tester);
  }

  Future<void> settleAndUnmount(WidgetTester tester) async {
    // Selesaikan query database dan timer notifikasi sebelum database test
    // ditutup, supaya tidak ada timer yang tertinggal.
    await pumpAsync(tester);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
  }

  testWidgets('tombol Mulai Shift menyimpan modal awal dari POS', (
    tester,
  ) async {
    final settingsService = _StubSettingsService(AppSettings());
    await pumpPos(tester, settingsService);

    expect(find.byKey(const Key('pos-start-shift-button')), findsOneWidget);
    expect(find.text('Mulai Shift'), findsOneWidget);
    // Banner peringatan shift belum dimulai tampil dengan tombol mulai shift.
    expect(
      find.byKey(const Key('pos-shift-not-started-banner')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('pos-banner-start-shift-button')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('pos-start-shift-button')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('start-shift-cash-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('start-shift-cash-field')),
      '150000',
    );
    await tester.tap(find.byKey(const Key('start-shift-confirm')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(settingsService.settings.shiftOpeningCash, 150000);
    expect(settingsService.settings.shiftStartedAtMillis, greaterThan(0));
    expect(find.byKey(const Key('pos-start-shift-button')), findsNothing);
    expect(find.byKey(const Key('pos-shift-not-started-banner')), findsNothing);

    await settleAndUnmount(tester);
  });

  testWidgets('modal awal kosong tidak memulai shift', (tester) async {
    final settingsService = _StubSettingsService(AppSettings());
    await pumpPos(tester, settingsService);

    await tester.tap(find.byKey(const Key('pos-start-shift-button')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('start-shift-confirm')));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Masukkan modal awal'), findsOneWidget);
    expect(settingsService.settings.shiftStartedAtMillis, 0);

    await settleAndUnmount(tester);
  });

  testWidgets('tombol tidak tampil saat shift sudah aktif', (tester) async {
    final settingsService = _StubSettingsService(
      AppSettings(
        shiftStartedAtMillis: DateTime(2026, 1, 1).millisecondsSinceEpoch,
        shiftOpeningCash: 100000,
      ),
    );
    await pumpPos(tester, settingsService);

    expect(find.byKey(const Key('pos-start-shift-button')), findsNothing);
    expect(find.byKey(const Key('pos-shift-not-started-banner')), findsNothing);

    await settleAndUnmount(tester);
  });

  testWidgets('shift aktif menampilkan tombol Tutup Shift dan rekapnya', (
    tester,
  ) async {
    final settingsService = _StubSettingsService(
      AppSettings(
        shiftStartedAtMillis: DateTime.now().millisecondsSinceEpoch,
        shiftOpeningCash: 100000,
      ),
    );
    await pumpPos(tester, settingsService);

    final closeButton = find.byKey(const Key('pos-close-shift-button'));
    expect(closeButton, findsOneWidget);
    expect(find.text('Tutup Shift'), findsOneWidget);

    await tester.tap(closeButton);
    await pumpAsync(tester);

    expect(find.byType(CashierClosingScreen), findsOneWidget);
    expect(find.byKey(const Key('shift-end-button')), findsOneWidget);

    await settleAndUnmount(tester);
  });

  testWidgets('dialog hitung uang fisik ditutup tanpa error controller', (
    tester,
  ) async {
    final settingsService = _StubSettingsService(
      AppSettings(
        shiftStartedAtMillis: DateTime.now().millisecondsSinceEpoch,
        shiftOpeningCash: 100000,
      ),
    );
    await pumpPos(tester, settingsService);

    await tester.tap(find.byKey(const Key('pos-close-shift-button')));
    await pumpAsync(tester);
    await tester.tap(find.byKey(const Key('shift-end-button')));
    await pumpAsync(tester);

    final field = find.byKey(const Key('shift-counted-cash-field'));
    expect(field, findsOneWidget);
    await tester.enterText(field, '120000');
    await tester.pump();

    // Batal menutup dialog. Dulu controller dibuang sebelum animasi tutup
    // selesai, jadi field memakai controller yang sudah dibuang.
    await tester.tap(find.widgetWithText(TextButton, 'Batal'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.takeException(), isNull);
    expect(field, findsNothing);
    await settleAndUnmount(tester);
  });
}
