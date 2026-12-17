import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Satu baris laporan kasir: judul bagian (value null) atau baris label/nilai.
class ShiftReportPdfLine {
  final String label;
  final String? value;
  final bool heading;
  final bool bold;

  const ShiftReportPdfLine(
    this.label, {
    this.value,
    this.heading = false,
    this.bold = false,
  });
}

/// Membuat PDF rekap satu shift untuk dicetak, dibagikan, atau diunduh.
class ShiftReportPdfService {
  static Future<Uint8List> buildShiftReportPdf({
    required String title,
    required String subtitle,
    required String storeName,
    required List<ShiftReportPdfLine> lines,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 11)),
                pw.Text(storeName, style: const pw.TextStyle(fontSize: 11)),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          for (final line in lines) ...[
            if (line.heading)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
                child: pw.Text(
                  line.label,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              )
            else
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        line.label,
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                    ),
                    pw.Text(
                      line.value ?? '',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: line.bold
                            ? pw.FontWeight.bold
                            : pw.FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
    return pdf.save();
  }
}
