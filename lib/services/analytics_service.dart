import 'dart:math' as math;

import '../models/extensions/inventory_item_extensions.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../utils/unit_converter.dart';
import '../utils/list_extensions.dart';

class PotentialProfitResult {
  final double potentialProfit;
  final int activeProductCount;
  final bool usedGreedyFallback;

  const PotentialProfitResult({
    required this.potentialProfit,
    required this.activeProductCount,
    required this.usedGreedyFallback,
  });
}

class _PreparedProduct {
  final Product product;
  final Map<String, double> neededByItemId;
  final double unitProfit;

  const _PreparedProduct({
    required this.product,
    required this.neededByItemId,
    required this.unitProfit,
  });
}

class AnalyticsService {
  static Map<String, dynamic> calculateDashboardData({
    required List<InventoryItem> inventoryItems,
    required List<Product> products,
    Map<String, int> salesMix = const {},
  }) {
    final totalInventoryValue = inventoryItems.fold(
      0.0,
      (sum, item) => sum + item.totalCost,
    );

    final profitResult = calculatePotentialProfit(
      inventoryItems: inventoryItems,
      products: products,
      salesMix: salesMix,
    );
    final totalSellingPrice =
        totalInventoryValue + profitResult.potentialProfit;

    final totalProducts = products.length;
    final totalInventoryItems = inventoryItems.length;
    // Samakan dengan notifikasi dan badge stok: batas rendah milik tiap item.
    final lowStockItems = inventoryItems
        .where((item) => item.isLowStock)
        .length;

    return {
      'totalInventoryValue': totalInventoryValue,
      'totalSellingPrice': totalSellingPrice,
      'potentialProfit': profitResult.potentialProfit,
      'activeRecipeProductCount': profitResult.activeProductCount,
      'usedGreedyFallback': profitResult.usedGreedyFallback,
      'totalProducts': totalProducts,
      'totalInventoryItems': totalInventoryItems,
      'lowStockItems': lowStockItems,
    };
  }

