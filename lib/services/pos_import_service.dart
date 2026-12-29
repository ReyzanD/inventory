import 'dart:convert';
import 'package:csv/csv.dart';
import '../models/pos_transaction.dart';
import '../services/logging_service.dart';

class PosImportService {
  /// Import POS transactions from CSV.
  ///
  /// Format lama hanya punya 11 kolom. File baru menambahkan kolom opsional
  /// (payment method, varian, add-on, HPP) di belakangnya; kolom itu dibaca
  /// lewat nama header supaya file lama tetap bisa diimpor.
  List<PosTransaction> importTransactionsFromCsv(String csvContent) {
    try {
      final List<List<dynamic>> csvTable = _convertCsv(csvContent);

      if (csvTable.length < 2) {
        LoggingService.warning('CSV file has no data rows');
        return []; // No data rows
      }

      final header = csvTable.first
          .map((value) => value?.toString().trim().toLowerCase() ?? '')
          .toList();
      final headerIndex = <String, int>{
        for (var i = 0; i < header.length; i++) header[i]: i,
      };

      int? column(List<String> names) {
        for (final name in names) {
          final index = headerIndex[name];
          if (index != null) return index;
        }
        return null;
      }

      // Posisi bawaan format lama.
      final transactionIdIndex =
          column(['transaction id', 'transactionid', 'id transaksi']) ?? 0;
      final dateIndex = column(['date', 'tanggal']) ?? 1;
      final productIdIndex = column(['product id', 'productid']) ?? 2;
      final productNameIndex = column(['product name', 'productname']) ?? 3;
      final quantityIndex = column(['quantity', 'qty', 'jumlah']) ?? 4;
      final unitPriceIndex = column(['unit price', 'unitprice']) ?? 5;
      final itemTotalIndex = column(['item total', 'itemtotal']) ?? 6;
      final subtotalIndex = column(['subtotal', 'sub total']) ?? 7;
      final taxIndex = column(['tax', 'pajak']) ?? 8;
      final discountIndex = column(['discount', 'diskon']) ?? 9;
      final totalIndex = column(['total', 'grand total']) ?? 10;

      final paymentIndex = column([
        'payment method',
        'paymentmethod',
        'metode pembayaran',
      ]);
      final variantIdIndex = column(['variant id', 'variantid', 'id varian']);
      final variantNameIndex = column([
        'variant name',
        'variantname',
        'nama varian',
      ]);
      final addOnIdsIndex = column([
        'addon ids',
        'addonids',
        'add-on ids',
        'id addon',
        'id add-on',
      ]);
      final addOnNamesIndex = column([
        'addon names',
        'addonnames',
        'add-on names',
        'nama addon',
        'nama add-on',
      ]);
      final unitCogsIndex = column([
        'unit cogs',
        'unitcogs',
        'hpp',
        'hpp per unit',
      ]);
      final orderNumberIndex = column([
        'order number',
        'ordernumber',
        'nomor transaksi',
        'no transaksi',
        'no. transaksi',
      ]);

      dynamic valueAt(List<dynamic> row, int? index) {
        if (index == null || index < 0 || index >= row.length) return null;
        return row[index];
      }

      // Group by transaction ID
      final Map<String, List<PosTransactionItem>> transactionMap = {};
      final Map<String, Map<String, dynamic>> transactionMeta = {};

      // Skip header row
      for (final row in csvTable.sublist(1)) {
        if (row.length < 11) {
          LoggingService.warning('Skipping invalid row: insufficient columns');
          continue;
        }

        final transactionId =
            valueAt(row, transactionIdIndex)?.toString() ?? '';
        if (transactionId.isEmpty) {
          LoggingService.warning('Skipping row with empty transaction ID');
          continue;
        }

        // Extract transaction metadata
        if (!transactionMeta.containsKey(transactionId)) {
          transactionMeta[transactionId] = {
            'date': _parseDate(valueAt(row, dateIndex)),
            'subtotal': _parseDouble(valueAt(row, subtotalIndex)),
            'tax': _parseDouble(valueAt(row, taxIndex)),
            'discount': _parseDouble(valueAt(row, discountIndex)),
            'total': _parseDouble(valueAt(row, totalIndex)),
            'paymentMethod': _parsePaymentMethod(valueAt(row, paymentIndex)),
            'orderNumber': _parseNullableInt(valueAt(row, orderNumberIndex)),
          };
        }

        // Add item to transaction
        if (!transactionMap.containsKey(transactionId)) {
          transactionMap[transactionId] = [];
        }

        try {
          transactionMap[transactionId]!.add(
            PosTransactionItem(
              productId: valueAt(row, productIdIndex)?.toString() ?? '',
              productName: valueAt(row, productNameIndex)?.toString() ?? '',
              quantity: _parseInt(valueAt(row, quantityIndex)),
              unitPrice: _parseDouble(valueAt(row, unitPriceIndex)),
              totalItemPrice: _parseDouble(valueAt(row, itemTotalIndex)),
              variantId: _parseNullableString(valueAt(row, variantIdIndex)),
              variantName: _parseNullableString(valueAt(row, variantNameIndex)),
              addOnIds: _parseStringList(valueAt(row, addOnIdsIndex)),
              addOnNames: _parseStringList(valueAt(row, addOnNamesIndex)),
              unitCogs: _parseNullableDouble(valueAt(row, unitCogsIndex)),
            ),
          );
        } catch (e) {
          LoggingService.warning('Error parsing transaction item: $e');
          continue;
        }
      }

      // Build transaction list
      final List<PosTransaction> transactions = [];
      transactionMap.forEach((id, items) {
        if (items.isEmpty) return; // Skip transactions with no items

        final meta = transactionMeta[id]!;
        try {
          transactions.add(
            PosTransaction(
              id: id,
              orderNumber: meta['orderNumber'] as int?,
              items: items,
              subtotal: meta['subtotal'] as double,
              tax: meta['tax'] as double,
              discount: meta['discount'] as double,
              total: meta['total'] as double,
              paymentMethod: meta['paymentMethod'] as PaymentMethod,
              transactionDate: meta['date'] as DateTime,
            ),
          );
        } catch (e) {
          LoggingService.warning('Error creating transaction $id: $e');
        }
      });

      LoggingService.info(
        'Imported ${transactions.length} transactions from CSV',
      );
      return transactions;
    } catch (e) {
      LoggingService.severe('Error importing CSV: $e');
      rethrow;
    }
  }

