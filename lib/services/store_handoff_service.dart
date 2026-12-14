import 'dart:convert';

import '../models/inventory_item.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../models/stock_adjustment.dart';
import 'local_database_service.dart';
import 'logging_service.dart';
import 'pos_product_service.dart';
import 'stock_adjustment_service.dart';

/// Data toko (katalog produk + stok) yang dibagikan pemilik ke perangkat kasir.
class StoreCatalogPayload {
  final String storeName;
  final DateTime exportedAt;
  final List<InventoryItem> inventoryItems;
  final List<Product> products;

  /// Perubahan stok dari pemilik yang belum diterapkan kasir. File lama tidak
  /// punya bagian ini, jadi isinya default kosong.
  final List<StockAdjustment> stockAdjustments;

  const StoreCatalogPayload({
    required this.storeName,
    required this.exportedAt,
    required this.inventoryItems,
    required this.products,
    this.stockAdjustments = const [],
  });
}

class CatalogImportResult {
  final int inventoryInserted;
  final int inventoryUpdated;
  final int productsInserted;
  final int productsUpdated;

  /// Peristiwa stok yang baru diterapkan dan yang dilewati (sudah pernah
  /// diterapkan atau barangnya tidak ada).
  final int stockAdjustmentsApplied;
  final int stockAdjustmentsSkipped;

  const CatalogImportResult({
    required this.inventoryInserted,
    required this.inventoryUpdated,
    required this.productsInserted,
    required this.productsUpdated,
    this.stockAdjustmentsApplied = 0,
    this.stockAdjustmentsSkipped = 0,
  });

  int get totalInventory => inventoryInserted + inventoryUpdated;
  int get totalProducts => productsInserted + productsUpdated;
}

/// Laporan satu shift kasir, berisi semua transaksi sejak shift dimulai.
class ShiftPayload {
  final String storeName;
  final String cashierName;
  final DateTime? shiftStartedAt;
  final DateTime closedAt;
  final List<PosTransaction> transactions;

  /// Angka kas yang dilaporkan kasir. Opsional supaya file laporan lama yang
  /// belum memuat rekap kas tetap bisa dibaca.
  final double openingCash;
  final double expectedCash;
  final double countedCash;
  final double cashSales;
  final double drawerExpenses;

  const ShiftPayload({
    required this.storeName,
    required this.cashierName,
    required this.shiftStartedAt,
    required this.closedAt,
    required this.transactions,
    this.openingCash = 0,
    this.expectedCash = 0,
    this.countedCash = 0,
    this.cashSales = 0,
    this.drawerExpenses = 0,
  });

  double get total => transactions.fold(0.0, (sum, t) => sum + t.total);

  bool get hasCashReconciliation => openingCash != 0 || expectedCash != 0;

  double get cashVariance => countedCash - expectedCash;
}

/// Membuat dan membaca file pertukaran data antara pemilik dan kasir.
///
/// Formatnya JSON dengan penanda `type`, sehingga file katalog dan file shift
/// bisa dibedakan saat diimpor.
class StoreHandoffService {
  static const String catalogType = 'cafe_catalog';
  static const String shiftType = 'cafe_shift';
  static const int version = 1;

  /// Katalog siap dibagikan ke perangkat kasir.
  String buildCatalogJson({
    required String storeName,
    required List<InventoryItem> inventoryItems,
    required List<Product> products,
    List<StockAdjustment> stockAdjustments = const [],
  }) {
    return jsonEncode({
      'type': catalogType,
      'version': version,
      'storeName': storeName,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'inventoryItems': inventoryItems.map((item) => item.toMap()).toList(),
      'products': products.map((product) => product.toMap()).toList(),
      'stockAdjustments': stockAdjustments
          .map((adjustment) => adjustment.toHandoffMap())
          .toList(),
    });
  }

  StoreCatalogPayload? tryParseCatalog(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic> || decoded['type'] != catalogType) {
        return null;
      }

