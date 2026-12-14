import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Kunci ARB harus unik. JSON membuang duplikat tanpa peringatan, sehingga
/// teks yang salah bisa menang tanpa terlihat.
void main() {
  final files = ['lib/l10n/app_id.arb', 'lib/l10n/app_en.arb'];

  for (final path in files) {
    test('$path tidak punya kunci ganda', () {
      final pattern = RegExp(r'^\s{2}"([^"@][^"]*)":', multiLine: true);
      final keys = pattern
          .allMatches(File(path).readAsStringSync())
          .map((m) => m.group(1)!)
          .toList();

      final duplicates = <String>{};
      final seen = <String>{};
      for (final key in keys) {
        if (!seen.add(key)) duplicates.add(key);
      }

      expect(duplicates, isEmpty, reason: 'kunci ganda: $duplicates');
    });
  }

  test('kunci app_id.arb dan app_en.arb sama', () {
    Set<String> keysOf(String path) => RegExp(
      r'^\s{2}"([^"@][^"]*)":',
      multiLine: true,
    ).allMatches(File(path).readAsStringSync()).map((m) => m.group(1)!).toSet();

    final id = keysOf('lib/l10n/app_id.arb');
    final en = keysOf('lib/l10n/app_en.arb');

    expect(
      id.difference(en).toList()..sort(),
      isEmpty,
      reason: 'kunci hanya di app_id.arb',
    );
    expect(
      en.difference(id).toList()..sort(),
      isEmpty,
      reason: 'kunci hanya di app_en.arb',
    );
  });
}