  /// Import POS transactions from JSON.
  ///
  /// Field opsional dibaca bila ada; file lama tanpa varian/add-on/metode
  /// pembayaran tetap menghasilkan transaksi tunai tanpa opsi.
  List<PosTransaction> importTransactionsFromJson(String jsonContent) {
    try {
      final List<dynamic> jsonList = jsonDecode(jsonContent);
      final List<PosTransaction> transactions = [];

      for (final json in jsonList) {
        try {
          final rawItems = json['items'];
          if (rawItems is! List) {
            LoggingService.warning('Skipping transaction with no items');
            continue;
          }

          final items = rawItems.map((rawItem) {
            final item = rawItem is Map
                ? Map<String, dynamic>.from(rawItem)
                : <String, dynamic>{};
            return PosTransactionItem(
              productId: item['productId']?.toString() ?? '',
              productName: item['productName']?.toString() ?? '',
              quantity: _parseInt(item['quantity']),
              unitPrice: _parseDouble(item['unitPrice']),
              totalItemPrice: _parseDouble(item['totalItemPrice']),
              variantId: _parseNullableString(item['variantId']),
              variantName: _parseNullableString(item['variantName']),
              addOnIds: _parseStringList(item['addOnIds'] ?? item['addonIds']),
              addOnNames: _parseStringList(
                item['addOnNames'] ?? item['addonNames'],
              ),
              unitCogs: _parseNullableDouble(
                item['unitCogs'] ?? item['unit_cogs'],
              ),
            );
          }).toList();

          if (items.isEmpty) {
            LoggingService.warning('Skipping transaction with no items');
            continue;
          }

          transactions.add(
            PosTransaction(
              id: json['id']?.toString() ?? '',
              orderNumber: _parseNullableInt(
                json['orderNumber'] ?? json['order_number'],
              ),
              items: items,
              subtotal: _parseDouble(json['subtotal']),
              tax: _parseDouble(json['tax']),
              discount: _parseDouble(json['discount']),
              total: _parseDouble(json['total']),
              paymentMethod: _parsePaymentMethod(
                json['paymentMethod'] ?? json['payment_method'],
              ),
              transactionDate: _parseDate(json['date']),
            ),
          );
        } catch (e) {
          LoggingService.warning('Error parsing transaction from JSON: $e');
          continue;
        }
      }

      LoggingService.info(
        'Imported ${transactions.length} transactions from JSON',
      );
      return transactions;
    } catch (e) {
      LoggingService.severe('Error parsing JSON: $e');
      rethrow;
    }
  }

