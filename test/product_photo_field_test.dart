import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/services/product_photo_service.dart';
import 'package:inventory/widgets/product/product_photo_field.dart';

/// Layanan palsu: tidak menyentuh galeri atau disk. Perilaku simpan/hapus yang
/// sebenarnya diuji di `product_photo_test.dart`.
class _FakePhotoService extends ProductPhotoService {
  _FakePhotoService({required this.savedPath, required this.existingFile});

  final String savedPath;
  final String existingFile;
  int pickCalls = 0;
  final List<String?> deleted = [];

  @override
  Future<String?> pickAndStore(String productId) async {
    pickCalls++;
    return savedPath;
  }

  @override
  Future<void> delete(String? path) async {
    deleted.add(path);
  }
}

void main() {
  late Directory tempDir;
  late String photoFile;
  late _FakePhotoService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('boninv_photo_field');
    final image = img.Image(width: 400, height: 300);
    img.fill(image, color: img.ColorRgb8(40, 90, 150));
    photoFile = '${tempDir.path}/product-1.jpg';
    await File(photoFile).writeAsBytes(img.encodeJpg(image));
    service = _FakePhotoService(savedPath: photoFile, existingFile: photoFile);
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  testWidgets('picking a photo previews it, removing clears it', (
    tester,
  ) async {
    var path = '';
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => ProductPhotoField(
            productId: 'product-1',
            photoPath: path,
            service: service,
            onChanged: (value) => setState(() => path = value),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('product-photo-preview')), findsNothing);
    expect(find.byKey(const Key('product-photo-remove')), findsNothing);

    await tester.tap(find.byKey(const Key('product-photo-pick')));
    await tester.pumpAndSettle();

    expect(service.pickCalls, 1);
    expect(path, photoFile);
    expect(find.byKey(const Key('product-photo-preview')), findsOneWidget);
    expect(find.byKey(const Key('product-photo-remove')), findsOneWidget);

    await tester.tap(find.byKey(const Key('product-photo-remove')));
    await tester.pumpAndSettle();

    expect(service.deleted, [photoFile]);
    expect(path, isEmpty);
    expect(find.byKey(const Key('product-photo-preview')), findsNothing);
  });
}
