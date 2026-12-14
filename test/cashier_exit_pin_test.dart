import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/cashier_closing_screen.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/owner_pin_service.dart';
import 'package:inventory/services/settings_service.dart';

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
    dir = await Directory.systemTemp.createTemp('boninv_cashier_exit');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> pumpAsync(WidgetTester tester, {int rounds = 20}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
  }

  testWidgets('leaving cashier mode requires the owner PIN', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _StubSettingsService(
      AppSettings(
        storeRole: 'cashier',
        ownerPin: OwnerPinService.hashPin('1234'),
      ),
    );
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((ref) => SettingsNotifier(service)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CashierClosingScreen(),
        ),
      ),
    );
    await pumpAsync(tester);

    final exitButton = find.text('Kembali ke Mode Pemilik');
    await tester.ensureVisible(exitButton);
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(find.text('Masuk sebagai Pemilik'), findsOneWidget);

    final pinField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(pinField, '9999');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('PIN salah. Coba lagi.'), findsOneWidget);
    expect(service.settings.storeRole, 'cashier');

    await tester.enterText(pinField, '1234');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(service.settings.storeRole, 'owner');
    expect(find.text('Masuk sebagai Pemilik'), findsNothing);

    await pumpAsync(tester);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
  });

  testWidgets('cashier without a PIN must create one before leaving', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = _StubSettingsService(AppSettings(storeRole: 'cashier'));
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((ref) => SettingsNotifier(service)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CashierClosingScreen(),
        ),
      ),
    );
    await pumpAsync(tester);

    final exitButton = find.text('Kembali ke Mode Pemilik');
    await tester.ensureVisible(exitButton);
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(find.text('Buat PIN Pemilik'), findsOneWidget);
    expect(service.settings.storeRole, 'cashier');

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), '2468');
    await tester.enterText(fields.at(1), '2468');
    await tester.tap(find.text('Simpan PIN'));
    await tester.pumpAndSettle();

    // Kode pemulihan ditampilkan sekali setelah PIN dibuat.
    expect(
      find.byKey(const Key('owner-pin-recovery-code')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('owner-pin-recovery-done')));
    await tester.pumpAndSettle();

    expect(service.settings.storeRole, 'owner');
    expect(service.settings.ownerPin, isNot('2468'));
    expect(
      OwnerPinService.verifyPin('2468', service.settings.ownerPin),
      isTrue,
    );

    await pumpAsync(tester);
    await tester.pump(const Duration(seconds: 3));
    await pumpAsync(tester, rounds: 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpAsync(tester, rounds: 10);
  });
}