  /// Menghitung potensi laba hibrida dari resep produk aktif (dengan alokasi
  /// sales-mix atau fallback greedy) ditambah sisa stok item retail/hibrida.
  static PotentialProfitResult calculatePotentialProfit({
    required List<InventoryItem> inventoryItems,
    required List<Product> products,
    Map<String, int> salesMix = const {},
  }) {
    final itemById = inventoryItems.toMapById();
    final remainingStock = <String, double>{
      for (final item in inventoryItems)
        item.id: item.quantity.isFinite && item.quantity > 0
            ? item.quantity
            : 0.0,
    };

    // Siapkan produk aktif yang punya komponen valid dan kebutuhan > 0.
    final preparedProducts = <_PreparedProduct>[];
    for (final product in products) {
      if (product.isArchived || product.components.isEmpty) continue;
      if (!product.sellingPrice.isFinite || product.sellingPrice < 0) continue;

      final neededByItemId = <String, double>{};
      var valid = true;
      var cogs = 0.0;

      for (final component in product.components) {
        if (!component.quantityNeeded.isFinite ||
            component.quantityNeeded <= 0) {
          valid = false;
          break;
        }
        final inv = itemById[component.inventoryItemId];
        if (inv == null) {
          valid = false;
          break;
        }
        final factor = getConversionFactor(inv.unit, component.unit);
        if (!factor.isFinite || factor <= 0) {
          valid = false;
          break;
        }
        final neededInStockUnit = component.quantityNeeded / factor;
        if (!neededInStockUnit.isFinite || neededInStockUnit <= 0) {
          valid = false;
          break;
        }
        neededByItemId[inv.id] =
            (neededByItemId[inv.id] ?? 0.0) + neededInStockUnit;
        final unitCost = inv.costPerUnit.isFinite && inv.costPerUnit > 0
            ? inv.costPerUnit
            : 0.0;
        cogs += neededInStockUnit * unitCost;
      }

      if (!valid || neededByItemId.isEmpty) continue;

      preparedProducts.add(
        _PreparedProduct(
          product: product,
          neededByItemId: neededByItemId,
          unitProfit: product.sellingPrice - cogs,
        ),
      );
    }

    if (preparedProducts.isEmpty) {
      final retailProfit = _calculateDirectRetailProfit(
        inventoryItems,
        remainingStock,
      );
      return PotentialProfitResult(
        potentialProfit: retailProfit,
        activeProductCount: 0,
        usedGreedyFallback: false,
      );
    }

    // Petakan produk pemakai tiap bahan untuk menghitung rasio sales-mix.
    final consumersByItemId = <String, List<_PreparedProduct>>{};
    for (final prepared in preparedProducts) {
      for (final itemId in prepared.neededByItemId.keys) {
        consumersByItemId.putIfAbsent(itemId, () => []).add(prepared);
      }
    }

    final totalSalesByItemId = <String, int>{};
    for (final entry in consumersByItemId.entries) {
      var sum = 0;
      for (final p in entry.value) {
        final s = salesMix[p.product.id] ?? 0;
        if (s > 0) sum += s;
      }
      totalSalesByItemId[entry.key] = sum;
    }

    final hasAnyRelevantSales = preparedProducts.any(
      (p) => (salesMix[p.product.id] ?? 0) > 0,
    );

    var totalProfit = 0.0;
    final allocatedUnitsByProductId = <String, int>{};

    // Pass 1: Produk yang seluruh bahannya punya total penjualan > 0 (atau
    // memakai alokasi sales-mix pada bahan yang punya riwayat penjualan).
    for (final prepared in preparedProducts) {
      final allIngredientsHaveSalesMix = prepared.neededByItemId.keys.every(
        (itemId) => (totalSalesByItemId[itemId] ?? 0) > 0,
      );
      if (!allIngredientsHaveSalesMix || prepared.unitProfit <= 0) continue;

      final productSales = math.max(0, salesMix[prepared.product.id] ?? 0);
      if (productSales == 0) {
        allocatedUnitsByProductId[prepared.product.id] = 0;
        continue;
      }

      var maxUnits = double.infinity;
      for (final entry in prepared.neededByItemId.entries) {
        final totalItemSales = totalSalesByItemId[entry.key] ?? 0;
        final stock = remainingStock[entry.key] ?? 0.0;
        final allocatedStock = stock * (productSales / totalItemSales);
        final unitsFromThis = allocatedStock / entry.value;
        if (unitsFromThis < maxUnits) maxUnits = unitsFromThis;
      }

      final units = maxUnits.isFinite && maxUnits > 0 ? maxUnits.floor() : 0;
      allocatedUnitsByProductId[prepared.product.id] = units;
    }

    // Kurangi stok yang benar-benar terpakai oleh Pass 1 (unit utuh).
    for (final prepared in preparedProducts) {
      final units = allocatedUnitsByProductId[prepared.product.id] ?? 0;
      if (units <= 0) continue;
      totalProfit += units * prepared.unitProfit;
      for (final entry in prepared.neededByItemId.entries) {
        final current = remainingStock[entry.key] ?? 0.0;
        remainingStock[entry.key] = math.max(
          0.0,
          current - units * entry.value,
        );
      }
    }

    // Pass 2 (Fallback Greedy): Produk yang belum dialokasikan di Pass 1
    // (karena salah satu/semua bahannya tidak punya riwayat penjualan 30 hari).
    final greedyCandidates = preparedProducts
        .where(
          (p) =>
              !allocatedUnitsByProductId.containsKey(p.product.id) &&
              p.unitProfit > 0,
        )
        .toList();

    // Urutkan berdasarkan laba tertinggi per satuan bahan (pakai rasio terbaik
    // pada komponennya) lalu total unitProfit sebagai tie-breaker.
    greedyCandidates.sort((a, b) {
      final aRatio = _bestProfitPerIngredientUnit(a);
      final bRatio = _bestProfitPerIngredientUnit(b);
      final cmp = bRatio.compareTo(aRatio);
      if (cmp != 0) return cmp;
      return b.unitProfit.compareTo(a.unitProfit);
    });

    for (final prepared in greedyCandidates) {
      var maxUnits = double.infinity;
      for (final entry in prepared.neededByItemId.entries) {
        final available = remainingStock[entry.key] ?? 0.0;
        final unitsFromThis = available / entry.value;
        if (unitsFromThis < maxUnits) maxUnits = unitsFromThis;
      }

      final units = maxUnits.isFinite && maxUnits > 0 ? maxUnits.floor() : 0;
      if (units <= 0) continue;

      totalProfit += units * prepared.unitProfit;
      for (final entry in prepared.neededByItemId.entries) {
        final current = remainingStock[entry.key] ?? 0.0;
        remainingStock[entry.key] = math.max(
          0.0,
          current - units * entry.value,
        );
      }
    }

    // Tambahkan laba sisa stok untuk item retail murni & item hibrida.
    totalProfit += _calculateDirectRetailProfit(inventoryItems, remainingStock);

    return PotentialProfitResult(
      potentialProfit: totalProfit,
      activeProductCount: preparedProducts.length,
      usedGreedyFallback: !hasAnyRelevantSales,
    );
  }

