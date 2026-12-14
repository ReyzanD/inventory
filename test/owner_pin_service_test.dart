import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/owner_pin_service.dart';

void main() {
  test('hashes a PIN with a random salt and verifies it', () {
    final first = OwnerPinService.hashPin('1234');
    final second = OwnerPinService.hashPin('1234');

    expect(first, isNot('1234'));
    expect(first, startsWith('pbkdf2_sha256\$'));
    expect(first, isNot(second));
    expect(OwnerPinService.verifyPin('1234', first), isTrue);
    expect(OwnerPinService.verifyPin('1234', second), isTrue);
    expect(OwnerPinService.verifyPin('9999', first), isFalse);
  });

  test('rejects empty and malformed stored values', () {
    expect(OwnerPinService.verifyPin('1234', ''), isFalse);
    expect(OwnerPinService.verifyPin('1234', 'pbkdf2_sha256\$bad'), isFalse);
    expect(
      OwnerPinService.verifyPin('1234', 'pbkdf2_sha256\$0\$c2FsdA==\$aGFzaA=='),
      isFalse,
    );
  });

  test('matches the PBKDF2-HMAC-SHA256 reference vector', () {
    const stored =
        'pbkdf2_sha256\$1\$c2FsdA==\$'
        'Eg-2z_z4syxD5yJSVsT4N6hlSMkszDVICAWYfLcL4Xs=';

    expect(OwnerPinService.verifyPin('password', stored), isTrue);
    expect(OwnerPinService.verifyPin('wrong', stored), isFalse);
  });

  test('generates readable recovery codes and verifies them', () {
    final code = OwnerPinService.generateRecoveryCode();

    expect(code, matches(RegExp(r'^[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$')));
    expect(code, isNot(OwnerPinService.generateRecoveryCode()));

    final stored = OwnerPinService.hashPin(
      OwnerPinService.normalizeRecoveryCode(code),
    );
    expect(OwnerPinService.verifyRecoveryCode(code, stored), isTrue);
    // Spasi, huruf kecil, dan tanda hubung diabaikan.
    expect(
      OwnerPinService.verifyRecoveryCode(
        ' ${code.toLowerCase().replaceAll('-', ' ')} ',
        stored,
      ),
      isTrue,
    );
    expect(OwnerPinService.verifyRecoveryCode('AAAA-BBBB-CCCC', stored), isFalse);
    expect(OwnerPinService.verifyRecoveryCode('', stored), isFalse);
  });

  test('accepts a legacy plaintext PIN for migration', () {
    expect(OwnerPinService.isHashed('1234'), isFalse);
    expect(OwnerPinService.verifyPin('1234', '1234'), isTrue);
    expect(OwnerPinService.verifyPin('9999', '1234'), isFalse);
  });
}
