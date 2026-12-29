import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/receipt.dart';
import 'package:inventory/services/esc_pos_builder.dart';
import 'package:inventory/services/receipt_output_service.dart';
import 'package:inventory/services/settings_service.dart';

Uint8List _png({int width = 40, int height = 20, int gray = 0}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(gray, gray, gray));
  return img.encodePng(image);
}

int _indexOfBytes(List<int> haystack, List<int> needle, {int start = 0}) {
  for (var i = start; i <= haystack.length - needle.length; i++) {
    var match = true;
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) {
        match = false;
        break;
      }
    }
    if (match) return i;
  }
  return -1;
}

int _countRasterCommands(List<int> bytes) {
  const command = [0x1D, 0x76, 0x30, 0x00];
  var count = 0;
  var start = 0;
  while (true) {
    final index = _indexOfBytes(bytes, command, start: start);
    if (index < 0) return count;
    count++;
    start = index + command.length;
  }
}

List<int> _rasterData(List<int> bytes, int commandIndex) {
  final bytesPerRow = bytes[commandIndex + 4] | (bytes[commandIndex + 5] << 8);
  final height = bytes[commandIndex + 6] | (bytes[commandIndex + 7] << 8);
  final dataStart = commandIndex + 8;
  return bytes.sublist(dataStart, dataStart + bytesPerRow * height);
}

PosTransaction _sale() => PosTransaction(
  id: 'sale-1',
  items: [
    PosTransactionItem(
      productId: 'kopi',
      productName: 'Kopi Susu',
      quantity: 2,
      unitPrice: 20000,
      totalItemPrice: 40000,
    ),
  ],
  subtotal: 40000,
  tax: 0,
  discount: 5000,
  total: 35000,
  paymentMethod: PaymentMethod.cash,
  transactionDate: DateTime(2026, 12, 15, 9, 30),
  status: TransactionStatus.completed,
);

class _StubSettingsService extends SettingsService {
  final AppSettings settings;

  _StubSettingsService(this.settings);

  @override
  Future<AppSettings> loadSettings() async => settings;
}

