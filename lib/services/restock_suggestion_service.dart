import '../models/inventory_item.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../utils/unit_converter.dart';

/// Perkiraan kebutuhan belanja bahan berdasarkan penjualan terakhir.
class RestockSuggestion {
  final String inventoryItemId;
  final String name;
  final String unit;
  final double used;
  final double currentStock;
  final double suggestedQuantity;
  final double estimatedCost;
  final String? supplierId;

  const RestockSuggestion({
    required this.inventoryItemId,
    required this.name,
    required this.unit,
    required this.used,
    required this.currentStock,
    required this.suggestedQuantity,
    required this.estimatedCost,
    this.supplierId,
  });

  /// 0..1; makin kecil makin cepat stok habis dibanding pemakaian.
  double get coverage {
    if (used <= 0) return 1;
    return (currentStock / used).clamp(0, 1);
  }
}

/// Menghitung saran restock dari resep produk dan penjualan 30 hari terakhir.
///
/// Saran dihitung per bahan: pemakaian dari semua produk/varian/add-on yang
/// terjual dikurangi stok saat ini. Ini bukan pesanan otomatis; pemilik tetap
/// memutuskan jumlah belanja.
class RestockSuggestionService {
  final Future<List<PosTransaction>> Function() transactionLoader;
  final Future<List<Product>> Function() productLoader;
  final Future<List<InventoryItem>> Function() inventoryLoader;

  RestockSuggestionService({
    required this.transactionLoader,
    required this.productLoader,
    required this.inventoryLoader,
  });

  Future<List<RestockSuggestion>> load({int days = 30, DateTime? now}) async {
    final transactions = await transactionLoader();
    final products = await productLoader();
    final inventoryItems = await inventoryLoader();

    final reference = now ?? DateTime.now();
    final cutoff = reference.subtract(Duration(days: days));
    final productsById = {for (final product in products) product.id: product};
    final inventoryById = {for (final item in inventoryItems) item.id: item};

    final usage = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.transactionDate.isBefore(cutoff)) continue;
      for (final item in transaction.items) {
        final product = productsById[item.productId];
        if (product == null) continue;
        final components = product.componentsForSale(
          variantId: item.variantId,
          addOnIds: item.addOnIds,
        );
        for (final component in components) {
          final inventory = inventoryById[component.inventoryItemId];
          if (inventory == null) continue;
          final factor = UnitConverter.getConversionFactor(
            inventory.unit,
            component.unit,
          );
          final perUnit = component.quantityNeeded / factor;
          usage[inventory.id] =
              (usage[inventory.id] ?? 0) + perUnit * item.quantity;
        }
      }
    }

    final suggestions = <RestockSuggestion>[];
    for (final entry in usage.entries) {
      final inventory = inventoryById[entry.key];
      if (inventory == null || entry.value <= 0) continue;
      final missing = entry.value - inventory.quantity;
      if (missing <= 0.0001) continue;

      suggestions.add(
        RestockSuggestion(
          inventoryItemId: inventory.id,
          name: inventory.name,
          unit: inventory.unit,
          used: entry.value,
          currentStock: inventory.quantity,
          suggestedQuantity: _roundUp(missing),
          estimatedCost: _roundUp(missing) * inventory.costPerUnit,
          supplierId: inventory.supplierId,
        ),
      );
    }

    suggestions.sort((a, b) => a.coverage.compareTo(b.coverage));
    return suggestions;
  }

  /// Bulatkan ke atas supaya saran tidak kurang dari kebutuhan.
  double _roundUp(double value) {
    if (value >= 100) return value.ceilToDouble();
    if (value >= 10) return (value * 2).ceilToDouble() / 2;
    return (value * 10).ceilToDouble() / 10;
  }
}
