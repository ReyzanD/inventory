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
      await txn.insert(
        LocalDatabaseService.tablePosTransactions,
        _transactionRow(transaction),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Ganti item lama bila transaksi ini sudah ada (impor ulang).
      await txn.delete(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId = ?',
        whereArgs: [transaction.id],
      );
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

  Map<String, dynamic> _transactionRow(PosTransaction transaction) => {
    'id': transaction.id,
    'orderNumber': transaction.orderNumber,
    'subtotal': transaction.subtotal,
    'tax': transaction.tax,
    'discount': transaction.discount,
    'total': transaction.total,
    'paymentMethod': transaction.paymentMethod.index,
    'transactionDate': transaction.transactionDate.millisecondsSinceEpoch,
    'status': transaction.status.name,
    'voidReason': transaction.voidReason,
    'voidAt': transaction.voidAt?.millisecondsSinceEpoch,
    'voidBy': transaction.voidBy,
    'refundLines': transaction.refundLines.isEmpty
        ? null
        : transaction.refundLinesJson,
    'refundReason': transaction.refundReason,
    'refundAt': transaction.refundAt?.millisecondsSinceEpoch,
    'refundBy': transaction.refundBy,
    'refundAmount': transaction.refundAmount,
    'paymentReference': transaction.paymentReference,
  };

  /// Simpan perubahan status (void/refund) tanpa menyentuh item.
  Future<void> updateTransactionStatus(PosTransaction transaction) async {
    await _database.update(
      LocalDatabaseService.tablePosTransactions,
      {
        'status': transaction.status.name,
        'voidReason': transaction.voidReason,
        'voidAt': transaction.voidAt?.millisecondsSinceEpoch,
        'voidBy': transaction.voidBy,
        'refundLines': transaction.refundLines.isEmpty
            ? null
            : transaction.refundLinesJson,
        'refundReason': transaction.refundReason,
        'refundAt': transaction.refundAt?.millisecondsSinceEpoch,
        'refundBy': transaction.refundBy,
        'refundAmount': transaction.refundAmount,
      },
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> updatePaymentReference(String id, String? reference) async {
    await _database.update(
      LocalDatabaseService.tablePosTransactions,
      {'paymentReference': reference},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get all POS transactions
  Future<List<PosTransaction>> getAllPosTransactions() async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      orderBy: 'transactionDate DESC',
    );
    return _hydrate(rows);
  }

  /// Transaksi terakhir yang tercatat, untuk tombol ulangi transaksi.
  Future<PosTransaction?> getLastPosTransaction() async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      orderBy: 'transactionDate DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final hydrated = await _hydrate(rows);
    return hydrated.isEmpty ? null : hydrated.first;
  }

  /// Get POS transactions by date range
  Future<List<PosTransaction>> getPosTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      where: 'transactionDate >= ? AND transactionDate <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'transactionDate DESC',
    );
    return _hydrate(rows);
  }

  /// Ambil item untuk banyak transaksi sekaligus, lalu susun objek transaksi.
  Future<List<PosTransaction>> _hydrate(
    List<Map<String, dynamic>> transactionMaps,
  ) async {
    if (transactionMaps.isEmpty) return const [];

    final ids = transactionMaps.map((row) => row['id'] as String).toList();
    final placeholders = List.filled(ids.length, '?').join(',');
    final itemRows = await _database.query(
      LocalDatabaseService.tablePosTransactionItems,
      where: 'transactionId IN ($placeholders)',
      whereArgs: ids,
    );

    final itemsByTransaction = <String, List<PosTransactionItem>>{};
    for (final row in itemRows) {
      final transactionId = row['transactionId'] as String;
      (itemsByTransaction[transactionId] ??= []).add(_itemFromRow(row));
    }

    return transactionMaps
        .map(
          (row) => _transactionFromRow(
            row,
            itemsByTransaction[row['id'] as String] ?? const [],
          ),
        )
        .toList();
  }

  PosTransactionItem _itemFromRow(Map<String, dynamic> row) {
    final addOnIdsStr = row['addonIds'] as String?;
    final addOnNamesStr = row['addonNames'] as String?;
    return PosTransactionItem(
      productId: row['productId'] as String,
      productName: row['productName'] as String,
      quantity: (row['quantity'] as num).toInt(),
      unitPrice: (row['unitPrice'] as num).toDouble(),
      totalItemPrice: (row['totalItemPrice'] as num).toDouble(),
      variantId: row['variantId'] as String?,
      variantName: row['variantName'] as String?,
      addOnIds: addOnIdsStr != null && addOnIdsStr.isNotEmpty
          ? List<String>.from(jsonDecode(addOnIdsStr))
          : const [],
      addOnNames: addOnNamesStr != null && addOnNamesStr.isNotEmpty
          ? List<String>.from(jsonDecode(addOnNamesStr))
          : const [],
      unitCogs: (row['unitCogs'] as num?)?.toDouble(),
    );
  }

  PosTransaction _transactionFromRow(
    Map<String, dynamic> row,
    List<PosTransactionItem> items,
  ) {
    final rawRefunds = row['refundLines'] as String?;
    var refundLines = const <RefundLine>[];
    if (rawRefunds != null && rawRefunds.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawRefunds);
        if (decoded is List) {
          refundLines = decoded
              .whereType<Map>()
              .map(
                (line) => RefundLine.fromMap(Map<String, dynamic>.from(line)),
              )
              .toList();
        }
      } catch (_) {
        refundLines = const [];
      }
    }

    int? millis(Object? value) => (value as num?)?.toInt();

    return PosTransaction(
      id: row['id'] as String,
      orderNumber: (row['orderNumber'] as num?)?.toInt(),
      items: items,
      subtotal: (row['subtotal'] as num).toDouble(),
      tax: (row['tax'] as num).toDouble(),
      discount: (row['discount'] as num).toDouble(),
      total: (row['total'] as num).toDouble(),
      paymentMethod: row['paymentMethod'] != null
          ? PaymentMethod.values[row['paymentMethod'] as int]
          : PaymentMethod.cash,
      transactionDate: DateTime.fromMillisecondsSinceEpoch(
        row['transactionDate'] as int,
      ),
      status: TransactionStatus.fromName(row['status']),
      voidReason: row['voidReason'] as String?,
      voidAt: millis(row['voidAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis(row['voidAt'])!),
      voidBy: row['voidBy'] as String?,
      refundLines: refundLines,
      refundReason: row['refundReason'] as String?,
      refundAt: millis(row['refundAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis(row['refundAt'])!),
      refundBy: row['refundBy'] as String?,
      paymentReference: row['paymentReference'] as String?,
    );
  }

  /// Nomor transaksi harian berikutnya untuk tanggal [date] (waktu lokal).
  Future<int> nextOrderNumberForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final rows = await _database.rawQuery(
      'SELECT MAX(orderNumber) AS maxNumber FROM '
      '${LocalDatabaseService.tablePosTransactions} '
      'WHERE transactionDate >= ? AND transactionDate < ?',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    final maxNumber = rows.first['maxNumber'] as int?;
    return (maxNumber ?? 0) + 1;
  }

  /// Get a POS transaction by ID
  Future<PosTransaction?> getPosTransactionById(String id) async {
    final rows = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final hydrated = await _hydrate(rows);
    return hydrated.isEmpty ? null : hydrated.first;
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
      await txn.delete(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId = ?',
        whereArgs: [id],
      );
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
  /// berdasarkan waktu lokal (tanpa loop N+1). Transaksi void tidak dihitung
  /// dan jumlah refund dikurangkan.
  Future<Map<String, int>> getProductSalesMixLastDays({
    int days = 30,
    DateTime? now,
  }) async {
    final referenceNow = now ?? DateTime.now();
    final cutoffMs = referenceNow
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch;

    final rows = await _database.query(
      LocalDatabaseService.tablePosTransactions,
      where: 'transactionDate >= ? AND status != ?',
      whereArgs: [cutoffMs, TransactionStatus.voided.name],
    );
    if (rows.isEmpty) return {};

    final transactions = await _hydrate(rows);
    final result = <String, int>{};
    for (final transaction in transactions) {
      for (final item in transaction.effectiveItems) {
        result.update(
          item.productId,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    result.removeWhere((_, quantity) => quantity <= 0);
    return result;
  }

  /// Undo a transaction by deleting it
  /// Returns the deleted transaction if found, null otherwise
  Future<PosTransaction?> undoTransaction(String id) async {
    final transaction = await getPosTransactionById(id);
    if (transaction == null) {
      return null;
    }

    await deletePosTransaction(id);
    return transaction;
  }
}
