import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/settings_screen.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:inventory/themes/app_theme.dart';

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

Future<void> _pumpSettings(WidgetTester tester, {required double width}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      settingsProvider.overrideWith(
        (ref) => SettingsNotifier(
          _StubSettingsService(
            AppSettings(storeName: 'Kopi Bonanno', setupCompleted: true),
          ),
        ),
      ),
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
        theme: InventoryTheme.theme,
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets(
    'Settings shows the profit target heading once and centers a bounded form column',
    (tester) async {
      await _pumpSettings(tester, width: 1440);

      final l10n = lookupAppLocalizations(const Locale('id'));
      expect(find.text(l10n.profitTarget), findsOneWidget);

      final content = find.byKey(const Key('settings-content'));
      expect(content, findsOneWidget);
      final rect = tester.getRect(content);
      expect(rect.width, lessThanOrEqualTo(960));
      expect(rect.center.dx, closeTo(720, 1));

      final header = tester.widget<Text>(
        find.text(l10n.settingsStoreRoleSection),
      );
      expect(header.style?.fontSize, lessThanOrEqualTo(18));
    },
  );
}