  static double _bestProfitPerIngredientUnit(_PreparedProduct prepared) {
    var best = 0.0;
    for (final needed in prepared.neededByItemId.values) {
      if (needed > 0) {
        final ratio = prepared.unitProfit / needed;
        if (ratio > best) best = ratio;
      }
    }
    return best;
  }

  static double _calculateDirectRetailProfit(
    List<InventoryItem> items,
    Map<String, double> remainingStock,
  ) {
    var profit = 0.0;
    for (final item in items) {
      final sellingPrice = item.sellingPricePerUnit;
      if (sellingPrice == null || !sellingPrice.isFinite || sellingPrice <= 0) {
        continue;
      }
      final leftover = remainingStock[item.id] ?? 0.0;
      if (leftover <= 0) continue;
      final cost = item.costPerUnit.isFinite && item.costPerUnit > 0
          ? item.costPerUnit
          : 0.0;
      profit += leftover * (sellingPrice - cost);
    }
    return profit;
  }

  static double calculateProductCogs(
    Product product,
    List<InventoryItem> items,
  ) {
    double totalCogs = 0.0;

    // Create a map of inventory items for quick lookup
    final inventoryMap = items.toMapById();

    for (final component in product.components) {
      final inventoryItem = inventoryMap[component.inventoryItemId];
      if (inventoryItem != null) {
        // Need to handle unit conversions here
        double conversionFactor = getConversionFactor(
          inventoryItem.unit,
          component.unit,
        );
        double costForThisComponent =
            (component.quantityNeeded / conversionFactor) *
            inventoryItem.costPerUnit;
        totalCogs += costForThisComponent;
      }
    }

    return totalCogs;
  }

  // Use centralized unit conversion utility
  static double getConversionFactor(
    String inventoryUnit,
    String componentUnit,
  ) {
    return UnitConverter.getConversionFactor(inventoryUnit, componentUnit);
  }

  static Map<String, double> getCategoryValues(List<InventoryItem> items) {
    Map<String, double> categoryValues = {};

    for (final item in items) {
      categoryValues[item.category] =
          (categoryValues[item.category] ?? 0) + item.totalCost;
    }

    return categoryValues;
  }

  static List<InventoryItem> getTopInventoryItems(
    List<InventoryItem> items,
    int limit,
  ) {
    final sortedItems = [...items]
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
    return sortedItems.take(limit).toList();
  }

  static List<Product> getTopProducts(List<Product> products, int limit) {
    return products.take(limit).toList();
  }

  /// Get profit margin data for items (selling price vs cost)
  static List<Map<String, dynamic>> getProfitMarginData(
    List<InventoryItem> items,
  ) {
    return items
        .where(
          (item) =>
              item.sellingPricePerUnit != null &&
              item.sellingPricePerUnit! > 0 &&
              item.costPerUnit > 0,
        )
        .map(
          (item) => {
            'item': item,
            'cost': item.costPerUnit,
            'sellingPrice': item.sellingPricePerUnit!,
            'margin': item.sellingPricePerUnit! - item.costPerUnit,
            'marginPercent':
                ((item.sellingPricePerUnit! - item.costPerUnit) /
                        item.costPerUnit *
                        100)
                    .round(),
          },
        )
        .toList()
      ..sort(
        (a, b) => (b['margin'] as double).compareTo(a['margin'] as double),
      );
  }

  /// Get top value items by total inventory value
  static List<InventoryItem> getTopValueItems(
    List<InventoryItem> items,
    int limit,
  ) {
    final sortedItems = [...items]
      ..sort((a, b) => b.totalCost.compareTo(a.totalCost));
    return sortedItems.take(limit).toList();
  }

  /// Get items expiring soon (within specified days)
  static List<Map<String, dynamic>> getExpiringItems(
    List<InventoryItem> items,
    int daysAhead,
  ) {
    final now = DateTime.now();
    final thresholdDate = now.add(Duration(days: daysAhead));

    return items
        .where((item) => item.expiryDate != null)
        .map(
          (item) => {
            'item': item,
            'expiryDate': item.expiryDate!,
            'daysUntilExpiry': item.expiryDate!.difference(now).inDays,
          },
        )
        .where(
          (data) =>
              (data['expiryDate'] as DateTime).isBefore(thresholdDate) &&
              (data['daysUntilExpiry'] as int) >= 0,
        )
        .toList()
      ..sort(
        (a, b) => (a['daysUntilExpiry'] as int).compareTo(
          b['daysUntilExpiry'] as int,
        ),
      );
  }
}
