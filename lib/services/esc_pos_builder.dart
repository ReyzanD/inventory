import '../models/receipt.dart';
import '../utils/currency_utils.dart';
import 'package:intl/intl.dart';

/// Penyusun struk ESC/POS yang murni (tanpa I/O), supaya hasilnya bisa diuji.
///
/// Lebar kertas 58 mm = 32 karakter, 80 mm = 48 karakter.
class EscPosBuilder {
  final int paperWidthMm;

  const EscPosBuilder({this.paperWidthMm = 58});

  int get columns => paperWidthMm >= 80 ? 48 : 32;

  /// Baris teks struk. Dipakai juga oleh pratinjau dan PDF.
  List<String> buildLines(Receipt receipt) {
    final lines = <String>[];
    void center(String text) {
      final clean = text.trim();
      if (clean.isEmpty) return;
      if (clean.length >= columns) {
        lines.add(clean.substring(0, columns));
        return;
      }
      final pad = (columns - clean.length) ~/ 2;
      lines.add('${' ' * pad}$clean');
    }

    void row(String left, String right) {
      final rightText = right.length > columns ~/ 2
          ? right.substring(0, columns ~/ 2)
          : right;
      final maxLeft = columns - rightText.length - 1;
      final leftText = left.length > maxLeft
          ? left.substring(0, maxLeft < 0 ? 0 : maxLeft)
          : left;
      lines.add('$leftText${' ' * (columns - leftText.length - rightText.length)}$rightText');
    }

    lines.add('=' * columns);
    center(receipt.storeName);
    for (final line in receipt.header.split('\n')) {
      center(line);
    }
    lines.add('-' * columns);
    lines.add(
      DateFormat('dd/MM/yyyy HH:mm').format(receipt.date),
    );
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
      row(
        '  ${line.quantity} x ${CurrencyUtils.formatRupiah(line.unitPrice)}',
        CurrencyUtils.formatRupiah(line.total),
      );
    }

    lines.add('-' * columns);
    row('Subtotal', CurrencyUtils.formatRupiah(receipt.subtotal));
    if (receipt.discount > 0) {
      row('Diskon', '-${CurrencyUtils.formatRupiah(receipt.discount)}');
    }
    if (receipt.tax > 0) {
      row('Pajak', CurrencyUtils.formatRupiah(receipt.tax));
    }
    row('TOTAL', CurrencyUtils.formatRupiah(receipt.total));
    row('Bayar', receipt.paymentMethod);
    if (receipt.paymentReference != null &&
        receipt.paymentReference!.isNotEmpty) {
      row('Ref', receipt.paymentReference!);
    }
    if (receipt.paid > 0) {
      row('Tunai', CurrencyUtils.formatRupiah(receipt.paid));
      row('Kembali', CurrencyUtils.formatRupiah(receipt.change));
    }
    lines.add('-' * columns);
    for (final line in receipt.footer.split('\n')) {
      center(line);
    }
    lines.add('=' * columns);
    return lines;
  }

  String _clip(String text) {
    if (text.length <= columns) return text;
    return text.substring(0, columns);
  }

  /// Byte ESC/POS untuk printer thermal.
  ///
  /// Perintah yang dipakai hanya yang umum didukung printer 58/80 mm: init,
  /// rata tengah, huruf tebal, potong kertas.
  List<int> buildBytes(Receipt receipt) {
    final bytes = <int>[];
    bytes.addAll([0x1B, 0x40]); // ESC @ (init)
    bytes.addAll([0x1B, 0x61, 0x01]); // rata tengah

    final lines = buildLines(receipt);
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      // Judul toko dan total dicetak tebal.
      final bold =
          line == receipt.storeName || line.trimLeft().startsWith('TOTAL');
      if (bold) bytes.addAll([0x1B, 0x45, 0x01]);
      bytes.addAll(_encode(line));
      bytes.addAll([0x0A]);
      if (bold) bytes.addAll([0x1B, 0x45, 0x00]);
    }

    bytes.addAll([0x0A, 0x0A]);
    bytes.addAll([0x1D, 0x56, 0x42, 0x00]); // potong kertas
    return bytes;
  }

  /// Teks biasa jadi byte ASCII; karakter di luar ASCII diganti '?'.
  List<int> _encode(String text) => text
      .codeUnits
      .map((code) => code >= 32 && code <= 255 ? code : 0x3F)
      .toList();
}
