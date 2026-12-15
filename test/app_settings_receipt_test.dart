import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('receipt customization has safe defaults', () {
    final settings = AppSettings();

    expect(settings.receiptLogoPath, '');
    expect(settings.showQrisOnReceipt, isFalse);
  });

  test('copyWith and map round-trip keep logo and QRIS toggle', () {
    final settings = AppSettings().copyWith(
      receiptLogoPath: '/data/logo.png',
      showQrisOnReceipt: true,
    );

    expect(settings.receiptLogoPath, '/data/logo.png');
    expect(settings.showQrisOnReceipt, isTrue);

    final restored = AppSettings.fromMap(settings.toMap());
    expect(restored.receiptLogoPath, '/data/logo.png');
    expect(restored.showQrisOnReceipt, isTrue);
  });

  test('SettingsService persists logo path and QRIS receipt toggle', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final service = SettingsService();

    expect(
      await service.saveSettings(
        AppSettings(
          receiptLogoPath: '/docs/receipt_logo.png',
          showQrisOnReceipt: true,
          receiptHeader: 'Jl. Merdeka 1',
          receiptFooter: 'Terima kasih',
        ),
      ),
      isTrue,
    );

    final loaded = await service.loadSettings();
    expect(loaded.receiptLogoPath, '/docs/receipt_logo.png');
    expect(loaded.showQrisOnReceipt, isTrue);
    expect(loaded.receiptHeader, 'Jl. Merdeka 1');
    expect(loaded.receiptFooter, 'Terima kasih');
  });
}
