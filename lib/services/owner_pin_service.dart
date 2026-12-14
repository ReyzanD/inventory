import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hashes and verifies the optional owner PIN.
///
/// PINs are stored as `pbkdf2_sha256$<iterations>$<salt>$<hash>` so a leaked
/// settings file or backup does not expose the PIN itself. Legacy plaintext
/// values are still accepted so existing installs can migrate on load.
class OwnerPinService {
  static const String _algorithm = 'pbkdf2_sha256';
  static const int _iterations = 20000;
  static const int _saltLength = 16;
  static const int _keyLength = 32;

  static bool isHashed(String value) => value.startsWith('$_algorithm\$');

  static const String _recoveryAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Membuat kode pemulihan yang mudah dibaca, mis. `K7F2-9QX4-M3RT`.
  /// Huruf yang mirip angka (I, O, 0, 1) tidak dipakai supaya tidak salah baca.
  static String generateRecoveryCode() {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 12; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('-');
      buffer.write(_recoveryAlphabet[random.nextInt(_recoveryAlphabet.length)]);
    }
    return buffer.toString();
  }

  /// Menyamakan bentuk kode: huruf besar, tanpa spasi dan tanda hubung.
  static String normalizeRecoveryCode(String code) =>
      code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// Mencocokkan kode pemulihan yang diketik dengan hash tersimpan.
  static bool verifyRecoveryCode(String code, String storedHash) {
    final normalized = normalizeRecoveryCode(code);
    if (normalized.isEmpty) return false;
    return verifyPin(normalized, storedHash);
  }

  /// Returns a salted hash for [pin].
  static String hashPin(String pin) {
    final salt = _randomBytes(_saltLength);
    final derived = _pbkdf2(utf8.encode(pin), salt, _iterations, _keyLength);
    return '$_algorithm\$$_iterations\$${base64Url.encode(salt)}'
        '\$${base64Url.encode(derived)}';
  }

  /// Checks [pin] against a stored hash, or against a legacy plaintext value.
  static bool verifyPin(String pin, String stored) {
    if (stored.isEmpty) return false;

    if (!isHashed(stored)) {
      return _constantTimeEquals(utf8.encode(pin), utf8.encode(stored));
    }

    final parts = stored.split(r'$');
    if (parts.length != 4) return false;

    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations <= 0 || iterations > 1000000) {
      return false;
    }

    try {
      final salt = base64Url.decode(parts[2]);
      final expected = base64Url.decode(parts[3]);
      if (salt.isEmpty || expected.isEmpty) return false;

      final actual = _pbkdf2(
        utf8.encode(pin),
        salt,
        iterations,
        expected.length,
      );
      return _constantTimeEquals(actual, expected);
    } catch (_) {
      return false;
    }
  }

  static List<int> _pbkdf2(
    List<int> password,
    List<int> salt,
    int iterations,
    int keyLength,
  ) {
    final hmac = Hmac(sha256, password);
    final blockCount = (keyLength / 32).ceil();
    final output = <int>[];

    for (var block = 1; block <= blockCount; block++) {
      var u = hmac.convert([...salt, ..._int32be(block)]).bytes;
      final t = List<int>.from(u);

      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
    }

    return output.sublist(0, keyLength);
  }

  static List<int> _int32be(int value) => [
    (value >> 24) & 0xff,
    (value >> 16) & 0xff,
    (value >> 8) & 0xff,
    value & 0xff,
  ];

  static List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
