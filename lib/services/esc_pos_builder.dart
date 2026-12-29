import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';

import '../models/receipt.dart';
import '../utils/currency_utils.dart';

/// Penyusun struk ESC/POS yang murni (tanpa I/O), supaya hasilnya bisa diuji.
///
/// Lebar kertas 58 mm = 32 karakter, 80 mm = 48 karakter.
class EscPosBuilder {
  final int paperWidthMm;

  const EscPosBuilder({this.paperWidthMm = 58});

  int get columns => paperWidthMm >= 80 ? 48 : 32;

  /// Baris teks struk. Dipakai juga oleh pratinjau dan PDF.
  List<String> buildLines(Receipt receipt) {
    return receipt.copy == ReceiptCopy.barista
        ? _buildBaristaLines(receipt)
        : _buildCustomerLines(receipt);
  }

  List<String> _buildCustomerLines(Receipt receipt) {
    final lines = <String>[];
    lines.add('=' * columns);
    _center(lines, receipt.storeName);
    for (final line in receipt.header.split('\n')) {
      _center(lines, line);
    }
    lines.add('-' * columns);
    lines.add(DateFormat('dd/MM/yyyy HH:mm').format(receipt.date));
    lines.add('No: ${receipt.number}');
    if (receipt.cashierName.isNotEmpty) {
      lines.add('Kasir: ${receipt.cashierName}');
    }
    if (receipt.statusLabel != null) {
      lines.add('*** ${receipt.statusLabel} ***');
      if (receipt.statusReason != null) {
        lines.add('Alasan: ${receipt.statusReason}');
      }
    }
    lines.add('-' * columns);

    for (final line in receipt.lines) {
      lines.add(_clip(line.name));
      for (final addOn in line.addOnNames) {
        lines.add(_clip('  + $addOn'));
      }
      _row(
        lines,
        '  ${line.quantity} x ${CurrencyUtils.formatRupiah(line.unitPrice)}',
        CurrencyUtils.formatRupiah(line.total),
      );
    }

    lines.add('-' * columns);
    _row(lines, 'Subtotal', CurrencyUtils.formatRupiah(receipt.subtotal));
    if (receipt.discount > 0) {
      _row(lines, 'Diskon', '-${CurrencyUtils.formatRupiah(receipt.discount)}');
    }
    if (receipt.tax > 0) {
      _row(lines, 'Pajak', CurrencyUtils.formatRupiah(receipt.tax));
    }
    _row(lines, 'TOTAL', CurrencyUtils.formatRupiah(receipt.total));
    _row(lines, 'Bayar', receipt.paymentMethod);
    if (receipt.paymentReference != null &&
        receipt.paymentReference!.isNotEmpty) {
      _row(lines, 'Ref', receipt.paymentReference!);
    }
    if (receipt.paid > 0) {
      _row(lines, 'Tunai', CurrencyUtils.formatRupiah(receipt.paid));
      _row(lines, 'Kembali', CurrencyUtils.formatRupiah(receipt.change));
    }
    lines.add('-' * columns);
    for (final line in receipt.footer.split('\n')) {
      _center(lines, line);
    }
    lines.add('=' * columns);
    return lines;
  }

  /// Tiket barista: nomor transaksi dan rincian barang saja, tanpa harga,
  /// pembayaran, logo, QRIS, header, atau footer pelanggan.
  List<String> _buildBaristaLines(Receipt receipt) {
    final lines = <String>[];
    lines.add('=' * columns);
    _center(lines, receipt.storeName);
    _center(lines, 'TIKET BARISTA');
    lines.add('-' * columns);
    lines.add(DateFormat('dd/MM/yyyy HH:mm').format(receipt.date));
    lines.add('No: ${receipt.number}');
    if (receipt.cashierName.isNotEmpty) {
      lines.add('Kasir: ${receipt.cashierName}');
    }
    if (receipt.statusLabel != null) {
      lines.add('*** ${receipt.statusLabel} ***');
      if (receipt.statusReason != null) {
        lines.add('Alasan: ${receipt.statusReason}');
      }
    }
    lines.add('-' * columns);

    for (final line in receipt.lines) {
      lines.add(_clip('${line.quantity}x ${line.name}'));
      for (final addOn in line.addOnNames) {
        lines.add(_clip('   + $addOn'));
      }
    }

    lines.add('-' * columns);
    lines.add('=' * columns);
    return lines;
  }

  void _center(List<String> lines, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (clean.length >= columns) {
      lines.add(clean.substring(0, columns));
      return;
    }
    final pad = (columns - clean.length) ~/ 2;
    lines.add('${' ' * pad}$clean');
  }

