import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'dart:convert';
import '../models/product.dart';
import '../services/pos_product_service.dart';
import '../services/logging_service.dart';
import '../services/backup_restore_service.dart';

final posProductServiceProvider = Provider<PosProductService>((ref) {
  return PosProductService();
});

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  return BackupRestoreService();
});

final posProductProvider =
    StateNotifierProvider<PosProductNotifier, PosProductState>((ref) {
  final posProductService = ref.watch(posProductServiceProvider);
  final backupService = ref.watch(backupRestoreServiceProvider);
  return PosProductNotifier(posProductService, backupService);
});

class PosProductState {
  final List<Product> importedProducts;
  final bool isLoading;
  final String? error;
  final DateTime? lastImportDate;

  PosProductState({
    this.importedProducts = const [],
    this.isLoading = false,
    this.error,
    this.lastImportDate,
  });

  PosProductState copyWith({
    List<Product>? importedProducts,
    bool? isLoading,
    String? error,
    DateTime? lastImportDate,
  }) {
    return PosProductState(
      importedProducts: importedProducts ?? this.importedProducts,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      lastImportDate: lastImportDate ?? this.lastImportDate,
    );
  }

  int get productCount => importedProducts.length;
}

class PosProductNotifier extends StateNotifier<PosProductState> {
  final PosProductService _posProductService;
  final BackupRestoreService _backupService;

  PosProductNotifier(this._posProductService, this._backupService)
      : super(PosProductState());

  /// Load imported products from database
  Future<void> loadImportedProducts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final products = await _posProductService.getImportedProducts();
      final lastImportDate = await _posProductService.getLastImportDate();
      state = state.copyWith(
        importedProducts: products,
        isLoading: false,
        lastImportDate: lastImportDate,
      );
      LoggingService.info('Loaded ${products.length} imported products');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      LoggingService.severe('Error loading imported products: $e');
    }
  }

  /// Import products from a file (CSV or JSON)
  Future<void> importFromFile(File file) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final fileContent = await file.readAsString();
      final extension = file.path.split('.').last.toLowerCase();

      List<Product> products;

      if (extension == 'json') {
        // Import from JSON - parse JSON array
        final jsonData = jsonDecode(fileContent);
        if (jsonData is! List) {
          throw Exception('Invalid JSON format. Expected an array of products.');
        }
        products = jsonData
            .map<Product>((json) => Product.fromMap(json as Map<String, dynamic>))
            .toList();
      } else if (extension == 'csv') {
        // Import from CSV
        if (!_backupService.validateProductCsv(fileContent)) {
          throw Exception('Invalid CSV format');
        }
        products = _backupService.importProductsFromCsv(fileContent);
      } else {
        throw Exception('Unsupported file format. Please use CSV or JSON.');
      }

      if (products.isEmpty) {
        throw Exception('No valid products found in file');
      }

      // Import products to database
      await _posProductService.importProducts(products);

      // Reload products
      await loadImportedProducts();

      LoggingService.info('Imported ${products.length} products from file');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      LoggingService.severe('Error importing products from file: $e');
      rethrow;
    }
  }

  /// Import products from a list (used for direct import)
  Future<void> importProducts(List<Product> products) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _posProductService.importProducts(products);
      await loadImportedProducts();
      LoggingService.info('Imported ${products.length} products');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      LoggingService.severe('Error importing products: $e');
      rethrow;
    }
  }

  /// Clear all imported products
  Future<void> clearProducts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _posProductService.clearImportedProducts();
      state = state.copyWith(
        importedProducts: [],
        isLoading: false,
        lastImportDate: null,
      );
      LoggingService.info('Cleared all imported products');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      LoggingService.severe('Error clearing products: $e');
    }
  }

  /// Update a single product
  Future<void> updateProduct(Product product) async {
    try {
      await _posProductService.updateImportedProduct(product);
      await loadImportedProducts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      LoggingService.severe('Error updating product: $e');
      rethrow;
    }
  }

  /// Delete a product
  Future<void> deleteProduct(String id) async {
    try {
      await _posProductService.deleteImportedProduct(id);
      await loadImportedProducts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      LoggingService.severe('Error deleting product: $e');
      rethrow;
    }
  }

  /// Get product by ID
  Product? getProductById(String id) {
    try {
      return state.importedProducts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

