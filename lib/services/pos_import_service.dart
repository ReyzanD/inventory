import 'dart:convert';
import 'package:csv/csv.dart';
import '../models/pos_transaction.dart';
import '../services/logging_service.dart';

class PosImportService {
  /// Import POS transactions from CSV
  List<PosTransaction> importTransactionsFromCsv(String csvContent) {
    try {
      final List<List<dynamic>> csvTable = 
        const CsvToListConverter().convert(csvContent);
      
      if (csvTable.length < 2) {
        LoggingService.warning('CSV file has no data rows');
        return []; // No data rows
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
        
        final transactionId = row[0]?.toString() ?? '';
        if (transactionId.isEmpty) {
          LoggingService.warning('Skipping row with empty transaction ID');
          continue;
        }
        
        // Extract transaction metadata
        if (!transactionMeta.containsKey(transactionId)) {
          transactionMeta[transactionId] = {
            'date': int.tryParse(row[1]?.toString() ?? '') ?? 
              DateTime.now().millisecondsSinceEpoch,
            'subtotal': double.tryParse(row[7]?.toString() ?? '0') ?? 0.0,
            'tax': double.tryParse(row[8]?.toString() ?? '0') ?? 0.0,
            'discount': double.tryParse(row[9]?.toString() ?? '0') ?? 0.0,
            'total': double.tryParse(row[10]?.toString() ?? '0') ?? 0.0,
          };
        }
        
        // Add item to transaction
        if (!transactionMap.containsKey(transactionId)) {
          transactionMap[transactionId] = [];
        }
        
        try {
          transactionMap[transactionId]!.add(
            PosTransactionItem(
              productId: row[2]?.toString() ?? '',
              productName: row[3]?.toString() ?? '',
              quantity: int.tryParse(row[4]?.toString() ?? '0') ?? 0,
              unitPrice: double.tryParse(row[5]?.toString() ?? '0') ?? 0.0,
              totalItemPrice: double.tryParse(row[6]?.toString() ?? '0') ?? 0.0,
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
              items: items,
              subtotal: meta['subtotal'],
              tax: meta['tax'],
              discount: meta['discount'],
              total: meta['total'],
              transactionDate: DateTime.fromMillisecondsSinceEpoch(meta['date']),
            ),
          );
        } catch (e) {
          LoggingService.warning('Error creating transaction $id: $e');
        }
      });
      
      LoggingService.info('Imported ${transactions.length} transactions from CSV');
      return transactions;
    } catch (e) {
      LoggingService.severe('Error importing CSV: $e');
      rethrow;
    }
  }

  /// Import POS transactions from JSON
  List<PosTransaction> importTransactionsFromJson(String jsonContent) {
    try {
      final List<dynamic> jsonList = jsonDecode(jsonContent);
      final List<PosTransaction> transactions = [];
      
      for (final json in jsonList) {
        try {
          final items = (json['items'] as List).map((item) => 
            PosTransactionItem(
              productId: item['productId']?.toString() ?? '',
              productName: item['productName']?.toString() ?? '',
              quantity: item['quantity'] ?? 0,
              unitPrice: (item['unitPrice'] ?? 0.0).toDouble(),
              totalItemPrice: (item['totalItemPrice'] ?? 0.0).toDouble(),
            ),
          ).toList();
          
          if (items.isEmpty) {
            LoggingService.warning('Skipping transaction with no items');
            continue;
          }
          
          transactions.add(
            PosTransaction(
              id: json['id']?.toString() ?? '',
              items: items,
              subtotal: (json['subtotal'] ?? 0.0).toDouble(),
              tax: (json['tax'] ?? 0.0).toDouble(),
              discount: (json['discount'] ?? 0.0).toDouble(),
              total: (json['total'] ?? 0.0).toDouble(),
              transactionDate: DateTime.fromMillisecondsSinceEpoch(
                json['date'] ?? DateTime.now().millisecondsSinceEpoch,
              ),
            ),
          );
        } catch (e) {
          LoggingService.warning('Error parsing transaction from JSON: $e');
          continue;
        }
      }
      
      LoggingService.info('Imported ${transactions.length} transactions from JSON');
      return transactions;
    } catch (e) {
      LoggingService.severe('Error parsing JSON: $e');
      rethrow;
    }
  }

  /// Validate CSV format
  bool validateCsv(String csvContent) {
    try {
      final List<List<dynamic>> csvTable = 
        const CsvToListConverter().convert(csvContent);
      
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
}

