import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import '../models/inventory_transaction.dart';
import 'local_database_service.dart';

class AuditService {
  static final AuditService _instance = AuditService._internal();
  factory AuditService() => _instance;
  AuditService._internal();

  final _logger = Logger('AuditService');
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;
  bool _initialized = false;

  /// Jumlah entri audit yang gagal disimpan pada sesi ini.
  ///
  /// Dipakai UI untuk memberi tahu pengguna bahwa riwayat stok tidak lengkap.
  /// Nilainya bertambah setiap kegagalan dan tidak pernah dikurangi otomatis.
  final ValueNotifier<int> failedWriteCount = ValueNotifier<int>(0);

  /// Initialize the audit service and load existing transactions
  Future<void> initialize() async {
    if (_initialized) return;
    await _databaseService.database; // Ensure database is initialized
    _initialized = true;
    _logger.info('AuditService initialized with database persistence');
  }

  /// Get all transactions from database
  Future<List<InventoryTransaction>> get auditTrail async {
    await initialize();
    final service = await _databaseService.transactionService;
    return await service.getAllTransactions();
  }

  /// Log a transaction to the database
  /// Mencatat transaksi ke database audit.
  ///
  /// Kegagalan menyimpan jejak audit tidak pernah menggagalkan operasi stok
  /// yang sudah tersimpan; kegagalan hanya dicatat sebagai log.
  Future<void> logTransaction({
    required String inventoryItemId,
    required String itemName,
    required TransactionType type,
    required double quantity,
    required String unit,
    String? reason,
    String? userId,
  }) async {
    final transaction = InventoryTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      inventoryItemId: inventoryItemId,
      itemName: itemName,
      type: type,
      quantity: quantity,
      unit: unit,
      reason: reason,
      timestamp: DateTime.now(),
      userId: userId,
    );

    try {
      await initialize();
      final service = await _databaseService.transactionService;
      await service.insertTransaction(transaction);
      _logger.info(
        'Audit log: ${transaction.getTypeDisplay()} ${transaction.quantity} ${transaction.unit} of ${transaction.itemName}',
      );
    } catch (e) {
      failedWriteCount.value++;
      _logger.severe('Error logging transaction: $e');
    }
  }

  /// Delete selected audit entries from the database.
  Future<void> deleteTransactions(Iterable<String> ids) async {
    final idList = ids.toList(growable: false);
    if (idList.isEmpty) return;

    await initialize();
    final service = await _databaseService.transactionService;
    await service.deleteTransactions(idList);
    _logger.info('Deleted ${idList.length} audit entries');
  }

  /// Clear all transactions from database
  Future<void> clearAuditTrail() async {
    await initialize();
    final service = await _databaseService.transactionService;
    await service.clearAllTransactions();
    _logger.info('Audit trail cleared');
  }

  /// Get transactions by item ID
  Future<List<InventoryTransaction>> getTransactionsByItemId(
    String itemId,
  ) async {
    await initialize();
    final service = await _databaseService.transactionService;
    try {
      return await service.getTransactionsByItemId(itemId);
    } catch (e) {
      // Handle database bisa tertutup oleh proses lain (mis. restore).
      // Buka ulang sekali lalu coba lagi.
      if (!e.toString().contains('database_closed')) rethrow;
      await _databaseService.reopen();
      final retry = await _databaseService.transactionService;
      return retry.getTransactionsByItemId(itemId);
    }
  }

  /// Get transactions by type
  Future<List<InventoryTransaction>> getTransactionsByType(
    TransactionType type,
  ) async {
    await initialize();
    final service = await _databaseService.transactionService;
    return await service.getTransactionsByType(type);
  }

  /// Get transactions by date range
  Future<List<InventoryTransaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    await initialize();
    final service = await _databaseService.transactionService;
    return await service.getTransactionsByDateRange(start, end);
  }

  /// Get transactions with pagination
  Future<List<InventoryTransaction>> getTransactionsPaginated({
    int limit = 50,
    int offset = 0,
    String? itemId,
    TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await initialize();
    final service = await _databaseService.transactionService;
    return await service.getTransactionsPaginated(
      limit: limit,
      offset: offset,
      itemId: itemId,
      type: type,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Get transaction count
  Future<int> getTransactionCount({
    String? itemId,
    TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await initialize();
    final service = await _databaseService.transactionService;
    return await service.getTransactionCount(
      itemId: itemId,
      type: type,
      startDate: startDate,
      endDate: endDate,
    );
  }
}
