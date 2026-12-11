import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import '../models/pos_transaction.dart';
import 'local_database_service.dart';

class PosTransactionDatabaseService {
  final Database _database;

  PosTransactionDatabaseService(this._database);

  /// Insert a new POS transaction with its items
  Future<void> insertPosTransaction(PosTransaction transaction) async {
    await _database.transaction((txn) async {
      // Insert transaction
      await txn.insert(
        LocalDatabaseService.tablePosTransactions,
        {
          'id': transaction.id,
          'subtotal': transaction.subtotal,
          'tax': transaction.tax,
          'discount': transaction.discount,
          'total': transaction.total,
          'paymentMethod': transaction.paymentMethod.index,
          'transactionDate': transaction.transactionDate.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Insert transaction items
      for (final item in transaction.items) {
        await txn.insert(LocalDatabaseService.tablePosTransactionItems, {
          'transactionId': transaction.id,
          'productId': item.productId,
          'productName': item.productName,
          'quantity': item.quantity,
          'unitPrice': item.unitPrice,
          'totalItemPrice': item.totalItemPrice,
          'variantId': item.variantId,
          'variantName': item.variantName,
          'addonIds': item.addOnIds.isNotEmpty
              ? jsonEncode(item.addOnIds)
              : null,
          'addonNames': item.addOnNames.isNotEmpty
              ? jsonEncode(item.addOnNames)
              : null,
          'unitCogs': item.unitCogs,
        });
      }
    });
  }

  /// Get all POS transactions
  Future<List<PosTransaction>> getAllPosTransactions() async {
    final List<Map<String, dynamic>> transactionMaps = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      orderBy: 'transactionDate DESC',
    );

    final List<PosTransaction> transactions = [];

    for (final transactionMap in transactionMaps) {
      final transactionId = transactionMap['id'] as String;

      // Get items for this transaction
      final List<Map<String, dynamic>> itemMaps = await _database.query(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId = ?',
        whereArgs: [transactionId],
      );

      final List<PosTransactionItem> items = itemMaps.map((itemMap) {
        final addOnIdsStr = itemMap['addonIds'] as String?;
        final addOnNamesStr = itemMap['addonNames'] as String?;
        final List<String> addOnIds =
            addOnIdsStr != null && addOnIdsStr.isNotEmpty
            ? List<String>.from(jsonDecode(addOnIdsStr))
            : [];
        final List<String> addOnNames =
            addOnNamesStr != null && addOnNamesStr.isNotEmpty
            ? List<String>.from(jsonDecode(addOnNamesStr))
            : [];

        return PosTransactionItem(
          productId: itemMap['productId'] as String,
          productName: itemMap['productName'] as String,
          quantity: itemMap['quantity'] as int,
          unitPrice: (itemMap['unitPrice'] as num).toDouble(),
          totalItemPrice: (itemMap['totalItemPrice'] as num).toDouble(),
          variantId: itemMap['variantId'] as String?,
          variantName: itemMap['variantName'] as String?,
          addOnIds: addOnIds,
          addOnNames: addOnNames,
          unitCogs: (itemMap['unitCogs'] as num?)?.toDouble(),
        );
      }).toList();

      transactions.add(
        PosTransaction(
          id: transactionId,
          items: items,
          subtotal: (transactionMap['subtotal'] as num).toDouble(),
          tax: (transactionMap['tax'] as num).toDouble(),
          discount: (transactionMap['discount'] as num).toDouble(),
          total: (transactionMap['total'] as num).toDouble(),
          paymentMethod: transactionMap['paymentMethod'] != null
              ? PaymentMethod.values[transactionMap['paymentMethod'] as int]
              : PaymentMethod.cash,
          transactionDate: DateTime.fromMillisecondsSinceEpoch(
            transactionMap['transactionDate'] as int,
          ),
        ),
      );
    }

    return transactions;
  }

  /// Get POS transactions by date range
  Future<List<PosTransaction>> getPosTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final List<Map<String, dynamic>> transactionMaps = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      where: 'transactionDate >= ? AND transactionDate <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'transactionDate DESC',
    );

    final List<PosTransaction> transactions = [];

