import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:inventory/models/product.dart';
import 'package:inventory/services/product_photo_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('boninv_product_photo');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  Future<String> writeSourceImage(int width, int height) async {
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(30, 120, 60));
    final path = '${tempDir.path}/source.png';
    await File(path).writeAsBytes(img.encodePng(image));
    return path;
  }

  test('photos are shrunk to 800px and stored as jpeg', () async {
    final source = await writeSourceImage(1600, 1200);
    final saved = await ProductPhotoService(
      pickFile: () async => source,
      documentsDirectory: () async => tempDir,
    ).pickAndStore('product-1');

    expect(saved, isNotNull);
    expect(saved, endsWith('product-1.jpg'));
    expect(ProductPhotoService.exists(saved), isTrue);

    final stored = img.decodeImage(File(saved!).readAsBytesSync())!;
    expect(stored.width, 800);
    expect(stored.height, 600);
    // Hasil simpan tetap kecil, bukan berkas asli beberapa MB.
    expect(File(saved).lengthSync(), lessThan(200 * 1024));
  });

  test('cancelling the picker keeps the product unchanged', () async {
    final saved = await ProductPhotoService(
      pickFile: () async => null,
      documentsDirectory: () async => tempDir,
    ).pickAndStore('product-2');

    expect(saved, isNull);
    expect(
      Directory('${tempDir.path}/product_photos').existsSync(),
      isFalse,
    );
  });

  test('old photo can be deleted and a missing file is ignored', () async {
    final source = await writeSourceImage(200, 200);
    final service = ProductPhotoService(
      pickFile: () async => source,
      documentsDirectory: () async => tempDir,
    );
    final saved = await service.pickAndStore('product-3');

    await service.delete(saved);
    expect(ProductPhotoService.exists(saved), isFalse);

    // Tidak melempar walaupun berkas sudah tidak ada.
    await service.delete(saved);
    await service.delete(null);
    expect(ProductPhotoService.exists(''), isFalse);
  });

  test('a broken image is reported, not stored', () async {
    final path = '${tempDir.path}/broken.jpg';
    await File(path).writeAsString('bukan gambar');
    final service = ProductPhotoService(
      pickFile: () async => path,
      documentsDirectory: () async => tempDir,
    );

    await expectLater(
      service.pickAndStore('product-4'),
      throwsA(isA<ProductPhotoException>()),
    );
    expect(
      File('${tempDir.path}/product_photos/product-4.jpg').existsSync(),
      isFalse,
    );
  });

  test('photoPath survives the product map', () {
    final product = Product(
      id: 'p1',
      name: 'Kopi Susu',
      description: 'Es',
      sellingPrice: 20000,
      components: const [],
      dateCreated: DateTime(2026, 12, 15),
      category: 'Minuman',
      photoPath: '/data/products/p1.jpg',
    );

    final map = product.toMap();
    expect(map['photoPath'], '/data/products/p1.jpg');

    final restored = Product.fromMap(map);
    expect(restored.photoPath, '/data/products/p1.jpg');

    // Produk lama tanpa kolom foto tetap terbaca.
    final legacy = Product.fromMap({...map}..remove('photoPath'));
    expect(legacy.photoPath, '');
  });
}
