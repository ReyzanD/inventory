import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:convert';
import '../models/product.dart';
import '../services/pos_product_service.dart';
import '../services/logging_service.dart';
import '../services/backup_restore_service.dart';

class PosProductProvider extends ChangeNotifier {
  final PosProductService _posProductService = PosProductService();
  final BackupRestoreService _backupService = BackupRestoreService();

  List<Product> _importedProducts = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastImportDate;

  List<Product> get importedProducts => _importedProducts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastImportDate => _lastImportDate;
  int get productCount => _importedProducts.length;

  /// Load imported products from database
  Future<void> loadImportedProducts({bool forceRefresh = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _importedProducts = await _posProductService.getImportedProducts();
      _lastImportDate = await _posProductService.getLastImportDate();
      LoggingService.info(
        'Loaded ${_importedProducts.length} imported products (forceRefresh: $forceRefresh)',
      );
      // Debug: Log product details
      for (var product in _importedProducts) {
        LoggingService.info(
          'POS Product: ${product.name} (ID: ${product.id}), Components: ${product.components.length}',
        );
      }
    } catch (e) {
      _error = e.toString();
      LoggingService.severe('Error loading imported products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
      LoggingService.info(
        'PosProductProvider: Notified listeners, product count: ${_importedProducts.length}',
      );
    }
  }

  /// Import products from a file (CSV or JSON)
  Future<void> importFromFile(File file) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final fileContent = await file.readAsString();
      final extension = file.path.split('.').last.toLowerCase();

      List<Product> products;

      if (extension == 'json') {
        // Import from JSON - parse JSON array
        final jsonData = jsonDecode(fileContent);
        if (jsonData is! List) {
          throw Exception(
            'Invalid JSON format. Expected an array of products.',
          );
        }
        products = jsonData
            .map<Product>(
              (json) => Product.fromMap(json as Map<String, dynamic>),
            )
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
      _error = e.toString();
      LoggingService.severe('Error importing products from file: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Import products from a list (used for direct import)
  Future<void> importProducts(List<Product> products) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _posProductService.importProducts(products);
      await loadImportedProducts();
      LoggingService.info('Imported ${products.length} products');
    } catch (e) {
      _error = e.toString();
      LoggingService.severe('Error importing products: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all imported products
  Future<void> clearProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _posProductService.clearImportedProducts();
      _importedProducts = [];
      _lastImportDate = null;
      LoggingService.info('Cleared all imported products');
    } catch (e) {
      _error = e.toString();
      LoggingService.severe('Error clearing products: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update a single product
  Future<void> updateProduct(Product product) async {
    try {
      await _posProductService.updateImportedProduct(product);
      await loadImportedProducts();
    } catch (e) {
      _error = e.toString();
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
      _error = e.toString();
      LoggingService.severe('Error deleting product: $e');
      rethrow;
    }
  }

  /// Get product by ID
  Product? getProductById(String id) {
    try {
      return _importedProducts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Sync POS products with inventory products - remove products that don't exist in inventory
  Future<void> syncWithInventory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get all inventory products
      final localService = _posProductService.localService;
      final allInventoryProducts = await localService.getAllProducts();
      final inventoryProductIds = allInventoryProducts.map((p) => p.id).toSet();

      // Get all POS products
      final allPosProducts = await _posProductService.getImportedProducts();

      // Find products in POS that don't exist in inventory
      final productsToDelete = allPosProducts
          .where((posProduct) => !inventoryProductIds.contains(posProduct.id))
          .toList();

      // Delete orphaned products
      int deletedCount = 0;
      for (final product in productsToDelete) {
        try {
          await _posProductService.deleteImportedProduct(product.id);
          deletedCount++;
          LoggingService.info(
            'Removed orphaned POS product: ${product.name} (ID: ${product.id})',
          );
        } catch (e) {
          LoggingService.warning(
            'Failed to delete orphaned POS product ${product.id}: $e',
          );
        }
      }

      // Reload products
      await loadImportedProducts(forceRefresh: true);

      LoggingService.info(
        'Sync completed: Removed $deletedCount orphaned products from POS',
      );
    } catch (e) {
      _error = e.toString();
      LoggingService.severe('Error syncing POS products with inventory: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
