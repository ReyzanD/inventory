import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/owner_pin_service.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates a legacy plaintext owner PIN on load', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ownerPin': '1234',
    });

    final settings = await SettingsService().loadSettings();

    expect(settings.ownerPin, isNot('1234'));
    expect(OwnerPinService.verifyPin('1234', settings.ownerPin), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ownerPin'), settings.ownerPin);
  });

  test('keeps an already hashed owner PIN unchanged', () async {
    final hashed = OwnerPinService.hashPin('1234');
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ownerPin': hashed,
    });

    final settings = await SettingsService().loadSettings();

    expect(settings.ownerPin, hashed);
  });
}
