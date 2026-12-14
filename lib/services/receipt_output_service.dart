import 'dart:io';
import 'dart:typed_data';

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

  /// Susun struk memakai header/footer dan nama kasir dari pengaturan.
  Future<Receipt> buildReceipt(
    PosTransaction transaction, {
    double paid = 0,
  }) async {
    final settings = await _settingsService.loadSettings();
    return Receipt.fromTransaction(
      transaction,
      storeName: settings.storeName.isEmpty ? 'BonInv' : settings.storeName,
      header: settings.receiptHeader,
      footer: settings.receiptFooter,
      cashierName: settings.cashierName,
      paid: paid,
    );
  }

  Future<int> paperWidth() async {
    final settings = await _settingsService.loadSettings();
    return settings.paperWidthMm;
  }

  /// Baris teks struk untuk pratinjau.
  Future<List<String>> previewLines(PosTransaction transaction) async {
    final receipt = await buildReceipt(transaction);
    return EscPosBuilder(paperWidthMm: await paperWidth()).buildLines(receipt);
  }

  /// Byte ESC/POS untuk printer thermal (dipakai driver Bluetooth/USB di luar
  /// layanan ini).
  Future<Uint8List> buildEscPos(PosTransaction transaction) async {
    final receipt = await buildReceipt(transaction);
    return Uint8List.fromList(
      EscPosBuilder(paperWidthMm: await paperWidth()).buildBytes(receipt),
    );
  }

  Future<Uint8List> buildPdf(PosTransaction transaction) async {
    final receipt = await buildReceipt(transaction);
    final width = await paperWidth();
    final builder = EscPosBuilder(paperWidthMm: width);
    final lines = builder.buildLines(receipt);

    final document = pw.Document();
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          width * PdfPageFormat.mm,
          180 * PdfPageFormat.mm,
          marginAll: 4 * PdfPageFormat.mm,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              pw.Text(
                line,
                style: pw.TextStyle(
                  fontSize: 8,
                  font: pw.Font.courier(),
                ),
              ),
          ],
        ),
      ),
    );
    return document.save();
  }

  /// Cetak lewat dialog cetak sistem (USB, jaringan, atau "Save as PDF").
  Future<void> printReceipt(PosTransaction transaction) async {
    final bytes = await buildPdf(transaction);
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'Struk ${transaction.id}',
    );
  }

  /// Bagikan struk sebagai PDF, misalnya ke WhatsApp.
  Future<void> shareReceipt(PosTransaction transaction) async {
    final bytes = await buildPdf(transaction);
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/struk_${transaction.id}.pdf');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        text: 'Struk ${transaction.id}',
      ),
    );
  }
}
