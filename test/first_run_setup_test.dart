import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/first_run_setup_screen.dart';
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

Widget _harness(_StubSettingsService service) {
  return ProviderScope(
    overrides: [
      settingsProvider.overrideWith((ref) => SettingsNotifier(service)),
    ],
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FirstRunSetupScreen(onFinished: () {}),
    ),
  );
}

void _wide(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('setup menyimpan peran, nama toko, dan tanda selesai', (
    tester,
  ) async {
    _wide(tester);
    final service = _StubSettingsService(AppSettings());
    await tester.pumpWidget(_harness(service));
    await tester.pumpAndSettle();

    // Nama toko wajib sebelum lanjut.
    await tester.tap(find.byKey(const Key('setup-primary')));
    await tester.pumpAndSettle();
    expect(find.text('Nama toko wajib diisi.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('setup-store-name')),
      'Kopi Senja',
    );
    await tester.tap(find.byKey(const Key('setup-role-cashier')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('setup-primary')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('setup-cashier-name')),
      'Rina',
    );
    await tester.tap(find.byKey(const Key('setup-primary')));
    await tester.pumpAndSettle();

    expect(service.settings.setupCompleted, isTrue);
    expect(service.settings.storeName, 'Kopi Senja');
    expect(service.settings.cashierName, 'Rina');
    expect(service.settings.storeRole, 'cashier');
  });

  testWidgets('lewati pengaturan hanya menandai wizard selesai', (tester) async {
    _wide(tester);
    final service = _StubSettingsService(AppSettings());
    await tester.pumpWidget(_harness(service));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('setup-skip')));
    await tester.pumpAndSettle();

    expect(service.settings.setupCompleted, isTrue);
    expect(service.settings.storeName, isEmpty);
    expect(service.settings.storeRole, 'owner');
  });
}
