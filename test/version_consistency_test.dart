import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Versi aplikasi hanya boleh punya satu sumber: `pubspec.yaml`.
/// README harus menyebut versi yang sama supaya tidak menyesatkan.
void main() {
  test('versi di README sama dengan pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml harus punya baris version');

    final version = match!.group(1)!;
    final build = match.group(2)!;
    final readme = File('README.md').readAsStringSync();

    expect(
      readme.contains('version: $version+$build'),
      isTrue,
      reason: 'README harus menyebut version: $version+$build',
    );
  });
}
