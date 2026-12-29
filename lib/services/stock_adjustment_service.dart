import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/stock_adjustment.dart';
import 'local_database_service.dart';
import 'logging_service.dart';

/// Hasil penerapan peristiwa stok dari pemilik.
class StockAdjustmentApplyResult {
  final int applied;
  final int skipped;

  const StockAdjustmentApplyResult({this.applied = 0, this.skipped = 0});
}

/// Mencatat perubahan stok pemilik dan menerapkannya di perangkat kasir.
///
/// Setiap perubahan disimpan sebagai peristiwa ber-ID unik. Kasir menandai
/// peristiwa yang sudah diterapkan, sehingga file data toko boleh diimpor
/// berulang kali tanpa menambah stok dua kali.
class StockAdjustmentService {
  final LocalDatabaseService _database;

  StockAdjustmentService({LocalDatabaseService? database})
    : _database = database ?? LocalDatabaseService.shared;

  /// Catat satu perubahan stok. [id] bisa diisi untuk pengujian.
  Future<StockAdjustment> record({
    required String inventoryItemId,
    required double quantityDelta,
    required String reason,
    String? id,
    DateTime? createdAt,
  }) async {
    final adjustment = StockAdjustment(
      id: id ?? const Uuid().v4(),
      inventoryItemId: inventoryItemId,
      quantityDelta: quantityDelta,
      reason: reason,
      createdAt: createdAt ?? DateTime.now(),
    );

    final db = await _database.database;
    await db.insert(
      LocalDatabaseService.tableStockAdjustments,
      adjustment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return adjustment;
  }

  /// Peristiwa yang belum diterapkan perangkat ini.
  Future<List<StockAdjustment>> getPending() async {
    final db = await _database.database;
    final rows = await db.query(
      LocalDatabaseService.tableStockAdjustments,
      where: 'appliedAt IS NULL',
      orderBy: 'createdAt ASC',
    );
    return rows.map((row) => StockAdjustment.fromMap(row)).toList();
  }

  Future<bool> isApplied(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      LocalDatabaseService.tableStockAdjustments,
      where: 'id = ? AND appliedAt IS NOT NULL',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Terapkan peristiwa satu per satu. Peristiwa yang sudah pernah diterapkan
  /// atau yang barangnya tidak ada di perangkat ini dilewati.
  Future<StockAdjustmentApplyResult> applyPending(
    List<StockAdjustment> adjustments,
  ) async {
    var applied = 0;
    var skipped = 0;

    for (final adjustment in adjustments) {
      if (await isApplied(adjustment.id)) {
        skipped++;
        continue;
      }

      final item = await _database.getInventoryItemById(
        adjustment.inventoryItemId,
      );
      if (item == null) {
        skipped++;
        LoggingService.warning(
          'Penyesuaian stok ${adjustment.id} dilewati: item '
          '${adjustment.inventoryItemId} tidak ada',
        );
        continue;
      }

      final newQuantity = (item.quantity + adjustment.quantityDelta).clamp(
        0.0,
        double.infinity,
      );
      final updatedItem = InventoryItem(
        id: item.id,
        name: item.name,
        description: item.description,
        quantity: newQuantity.toDouble(),
        unit: item.unit,
        costPerUnit: item.costPerUnit,
        sellingPricePerUnit: item.sellingPricePerUnit,
        dateAdded: item.dateAdded,
        category: item.category,
        lowStockThreshold: item.lowStockThreshold,
        expiryDate: item.expiryDate,
        supplierId: item.supplierId,
      );

      final delta = newQuantity - item.quantity;
      final transaction = InventoryTransaction(
        id: 'adj_${adjustment.id}',
        inventoryItemId: item.id,
        itemName: item.name,
        type: delta >= 0 ? TransactionType.addition : TransactionType.deduction,
        quantity: delta.abs(),
        unit: item.unit,
        reason: 'Penyesuaian dari pemilik: ${adjustment.reason}',
        timestamp: DateTime.now(),
      );

      await _database.applyInventoryAdjustments(
        updatedItems: [updatedItem],
        transactions: [transaction],
      );

      final db = await _database.database;
      await db.insert(
        LocalDatabaseService.tableStockAdjustments,
        adjustment.withAppliedAt(DateTime.now()).toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      applied++;
    }

    return StockAdjustmentApplyResult(applied: applied, skipped: skipped);
  }
}