void main() {
  group('EscPosBuilder images', () {
    test('prints logo as raster before the receipt text', () {
      final receipt = Receipt.fromTransaction(
        _sale(),
        storeName: 'Kopi Senja',
        logoBytes: _png(width: 100, height: 50),
      );

      final bytes = const EscPosBuilder(paperWidthMm: 58).buildBytes(receipt);
      const raster = [0x1D, 0x76, 0x30, 0x00];
      final rasterIndex = _indexOfBytes(bytes, raster);

      expect(rasterIndex, greaterThanOrEqualTo(2));
      final textStart = _indexOfBytes(bytes, 'Kopi Senja'.codeUnits);
      expect(rasterIndex, lessThan(textStart));

      final bytesPerRow =
          bytes[rasterIndex + 4] | (bytes[rasterIndex + 5] << 8);
      final height = bytes[rasterIndex + 6] | (bytes[rasterIndex + 7] << 8);
      expect(bytesPerRow, greaterThan(0));
      expect(bytesPerRow * 8, lessThanOrEqualTo(384));
      expect(height, greaterThan(0));

      final data = _rasterData(bytes, rasterIndex);
      expect(data.any((byte) => byte != 0), isTrue);
    });

    test('prints QRIS after footer text and before the closing line', () {
      final receipt = Receipt.fromTransaction(
        _sale(),
        storeName: 'Kopi Senja',
        footer: 'Terima kasih',
        qrisBytes: _png(width: 80, height: 80),
      );

      final builder = const EscPosBuilder(paperWidthMm: 58);
      final bytes = builder.buildBytes(receipt);
      final rasterIndex = _indexOfBytes(bytes, const [0x1D, 0x76, 0x30, 0x00]);

      expect(rasterIndex, greaterThan(0));
      final footerIndex = _indexOfBytes(bytes, 'Terima kasih'.codeUnits);
      expect(footerIndex, greaterThan(0));
      expect(rasterIndex, greaterThan(footerIndex));

      final closingLine = _indexOfBytes(
        bytes,
        ('=' * 32).codeUnits,
        start: footerIndex,
      );
      expect(closingLine, greaterThan(rasterIndex));
      expect(_countRasterCommands(bytes), 1);
    });

    test('transparent logo pixels print white, not as a black block', () {
      final transparent = img.Image(width: 16, height: 16, numChannels: 4);
      img.fill(transparent, color: img.ColorRgba8(0, 0, 0, 0));
      final receipt = Receipt.fromTransaction(
        _sale(),
        storeName: 'Kopi Senja',
        logoBytes: img.encodePng(transparent),
      );

      final bytes = const EscPosBuilder().buildBytes(receipt);
      final rasterIndex = _indexOfBytes(bytes, const [0x1D, 0x76, 0x30, 0x00]);
      expect(rasterIndex, greaterThanOrEqualTo(0));
      expect(_rasterData(bytes, rasterIndex).any((byte) => byte != 0), isFalse);
    });

    test('ignores corrupt image bytes and still prints the receipt', () {
      final receipt = Receipt.fromTransaction(
        _sale(),
        storeName: 'Kopi Senja',
        logoBytes: Uint8List.fromList([1, 2, 3, 4]),
        qrisBytes: Uint8List.fromList([5, 6, 7]),
      );

      final bytes = const EscPosBuilder().buildBytes(receipt);

      expect(_countRasterCommands(bytes), 0);
      expect(_indexOfBytes(bytes, 'Kopi Senja'.codeUnits), greaterThan(0));
      expect(bytes.sublist(bytes.length - 4), [0x1D, 0x56, 0x42, 0x00]);
    });
  });

  group('ReceiptOutputService customization', () {
    late Directory tempDir;
    late File logoFile;
    late File qrisFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('boninv_receipt_out_');
      logoFile = File('${tempDir.path}/logo.png');
      qrisFile = File('${tempDir.path}/qris.png');
      await logoFile.writeAsBytes(_png(width: 100, height: 50));
      await qrisFile.writeAsBytes(_png(width: 80, height: 80));
    });

    tearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    AppSettings settings({bool showQris = true}) => AppSettings(
      storeName: 'Kopi Senja',
      receiptHeader: 'Jl. Merdeka 1',
      receiptFooter: 'Terima kasih',
      cashierName: 'Sari',
      paperWidthMm: 58,
      receiptLogoPath: logoFile.path,
      qrisImagePath: qrisFile.path,
      showQrisOnReceipt: showQris,
    );

    test('buildReceipt loads header, footer, logo and enabled QRIS', () async {
      final service = ReceiptOutputService(
        settingsService: _StubSettingsService(settings()),
      );

      final receipt = await service.buildReceipt(_sale());

      expect(receipt.storeName, 'Kopi Senja');
      expect(receipt.header, 'Jl. Merdeka 1');
      expect(receipt.footer, 'Terima kasih');
      expect(receipt.cashierName, 'Sari');
      expect(receipt.logoBytes, await logoFile.readAsBytes());
      expect(receipt.qrisBytes, await qrisFile.readAsBytes());
    });

    test('QRIS image is omitted from receipt when toggle is off', () async {
      final service = ReceiptOutputService(
        settingsService: _StubSettingsService(settings(showQris: false)),
      );

      final receipt = await service.buildReceipt(_sale());

      expect(receipt.logoBytes, isNotNull);
      expect(receipt.qrisBytes, isNull);
    });

    test(
      'ESC/POS includes both bitmaps, or only the logo when QRIS is off',
      () async {
        final on = ReceiptOutputService(
          settingsService: _StubSettingsService(settings()),
        );
        final off = ReceiptOutputService(
          settingsService: _StubSettingsService(settings(showQris: false)),
        );

        expect(_countRasterCommands(await on.buildEscPos(_sale())), 2);
        expect(_countRasterCommands(await off.buildEscPos(_sale())), 1);
      },
    );

    test('PDF contains embedded logo and QRIS images', () async {
      final on = ReceiptOutputService(
        settingsService: _StubSettingsService(settings()),
      );
      final off = ReceiptOutputService(
        settingsService: _StubSettingsService(settings(showQris: false)),
      );

      final pdfOn = await on.buildPdf(_sale());
      final pdfOff = await off.buildPdf(_sale());

      expect(String.fromCharCodes(pdfOn.take(5)), '%PDF-');
      String text(List<int> bytes) =>
          String.fromCharCodes(bytes.map((b) => b < 256 ? b : 63));
      // Paket pdf menanam satu objek gambar plus satu SMask per gambar.
      int images(List<int> bytes) =>
          RegExp(r'/SMask\b').allMatches(text(bytes)).length;

      expect(images(pdfOn), 2);
      expect(images(pdfOff), 1);
    });

    test('barista ticket omits logo and QRIS bitmaps', () async {
      final service = ReceiptOutputService(
        settingsService: _StubSettingsService(settings(showQris: true)),
      );

      final receipt = await service.buildReceipt(
        _sale(),
        copy: ReceiptCopy.barista,
      );
      expect(receipt.copy, ReceiptCopy.barista);
      expect(receipt.logoBytes, isNull);
      expect(receipt.qrisBytes, isNull);

      expect(
        _countRasterCommands(
          await service.buildEscPos(_sale(), copy: ReceiptCopy.barista),
        ),
        0,
      );
      expect(
        _countRasterCommands(
          await service.buildEscPos(_sale(), copy: ReceiptCopy.customer),
        ),
        2,
      );

      final pdf = await service.buildPdf(_sale(), copy: ReceiptCopy.barista);
      String text(List<int> bytes) =>
          String.fromCharCodes(bytes.map((b) => b < 256 ? b : 63));
      expect(RegExp(r'/SMask\b').allMatches(text(pdf)).length, 0);
    });

    test('missing image files are ignored without failing output', () async {
      final service = ReceiptOutputService(
        settingsService: _StubSettingsService(
          settings().copyWith(
            receiptLogoPath: '${tempDir.path}/missing-logo.png',
            qrisImagePath: '${tempDir.path}/missing-qris.png',
          ),
        ),
      );

      final receipt = await service.buildReceipt(_sale());
      expect(receipt.logoBytes, isNull);
      expect(receipt.qrisBytes, isNull);
      expect(_countRasterCommands(await service.buildEscPos(_sale())), 0);

      final pdf = await service.buildPdf(_sale());
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    });
  });
}
