import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:inventory/services/receipt_image_service.dart';

Uint8List _png() {
  final image = img.Image(width: 8, height: 8);
  img.fill(image, color: img.ColorRgb8(20, 120, 60));
  return img.encodePng(image);
}

void main() {
  late Directory tempDir;
  late Directory docsDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('boninv_receipt_img_');
    docsDir = Directory('${tempDir.path}/documents');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('copies a picked logo into the documents directory', () async {
    final source = File('${tempDir.path}/logo.png');
    await source.writeAsBytes(_png());
    final service = ReceiptImageService(
      pickFile: () async => source.path,
      documentsDirectory: () async => docsDir,
    );

    final stored = await service.pickLogo();

    expect(stored, isNotNull);
    expect(stored, endsWith('receipt_logo.png'));
    expect(await File(stored!).exists(), isTrue);
    expect(await File(stored).readAsBytes(), await source.readAsBytes());
  });

  test('copies a picked QRIS image and returns null when cancelled', () async {
    final source = File('${tempDir.path}/qris.jpg');
    await source.writeAsBytes(_png());
    final service = ReceiptImageService(
      pickFile: () async => source.path,
      documentsDirectory: () async => docsDir,
    );

    expect(await service.pickQris(), endsWith('qris_logo.jpg'));
    expect(
      await ReceiptImageService(
        pickFile: () async => null,
        documentsDirectory: () async => docsDir,
      ).pickQris(),
      isNull,
    );
  });

  test('rejects files that are not images', () async {
    final source = File('${tempDir.path}/notes.txt');
    await source.writeAsString('bukan gambar');
    final service = ReceiptImageService(
      pickFile: () async => source.path,
      documentsDirectory: () async => docsDir,
    );

    await expectLater(
      service.pickLogo(),
      throwsA(isA<ReceiptImageException>()),
    );
  });
}