  void _row(List<String> lines, String left, String right) {
    final rightText = right.length > columns ~/ 2
        ? right.substring(0, columns ~/ 2)
        : right;
    final maxLeft = columns - rightText.length - 1;
    final leftText = left.length > maxLeft
        ? left.substring(0, maxLeft < 0 ? 0 : maxLeft)
        : left;
    lines.add(
      '$leftText${' ' * (columns - leftText.length - rightText.length)}$rightText',
    );
  }

  String _clip(String text) {
    if (text.length <= columns) return text;
    return text.substring(0, columns);
  }

  /// Byte ESC/POS untuk printer thermal.
  ///
  /// Perintah yang dipakai hanya yang umum didukung printer 58/80 mm: init,
  /// rata tengah, huruf tebal, gambar raster, potong kertas.
  List<int> buildBytes(Receipt receipt) {
    final bytes = <int>[];
    bytes.addAll([0x1B, 0x40]); // ESC @ (init)
    bytes.addAll([0x1B, 0x61, 0x01]); // rata tengah

    final isCustomer = receipt.copy == ReceiptCopy.customer;
    final logo = isCustomer
        ? _rasterize(receipt.logoBytes, maxHeight: 160)
        : null;
    if (logo != null) {
      bytes.addAll(logo);
      bytes.addAll([0x0A]);
    }

    final lines = buildLines(receipt);
    final qris = isCustomer
        ? _rasterize(receipt.qrisBytes, maxHeight: 384)
        : null;
    for (var i = 0; i < lines.length; i++) {
      // QRIS diletakkan setelah footer, sebelum garis penutup struk.
      if (i == lines.length - 1 && qris != null) {
        bytes.addAll(qris);
        bytes.addAll([0x0A]);
      }
      final line = lines[i];
      // Judul toko, tiket barista, dan total dicetak tebal.
      final bold =
          line == receipt.storeName ||
          line.trim() == 'TIKET BARISTA' ||
          line.trimLeft().startsWith('TOTAL');
      if (bold) bytes.addAll([0x1B, 0x45, 0x01]);
      bytes.addAll(_encode(line));
      bytes.addAll([0x0A]);
      if (bold) bytes.addAll([0x1B, 0x45, 0x00]);
    }

    bytes.addAll([0x0A, 0x0A]);
    bytes.addAll([0x1D, 0x56, 0x42, 0x00]); // potong kertas
    return bytes;
  }

  /// Ubah gambar menjadi perintah raster ESC/POS (GS v 0) hitam-putih.
  ///
  /// Mengembalikan null bila byte bukan gambar yang bisa dibaca.
  List<int>? _rasterize(
    Uint8List? source, {
    required int maxHeight,
    int threshold = 160,
  }) {
    if (source == null || source.isEmpty) return null;
    try {
      final decoded = img.decodeImage(source);
      if (decoded == null) return null;
      var image = img.bakeOrientation(decoded);

      // Latar transparan dianggap putih, bukan hitam.
      if (image.hasAlpha) {
        final flattened = img.Image(width: image.width, height: image.height);
        for (final pixel in image) {
          final alpha = pixel.aNormalized.toDouble();
          final blended = (pixel.luminance * alpha + 255 * (1 - alpha))
              .round()
              .clamp(0, 255);
          flattened.setPixelRgb(pixel.x, pixel.y, blended, blended, blended);
        }
        image = flattened;
      }

      final maxWidth = columns * 12; // 58 mm = 384 dots, 80 mm = 576 dots.
      // Jangan perbesar gambar kecil; hanya perkecil bila melebihi kertas.
      final scale = math.min(
        1.0,
        math.min(maxWidth / image.width, maxHeight / image.height),
      );
      final targetWidth = math.max(1, (image.width * scale).round());
      final targetHeight = math.max(1, (image.height * scale).round());
      final sized = scale == 1.0
          ? image
          : img.copyResize(
              image,
              width: targetWidth,
              height: targetHeight,
              interpolation: img.Interpolation.average,
            );

      final bytesPerRow = (sized.width + 7) ~/ 8;
      final data = Uint8List(bytesPerRow * sized.height);
      for (var y = 0; y < sized.height; y++) {
        final rowStart = y * bytesPerRow;
        for (var x = 0; x < sized.width; x++) {
          if (sized.getPixel(x, y).luminance < threshold) {
            final index = rowStart + (x >> 3);
            data[index] = data[index] | (0x80 >> (x & 7));
          }
        }
      }

      return [
        0x1D, 0x76, 0x30, 0x00, // GS v 0, normal density
        bytesPerRow & 0xFF,
        (bytesPerRow >> 8) & 0xFF,
        sized.height & 0xFF,
        (sized.height >> 8) & 0xFF,
        ...data,
      ];
    } catch (_) {
      return null;
    }
  }

  /// Teks biasa jadi byte ASCII; karakter di luar ASCII diganti '?'.
  List<int> _encode(String text) => text.codeUnits
      .map((code) => code >= 32 && code <= 255 ? code : 0x3F)
      .toList();
}