      final items = (decoded['inventoryItems'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                InventoryItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .where((item) => item.id.isNotEmpty)
          .toList();

      final products = (decoded['products'] as List<dynamic>? ?? [])
          .map(
            (product) =>
                Product.fromMap(Map<String, dynamic>.from(product as Map)),
          )
          .where((product) => product.id.isNotEmpty)
          .toList();

      final adjustments = (decoded['stockAdjustments'] as List<dynamic>? ?? [])
          .map(
            (adjustment) => StockAdjustment.fromMap(
              Map<String, dynamic>.from(adjustment as Map),
            ),
          )
          .where((adjustment) => adjustment.id.isNotEmpty)
          .toList();

      return StoreCatalogPayload(
        storeName: decoded['storeName']?.toString() ?? '',
        exportedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['exportedAt'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch,
        ),
        inventoryItems: items,
        products: products,
        stockAdjustments: adjustments,
      );
    } catch (e) {
      LoggingService.warning('Katalog toko tidak bisa dibaca: $e');
      return null;
    }
  }

  /// Menyimpan katalog ke database perangkat ini.
  ///
  /// Stok yang sudah ada tidak ditimpa jumlahnya, supaya impor ulang tidak
  /// mengembalikan stok yang sudah terjual. Harga dan nama tetap diperbarui.
  Future<CatalogImportResult> importCatalog(StoreCatalogPayload payload) async {
    final db = LocalDatabaseService();
    var inventoryInserted = 0;
    var inventoryUpdated = 0;
    var productsInserted = 0;
    var productsUpdated = 0;

    for (final item in payload.inventoryItems) {
      final existing = await db.getInventoryItemById(item.id);
      if (existing == null) {
        await db.insertInventoryItem(item);
        inventoryInserted++;
      } else {
        await db.updateInventoryItem(
          InventoryItem(
            id: item.id,
            name: item.name,
            description: item.description,
            quantity: existing.quantity,
            unit: item.unit,
            costPerUnit: item.costPerUnit,
            sellingPricePerUnit: item.sellingPricePerUnit,
            dateAdded: existing.dateAdded,
            category: item.category,
            lowStockThreshold: item.lowStockThreshold,
            expiryDate: existing.expiryDate,
            // Supplier hanya ada di perangkat ini; handoff tidak membawanya.
            supplierId: existing.supplierId,
          ),
        );
        inventoryUpdated++;
      }
    }

    for (final product in payload.products) {
      final existing = await db.getProductById(product.id);
      if (existing == null) {
        await db.insertProduct(product);
        productsInserted++;
      } else {
        await db.updateProduct(product);
        productsUpdated++;
      }
    }

    // Produk yang diterima juga harus masuk ke katalog POS, karena layar POS
    // membaca tabel produk POS yang terpisah.
    if (payload.products.isNotEmpty) {
      await PosProductService().importProducts(payload.products);
    }

    // Perubahan stok pemilik diterapkan setelah item tersedia. Tiap peristiwa
    // hanya diterapkan sekali, jadi impor ulang file yang sama aman.
    var adjustmentsApplied = 0;
    var adjustmentsSkipped = 0;
    if (payload.stockAdjustments.isNotEmpty) {
      final result = await StockAdjustmentService(
        database: db,
      ).applyPending(payload.stockAdjustments);
      adjustmentsApplied = result.applied;
      adjustmentsSkipped = result.skipped;
    }

    return CatalogImportResult(
      inventoryInserted: inventoryInserted,
      inventoryUpdated: inventoryUpdated,
      productsInserted: productsInserted,
      productsUpdated: productsUpdated,
      stockAdjustmentsApplied: adjustmentsApplied,
      stockAdjustmentsSkipped: adjustmentsSkipped,
    );
  }

