import '../models/inventory_item.dart';
import 'local_database_service.dart';

class PricePoint {
  final double unitCost;
  final double quantity;
  final DateTime purchasedAt;
  final String? supplierId;

  const PricePoint({
    required this.unitCost,
    required this.quantity,
    required this.purchasedAt,
    this.supplierId,
  });
}

/// Riwayat harga beli bahan, dicatat setiap restock.
class CostHistoryService {
  final LocalDatabaseService _database;

  CostHistoryService({LocalDatabaseService? database})
    : _database = database ?? LocalDatabaseService.shared;

  Future<void> record({
    required String inventoryItemId,
    required double unitCost,
    required double quantity,
    String? supplierId,
    DateTime? purchasedAt,
  }) async {
    if (unitCost <= 0) return;
    final db = await _database.database;
    await db.insert(LocalDatabaseService.tableIngredientPrices, {
      'id': 'price_${DateTime.now().microsecondsSinceEpoch}',
      'inventoryItemId': inventoryItemId,
      'unitCost': unitCost,
      'quantity': quantity,
      'supplierId': supplierId,
      'purchasedAt': (purchasedAt ?? DateTime.now()).millisecondsSinceEpoch,
    });
  }

  Future<List<PricePoint>> historyFor(
    String inventoryItemId, {
    int limit = 12,
  }) async {
    final db = await _database.database;
    final rows = await db.query(
      LocalDatabaseService.tableIngredientPrices,
      where: 'inventoryItemId = ?',
      whereArgs: [inventoryItemId],
      orderBy: 'purchasedAt DESC',
      limit: limit,
    );
    return rows
        .map(
          (row) => PricePoint(
            unitCost: (row['unitCost'] as num).toDouble(),
            quantity: (row['quantity'] as num).toDouble(),
            purchasedAt: DateTime.fromMillisecondsSinceEpoch(
              row['purchasedAt'] as int,
            ),
            supplierId: row['supplierId'] as String?,
          ),
        )
        .toList();
  }

  /// Perubahan harga terakhir dibanding pembelian sebelumnya, dalam persen.
  /// Null bila riwayat belum cukup.
  Future<double?> lastChangePercent(String inventoryItemId) async {
    final history = await historyFor(inventoryItemId, limit: 2);
    if (history.length < 2) return null;
    final previous = history[1].unitCost;
    if (previous <= 0) return null;
    return (history[0].unitCost - previous) / previous * 100;
  }

  /// Bahan yang harga belinya naik pada pembelian terakhir.
  Future<List<InventoryItem>> itemsWithRisingCost(
    List<InventoryItem> items,
  ) async {
    final result = <InventoryItem>[];
    for (final item in items) {
      final change = await lastChangePercent(item.id);
      if (change != null && change > 0) result.add(item);
    }
    return result;
  }
}
