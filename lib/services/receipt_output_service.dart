import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/pos_transaction.dart';
import '../models/receipt.dart';
import 'esc_pos_builder.dart';
import 'settings_service.dart';

/// Membuat struk dari transaksi, lalu mencetak atau membagikannya sebagai PDF.
///
/// Kegagalan cetak tidak pernah melempar ke pemanggil penjualan: penjualan
/// sudah tersimpan sebelum struk dibuat.
class ReceiptOutputService {
  final SettingsService _settingsService;

  ReceiptOutputService({SettingsService? settingsService})
    : _settingsService = settingsService ?? SettingsService();

  /// Susun struk memakai header/footer, logo, QRIS, dan nama kasir dari
  /// pengaturan.
  Future<Receipt> buildReceipt(
    PosTransaction transaction, {
    double paid = 0,
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final settings = await _settingsService.loadSettings();
    final isCustomer = copy == ReceiptCopy.customer;
    final logoBytes = isCustomer
        ? await _readValidImage(settings.receiptLogoPath)
        : null;
    final qrisBytes = isCustomer && settings.showQrisOnReceipt
        ? await _readValidImage(settings.qrisImagePath)
        : null;
    // Header struk: teks bebas, lalu alamat, lalu telepon toko.
    final header = [
      settings.receiptHeader.trim(),
      settings.storeAddress.trim(),
      settings.storePhone.trim(),
    ].where((line) => line.isNotEmpty).join('\n');
    return Receipt.fromTransaction(
      transaction,
      storeName: settings.storeName.isEmpty ? 'BonInv' : settings.storeName,
      header: header,
      footer: settings.receiptFooter,
      logoBytes: logoBytes,
      qrisBytes: qrisBytes,
      cashierName: settings.cashierName,
      paid: paid,
      copy: copy,
    );
  }

  Future<Uint8List?> _readValidImage(String path) async {
    if (path.trim().isEmpty) return null;
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || img.decodeImage(bytes) == null) return null;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  Future<int> paperWidth() async {
    final settings = await _settingsService.loadSettings();
    return settings.paperWidthMm;
  }

  /// Baris teks struk untuk pratinjau.
  Future<List<String>> previewLines(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final receipt = await buildReceipt(transaction, copy: copy);
    return EscPosBuilder(paperWidthMm: await paperWidth()).buildLines(receipt);
  }

  /// Byte ESC/POS untuk printer thermal (dipakai driver Bluetooth/USB di luar
  /// layanan ini).
  Future<Uint8List> buildEscPos(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final receipt = await buildReceipt(transaction, copy: copy);
    return Uint8List.fromList(
      EscPosBuilder(paperWidthMm: await paperWidth()).buildBytes(receipt),
    );
  }

  Future<Uint8List> buildPdf(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final receipt = await buildReceipt(transaction, copy: copy);
    final width = await paperWidth();
    final builder = EscPosBuilder(paperWidthMm: width);
    final lines = builder.buildLines(receipt);
    final logo = _pdfImage(receipt.logoBytes);
    final qris = _pdfImage(receipt.qrisBytes);

    // Tinggi kertas mengikuti isi supaya logo dan QRIS tidak terpotong.
    final contentHeightMm =
        lines.length * 4.2 +
        16 +
        (logo != null ? 24 : 0) +
        (qris != null ? 44 : 0);
    final pageHeightMm = contentHeightMm < 120 ? 120.0 : contentHeightMm;

    final document = pw.Document();
    final lineStyle = pw.TextStyle(fontSize: 8, font: pw.Font.courier());
    final children = <pw.Widget>[];
    if (logo != null) {
      children.add(
        pw.Padding(
          padding: pw.EdgeInsets.only(bottom: 3 * PdfPageFormat.mm),
          child: pw.Center(
            child: pw.Image(
              logo,
              height: 18 * PdfPageFormat.mm,
              fit: pw.BoxFit.contain,
            ),
          ),
        ),
      );
    }
    for (var i = 0; i < lines.length; i++) {
      if (i == lines.length - 1 && qris != null) {
        children.add(
          pw.Padding(
            padding: pw.EdgeInsets.symmetric(vertical: 3 * PdfPageFormat.mm),
            child: pw.Center(
              child: pw.Image(
                qris,
                height: 36 * PdfPageFormat.mm,
                fit: pw.BoxFit.contain,
              ),
            ),
          ),
        );
      }
      children.add(pw.Text(lines[i], style: lineStyle));
    }

    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          width * PdfPageFormat.mm,
          pageHeightMm * PdfPageFormat.mm,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
    return document.save();
  }

  pw.MemoryImage? _pdfImage(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return null;
    if (img.decodeImage(bytes) == null) return null;
    try {
      return pw.MemoryImage(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Cetak lewat dialog cetak sistem (USB, jaringan, atau "Save as PDF").
  Future<void> printReceipt(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final bytes = await buildPdf(transaction, copy: copy);
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: '${_receiptLabel(copy)} ${transaction.receiptNumber}',
    );
  }

  /// Bagikan struk sebagai PDF, misalnya ke WhatsApp.
  Future<void> shareReceipt(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final bytes = await buildPdf(transaction, copy: copy);
    final directory = await getApplicationDocumentsDirectory();
    final suffix = copy == ReceiptCopy.barista ? '_barista' : '';
    final file = File('${directory.path}/struk${suffix}_${transaction.id}.pdf');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text: '${_receiptLabel(copy)} ${transaction.receiptNumber}',
      ),
    );
  }

  String _receiptLabel(ReceiptCopy copy) {
    return copy == ReceiptCopy.barista ? 'Tiket barista' : 'Struk';
  }
}