  String buildShiftJson({
    required String storeName,
    required String cashierName,
    required DateTime? shiftStartedAt,
    required List<PosTransaction> transactions,
    double openingCash = 0,
    double expectedCash = 0,
    double countedCash = 0,
    double cashSales = 0,
    double drawerExpenses = 0,
  }) {
    return jsonEncode({
      'type': shiftType,
      'version': version,
      'storeName': storeName,
      'cashierName': cashierName,
      'shiftStartedAt': shiftStartedAt?.millisecondsSinceEpoch,
      'closedAt': DateTime.now().millisecondsSinceEpoch,
      'transactionCount': transactions.length,
      'total': transactions.fold(0.0, (sum, t) => sum + t.total),
      'openingCash': openingCash,
      'expectedCash': expectedCash,
      'countedCash': countedCash,
      'cashSales': cashSales,
      'drawerExpenses': drawerExpenses,
      'transactions': transactions.map(transactionToMap).toList(),
    });
  }

  ShiftPayload? tryParseShift(String content) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic> || decoded['type'] != shiftType) {
        return null;
      }

      final transactions = (decoded['transactions'] as List<dynamic>? ?? [])
          .map(transactionFromMap)
          .toList();

      return ShiftPayload(
        storeName: decoded['storeName']?.toString() ?? '',
        cashierName: decoded['cashierName']?.toString() ?? '',
        shiftStartedAt: (decoded['shiftStartedAt'] as num?) == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                (decoded['shiftStartedAt'] as num).toInt(),
              ),
        closedAt: DateTime.fromMillisecondsSinceEpoch(
          (decoded['closedAt'] as num?)?.toInt() ??
              DateTime.now().millisecondsSinceEpoch,
        ),
        transactions: transactions,
        openingCash: (decoded['openingCash'] as num?)?.toDouble() ?? 0,
        expectedCash: (decoded['expectedCash'] as num?)?.toDouble() ?? 0,
        countedCash: (decoded['countedCash'] as num?)?.toDouble() ?? 0,
        cashSales: (decoded['cashSales'] as num?)?.toDouble() ?? 0,
        drawerExpenses: (decoded['drawerExpenses'] as num?)?.toDouble() ?? 0,
      );
    } catch (e) {
      LoggingService.warning('Laporan shift tidak bisa dibaca: $e');
      return null;
    }
  }

  Map<String, dynamic> transactionToMap(PosTransaction transaction) {
    return {
      'id': transaction.id,
      'date': transaction.transactionDate.millisecondsSinceEpoch,
      'subtotal': transaction.subtotal,
      'tax': transaction.tax,
      'discount': transaction.discount,
      'total': transaction.total,
      'paymentMethod': transaction.paymentMethod.name,
      'items': transaction.items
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
    };
  }

  PosTransaction transactionFromMap(dynamic value) {
    final map = Map<String, dynamic>.from(value as Map);
    final items = (map['items'] as List<dynamic>? ?? []).map((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      return PosTransactionItem(
        productId: item['productId']?.toString() ?? '',
        productName: item['productName']?.toString() ?? '',
        quantity: (item['quantity'] as num?)?.toInt() ?? 0,
        unitPrice: (item['unitPrice'] as num?)?.toDouble() ?? 0.0,
        totalItemPrice: (item['totalItemPrice'] as num?)?.toDouble() ?? 0.0,
        variantId: item['variantId']?.toString(),
        variantName: item['variantName']?.toString(),
        addOnIds: (item['addOnIds'] as List<dynamic>? ?? [])
            .map((id) => id.toString())
            .toList(),
        addOnNames: (item['addOnNames'] as List<dynamic>? ?? [])
            .map((name) => name.toString())
            .toList(),
        unitCogs: (item['unitCogs'] as num?)?.toDouble(),
      );
    }).toList();

    return PosTransaction(
      id: map['id']?.toString() ?? '',
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: PaymentMethod.values.firstWhere(
        (method) => method.name == map['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      transactionDate: DateTime.fromMillisecondsSinceEpoch(
        (map['date'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }
}