  /// Validate CSV format
  bool validateCsv(String csvContent) {
    try {
      final List<List<dynamic>> csvTable = _convertCsv(csvContent);

      if (csvTable.isEmpty) return false;

      // Check header row
      final header = csvTable[0];
      if (header.length < 11) return false;

      // Check if it has expected headers (basic check)
      final expectedHeaders = [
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
      ];

      // Check if first few headers match
      for (int i = 0; i < expectedHeaders.length && i < header.length; i++) {
        if (header[i]?.toString().toLowerCase() !=
            expectedHeaders[i].toLowerCase()) {
          // Allow some flexibility in header names
          if (i > 3) break; // Only check first few critical headers
        }
      }

      return true;
    } catch (e) {
      LoggingService.warning('CSV validation error: $e');
      return false;
    }
  }

  /// Validate JSON format
  bool validateJson(String jsonContent) {
    try {
      final List<dynamic> jsonList = jsonDecode(jsonContent);
      if (jsonList.isEmpty) return false;

      // Check if first item has required fields
      final firstItem = jsonList.first;
      if (firstItem is! Map) return false;

      return firstItem.containsKey('id') &&
          firstItem.containsKey('items') &&
          firstItem.containsKey('date');
    } catch (e) {
      LoggingService.warning('JSON validation error: $e');
      return false;
    }
  }

  /// Menyamakan akhir baris agar file lama (LF) dan ekspor baru (CRLF)
  /// sama-sama terbaca.
  static List<List<dynamic>> _convertCsv(String content) {
    final normalized = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    return const CsvToListConverter(eol: '\n').convert(normalized);
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().trim() ?? '') ?? 0.0;
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  static int _parseInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? 0;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    final parsed = _parseInt(value);
    return parsed > 0 ? parsed : null;
  }

  static String? _parseNullableString(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static DateTime _parseDate(dynamic value) {
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    final text = value?.toString().trim() ?? '';
    final milliseconds = int.tryParse(text);
    if (milliseconds != null) {
      return DateTime.fromMillisecondsSinceEpoch(milliseconds);
    }
    return DateTime.tryParse(text) ?? DateTime.now();
  }

  /// Menerima nama enum (`eWallet`), teks tampilan (`E-Wallet`), atau indeks
  /// lama. Nilai yang tidak dikenal kembali ke tunai.
  static PaymentMethod _parsePaymentMethod(dynamic value) {
    if (value == null) return PaymentMethod.cash;
    if (value is num) {
      final index = value.toInt();
      if (index >= 0 && index < PaymentMethod.values.length) {
        return PaymentMethod.values[index];
      }
      return PaymentMethod.cash;
    }

    final text = value.toString().trim().toLowerCase().replaceAll(
      RegExp(r'[\s_-]+'),
      '',
    );
    switch (text) {
      case 'cash':
      case 'tunai':
        return PaymentMethod.cash;
      case 'card':
      case 'kartu':
        return PaymentMethod.card;
      case 'transfer':
      case 'bank':
        return PaymentMethod.transfer;
      case 'ewallet':
        return PaymentMethod.eWallet;
      case 'other':
      case 'lainlain':
      case 'lainnya':
        return PaymentMethod.other;
    }

    for (final method in PaymentMethod.values) {
      if (method.name.toLowerCase() == text) return method;
    }
    return PaymentMethod.cash;
  }

  /// Add-on bisa berupa list JSON, string JSON (`["a1"]`), atau teks lama
  /// yang dipisahkan titik koma/koma.
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value
          .map((entry) => entry?.toString().trim() ?? '')
          .where((entry) => entry.isNotEmpty)
          .toList();
    }

    final text = value.toString().trim();
    if (text.isEmpty) return const [];

    if (text.startsWith('[')) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is List) {
          return decoded
              .map((entry) => entry?.toString().trim() ?? '')
              .where((entry) => entry.isNotEmpty)
              .toList();
        }
      } catch (_) {
        // Bukan JSON valid: jatuh ke pemisahan teks biasa.
      }
    }

    return text
        .split(RegExp(r'[;|,]'))
        .map((entry) => entry.trim())
        .where((entry) => entry.isNotEmpty)
        .toList();
  }
}
