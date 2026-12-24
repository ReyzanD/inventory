import 'dart:io';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/pos_transaction.dart';
import '../services/logging_service.dart';

class PosExportService {
  /// Export POS transactions to CSV format
  Future<String> exportTransactionsToCsv(
    List<PosTransaction> transactions,
  ) async {
    final csv = const ListToCsvConverter().convert([
      // Header row
      [
        'Transaction ID',
        'Date',
        'Product ID',
        'Product Name',
        'Quantity',
        'Unit Price',
        'Item Total',
        'Subtotal',
        'Tax',
        'Discount',
        'Total',
        // Kolom tambahan; file lama tanpa kolom ini tetap bisa diimpor.
        'Payment Method',
        'Variant ID',
        'Variant Name',
        'Add-on IDs',
        'Add-on Names',
        'Unit COGS',
        'Order Number',
      ],
      // Data rows - flatten transactions with items
      ...transactions.expand(
        (transaction) => transaction.items.map(
          (item) => [
            transaction.id,
            transaction.transactionDate.millisecondsSinceEpoch,
            item.productId,
            item.productName,
            item.quantity,
            item.unitPrice,
            item.totalItemPrice,
            transaction.subtotal,
            transaction.tax,
            transaction.discount,
            transaction.total,
            transaction.paymentMethod.name,
            item.variantId ?? '',
            item.variantName ?? '',
            item.addOnIds.isEmpty ? '' : jsonEncode(item.addOnIds),
            item.addOnNames.isEmpty ? '' : jsonEncode(item.addOnNames),
            item.unitCogs ?? '',
            transaction.orderNumber ?? '',
          ],
        ),
      ),
    ]);
    return csv;
  }

  /// Export POS transactions to JSON format
  Future<String> exportTransactionsToJson(
    List<PosTransaction> transactions,
  ) async {
    final jsonList = transactions
        .map(
          (t) => {
            'id': t.id,
            'orderNumber': t.orderNumber,
            'date': t.transactionDate.millisecondsSinceEpoch,
            'subtotal': t.subtotal,
            'tax': t.tax,
            'discount': t.discount,
            'total': t.total,
            'paymentMethod': t.paymentMethod.name,
            'items': t.items
                .map(
                  (item) => {
                    'productId': item.productId,
                    'productName': item.productName,
                    'quantity': item.quantity,
                    'unitPrice': item.unitPrice,
                    'totalItemPrice': item.totalItemPrice,
                    'variantId': item.variantId,
                    'variantName': item.variantName,
                    'addOnIds': item.addOnIds,
                    'addOnNames': item.addOnNames,
                    'unitCogs': item.unitCogs,
                  },
                )
                .toList(),
          },
        )
        .toList();
    return jsonEncode(jsonList);
  }

  /// Save export file and return file path
  Future<File> saveExportFile(
    String content,
    String filename, {
    bool isJson = false,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$filename');
      await file.writeAsString(content);
      LoggingService.info('Export file saved: ${file.path}');
      return file;
    } catch (e) {
      LoggingService.severe('Error saving export file: $e');
      rethrow;
    }
  }

  /// Simpan file biner (mis. PDF laporan) di folder dokumen aplikasi.
  Future<File> saveExportBytes(List<int> bytes, String filename) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    LoggingService.info('Export file saved: ${file.path}');
    return file;
  }

  /// Share export file (Android/iOS)
  Future<void> shareExportFile(File file, {String? text}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: text ?? 'POS Transaction Export',
        ),
      );
      LoggingService.info('File shared successfully: ${file.path}');
    } catch (e) {
      LoggingService.severe('Error sharing file: $e');
      rethrow;
    }
  }

  /// Bagikan teks biasa (mis. ringkasan harian) lewat menu bagikan sistem.
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  /// Export and share transactions as CSV
  Future<void> exportAndShareCsv(List<PosTransaction> transactions) async {
    try {
      final csv = await exportTransactionsToCsv(transactions);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'pos_transactions_$timestamp.csv';
      final file = await saveExportFile(csv, filename, isJson: false);
      await shareExportFile(file, text: 'POS Transaction Export (CSV)');
    } catch (e) {
      LoggingService.severe('Error exporting CSV: $e');
      rethrow;
    }
  }

  /// Export and share transactions as JSON
  Future<void> exportAndShareJson(List<PosTransaction> transactions) async {
    try {
      final json = await exportTransactionsToJson(transactions);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'pos_transactions_$timestamp.json';
      final file = await saveExportFile(json, filename, isJson: true);
      await shareExportFile(file, text: 'POS Transaction Export (JSON)');
    } catch (e) {
      LoggingService.severe('Error exporting JSON: $e');
      rethrow;
    }
  }
}
