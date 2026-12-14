import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ikon peluncur mudah rusak tanpa ketahuan: generator bisa memakai gambar
/// lama, dan ikon adaptive bisa kembali menjadi kotak penuh yang terpotong
/// bentuk peluncur. Tes ini memeriksa berkas dan konfigurasi yang seharusnya.
///
/// Ukuran dan tipe warna dibaca langsung dari header PNG, jadi tidak butuh
/// paket gambar tambahan.
({int width, int height, int colorType}) readPngHeader(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(
    bytes.length > 26,
    isTrue,
    reason: '$path terlalu pendek untuk PNG',
  );
  final signature = bytes.sublist(0, 8);
  expect(
    signature,
    [137, 80, 78, 71, 13, 10, 26, 10],
    reason: '$path bukan berkas PNG',
  );
  int intAt(int offset) =>
      (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];
  return (
    width: intAt(16),
    height: intAt(20),
    colorType: bytes[25],
  );
}

void main() {
  const densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];

  test('source icons are 1024 and the adaptive foreground has alpha', () {
    final flat = readPngHeader('assets/icon/app_icon.png');
    expect(flat.width, 1024);
    expect(flat.height, 1024);

    final foreground = readPngHeader('assets/icon/app_icon_foreground.png');
    expect(foreground.width, 1024);
    expect(foreground.height, 1024);
    // 6 = RGBA. Foreground transparan, bukan kotak penuh.
    expect(foreground.colorType, 6);

    final mono = readPngHeader('assets/icon/app_icon_monochrome.png');
    expect(mono.width, 1024);
    expect(mono.colorType, 6);

    // Foreground tidak boleh sama persis dengan ikon datar.
    final flatBytes = File('assets/icon/app_icon.png').readAsBytesSync();
    final foregroundBytes = File(
      'assets/icon/app_icon_foreground.png',
    ).readAsBytesSync();
    expect(foregroundBytes, isNot(equals(flatBytes)));
  });

  test('Android adaptive icon lists background, foreground and monochrome', () {
    final xml = File(
      'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
    ).readAsStringSync();
    expect(xml, contains('@color/ic_launcher_background'));
    expect(xml, contains('@drawable/ic_launcher_foreground'));
    expect(xml, contains('@drawable/ic_launcher_monochrome'));

    final colors = File(
      'android/app/src/main/res/values/colors.xml',
    ).readAsStringSync();
    expect(colors.toLowerCase(), contains('#014d2f'));

    // Nama di peluncur Android, bukan nama paket bawaan.
    final strings = File(
      'android/app/src/main/res/values/strings.xml',
    ).readAsStringSync();
    expect(strings, contains('<string name="app_name">BonInv</string>'));

    for (final density in densities) {
      expect(
        File(
          'android/app/src/main/res/drawable-$density/ic_launcher_foreground.png',
        ).existsSync(),
        isTrue,
        reason: 'foreground $density hilang',
      );
      expect(
        File(
          'android/app/src/main/res/drawable-$density/ic_launcher_monochrome.png',
        ).existsSync(),
        isTrue,
        reason: 'monokrom $density hilang',
      );
      expect(
        File(
          'android/app/src/main/res/mipmap-$density/ic_launcher.png',
        ).existsSync(),
        isTrue,
        reason: 'ikon lama $density hilang',
      );
    }
  });

  test('every platform has a launcher icon', () {
    final paths = [
      'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
      'windows/runner/resources/app_icon.ico',
      'macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png',
      'web/icons/Icon-192.png',
      'web/icons/Icon-512.png',
      'web/icons/Icon-maskable-192.png',
      'web/icons/Icon-maskable-512.png',
      'web/favicon.png',
      'linux/runner/resources/app_icon.png',
    ];
    for (final path in paths) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: '$path tidak ada');
      expect(
        file.lengthSync(),
        greaterThan(200),
        reason: '$path kosong atau rusak',
      );
    }
  });

  test('web manifest uses the brand colour and maskable icons', () {
    final manifest = File('web/manifest.json').readAsStringSync();
    expect(manifest, contains('"#014D2F"'));
    expect(manifest, contains('Icon-maskable-512.png'));
  });
}