    for (final transactionMap in transactionMaps) {
      final transactionId = transactionMap['id'] as String;

      // Get items for this transaction
      final List<Map<String, dynamic>> itemMaps = await _database.query(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId = ?',
        whereArgs: [transactionId],
      );

      final List<PosTransactionItem> items = itemMaps.map((itemMap) {
        final addOnIdsStr = itemMap['addonIds'] as String?;
        final addOnNamesStr = itemMap['addonNames'] as String?;
        final List<String> addOnIds =
            addOnIdsStr != null && addOnIdsStr.isNotEmpty
            ? List<String>.from(jsonDecode(addOnIdsStr))
            : [];
        final List<String> addOnNames =
            addOnNamesStr != null && addOnNamesStr.isNotEmpty
            ? List<String>.from(jsonDecode(addOnNamesStr))
            : [];

        return PosTransactionItem(
          productId: itemMap['productId'] as String,
          productName: itemMap['productName'] as String,
          quantity: itemMap['quantity'] as int,
          unitPrice: (itemMap['unitPrice'] as num).toDouble(),
          totalItemPrice: (itemMap['totalItemPrice'] as num).toDouble(),
          variantId: itemMap['variantId'] as String?,
          variantName: itemMap['variantName'] as String?,
          addOnIds: addOnIds,
          addOnNames: addOnNames,
          unitCogs: (itemMap['unitCogs'] as num?)?.toDouble(),
        );
      }).toList();

      transactions.add(
        PosTransaction(
          id: transactionId,
          items: items,
          subtotal: (transactionMap['subtotal'] as num).toDouble(),
          tax: (transactionMap['tax'] as num).toDouble(),
          discount: (transactionMap['discount'] as num).toDouble(),
          total: (transactionMap['total'] as num).toDouble(),
          paymentMethod: transactionMap['paymentMethod'] != null
              ? PaymentMethod.values[transactionMap['paymentMethod'] as int]
              : PaymentMethod.cash,
          transactionDate: DateTime.fromMillisecondsSinceEpoch(
            transactionMap['transactionDate'] as int,
          ),
        ),
      );
    }

    return transactions;
  }

  /// Get a POS transaction by ID
  Future<PosTransaction?> getPosTransactionById(String id) async {
    final List<Map<String, dynamic>> transactionMaps = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (transactionMaps.isEmpty) return null;

    final transactionMap = transactionMaps.first;

    // Get items for this transaction
    final List<Map<String, dynamic>> itemMaps = await _database.query(
      LocalDatabaseService.tablePosTransactionItems,
      where: 'transactionId = ?',
      whereArgs: [id],
    );

    final List<PosTransactionItem> items = itemMaps.map((itemMap) {
      return PosTransactionItem(
        productId: itemMap['productId'] as String,
        productName: itemMap['productName'] as String,
        quantity: itemMap['quantity'] as int,
        unitPrice: (itemMap['unitPrice'] as num).toDouble(),
        totalItemPrice: (itemMap['totalItemPrice'] as num).toDouble(),
        unitCogs: (itemMap['unitCogs'] as num?)?.toDouble(),
      );
    }).toList();

    return PosTransaction(
      id: transactionMap['id'] as String,
      items: items,
      subtotal: (transactionMap['subtotal'] as num).toDouble(),
      tax: (transactionMap['tax'] as num).toDouble(),
      discount: (transactionMap['discount'] as num).toDouble(),
      total: (transactionMap['total'] as num).toDouble(),
      transactionDate: DateTime.fromMillisecondsSinceEpoch(
        transactionMap['transactionDate'] as int,
      ),
    );
  }

  /// Check if a transaction ID already exists
  Future<bool> transactionExists(String id) async {
    final result = await _database.rawQuery(
      'SELECT COUNT(*) as count FROM ${LocalDatabaseService.tablePosTransactions} WHERE id = ?',
      [id],
    );
    return (result.first['count'] as int) > 0;
  }

  /// Delete a POS transaction
  Future<void> deletePosTransaction(String id) async {
    await _database.transaction((txn) async {
      // Delete items first (foreign key constraint)
      await txn.delete(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId = ?',
        whereArgs: [id],
      );
      // Delete transaction
      await txn.delete(
        LocalDatabaseService.tablePosTransactions,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  /// Clear all POS transactions
  Future<void> clearAllPosTransactions() async {
    await _database.transaction((txn) async {
      await txn.delete(LocalDatabaseService.tablePosTransactionItems);
      await txn.delete(LocalDatabaseService.tablePosTransactions);
    });
  }

  /// Agregasi jumlah unit terjual per productId dalam [days] hari terakhir
  /// berdasarkan waktu lokal (tanpa loop N+1). Transaksi yang dihapus tidak
  /// lagi berada di tabel sehingga otomatis tidak ikut terhitung.
  Future<Map<String, int>> getProductSalesMixLastDays({
    int days = 30,
    DateTime? now,
  }) async {
    final referenceNow = now ?? DateTime.now();
    final cutoffMs = referenceNow
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;

    final rows = await _database.rawQuery(
      '''
      SELECT i.productId AS productId, SUM(i.quantity) AS totalQuantity
      FROM ${LocalDatabaseService.tablePosTransactionItems} i
      INNER JOIN ${LocalDatabaseService.tablePosTransactions} t
        ON t.id = i.transactionId
      WHERE t.transactionDate >= ?
      GROUP BY i.productId
      ''',
      [cutoffMs],
    );

    final result = <String, int>{};
    for (final row in rows) {
      final productId = row['productId'] as String?;
      final qty = (row['totalQuantity'] as num?)?.toInt() ?? 0;
      if (productId != null && productId.isNotEmpty && qty > 0) {
        result[productId] = qty;
      }
    }
    return result;
  }

  /// Undo a transaction by deleting it
  /// Returns the deleted transaction if found, null otherwise
  Future<PosTransaction?> undoTransaction(String id) async {
    // Get transaction before deleting
    final transaction = await getPosTransactionById(id);
    if (transaction == null) {
      return null;
    }

    // Delete transaction and its items
    await deletePosTransaction(id);
    return transaction;
  }
}
