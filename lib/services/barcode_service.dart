import '../models/product.dart';
import '../services/local_database_service.dart';
import '../services/product_database_service.dart';
import '../services/pos_product_database_service.dart';
import '../services/logging_service.dart';

class BarcodeService {
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;

  /// Find product by barcode in both products and pos_products tables
  /// Returns the first match found (prioritizes products table)
  Future<Product?> findProductByBarcode(String barcode) async {
    try {
      if (barcode.isEmpty) return null;

      final db = await _databaseService.database;
      final productService = ProductDatabaseService(db);
      final posProductService = PosProductDatabaseService(db);

      // First, search in products table
      final product = await productService.getProductByBarcode(barcode);
      if (product != null) {
        LoggingService.info(
          'Product found by barcode in products table: ${product.name}',
        );
        return product;
      }

      // If not found, search in pos_products table
      final posProduct = await posProductService.getPosProductByBarcode(
        barcode,
      );
      if (posProduct != null) {
        LoggingService.info(
          'Product found by barcode in pos_products table: ${posProduct.name}',
        );
        return posProduct;
      }

      LoggingService.info('No product found with barcode: $barcode');
      return null;
    } catch (e) {
      LoggingService.severe('Error finding product by barcode: $e');
      return null;
    }
  }

  /// Get products without barcode from both tables
  /// Combines results from products and pos_products tables
  Future<List<Product>> getProductsWithoutBarcode() async {
    try {
      final db = await _databaseService.database;
      final productService = ProductDatabaseService(db);
      final posProductService = PosProductDatabaseService(db);

      // Get products without barcode from both tables
      final products = await productService.getProductsWithoutBarcode();
      final posProducts = await posProductService
          .getPosProductsWithoutBarcode();

      // Combine and return
      final allProducts = [...products, ...posProducts];
      LoggingService.info(
        'Found ${allProducts.length} products without barcode',
      );
      return allProducts;
    } catch (e) {
      LoggingService.severe('Error getting products without barcode: $e');
      return [];
    }
  }

  /// Assign barcode to existing product
  /// Searches in both products and pos_products tables
  Future<void> assignBarcodeToProduct(String productId, String barcode) async {
    try {
      if (barcode.isEmpty) {
        throw Exception('Barcode cannot be empty');
      }

      // Check if barcode is already assigned to another product
      final existingProduct = await findProductByBarcode(barcode);
      if (existingProduct != null && existingProduct.id != productId) {
        throw Exception(
          'Barcode is already assigned to product: ${existingProduct.name}',
        );
      }

      final db = await _databaseService.database;
      final productService = ProductDatabaseService(db);
      final posProductService = PosProductDatabaseService(db);

      // Try to update in products table first
      try {
        await productService.updateProductBarcode(productId, barcode);
        LoggingService.info(
          'Barcode assigned to product in products table: $productId',
        );
        return;
      } catch (e) {
        // Product not found in products table, try pos_products
      }

      // Try to update in pos_products table
      // Note: We need to update the full product, not just barcode
      // So we get the product first, update it, then save
      final posProduct = await posProductService.getPosProductById(productId);
      if (posProduct != null) {
        final updatedProduct = Product(
          id: posProduct.id,
          name: posProduct.name,
          description: posProduct.description,
          sellingPrice: posProduct.sellingPrice,
          components: posProduct.components,
          dateCreated: posProduct.dateCreated,
          category: posProduct.category,
          barcode: barcode,
        );
        await posProductService.updatePosProduct(updatedProduct);
        LoggingService.info(
          'Barcode assigned to product in pos_products table: $productId',
        );
        return;
      }

      throw Exception('Product not found: $productId');
    } catch (e) {
      LoggingService.severe('Error assigning barcode to product: $e');
      rethrow;
    }
  }

  /// Check if barcode is unique (not assigned to any other product)
  /// excludeProductId: Optional product ID to exclude from uniqueness check
  Future<bool> isBarcodeUnique(
    String barcode, {
    String? excludeProductId,
  }) async {
    try {
      if (barcode.isEmpty) return true; // Empty barcode is considered unique

      final existingProduct = await findProductByBarcode(barcode);
      if (existingProduct == null) return true;

      // If excludeProductId is provided and matches, consider it unique
      if (excludeProductId != null && existingProduct.id == excludeProductId) {
        return true;
      }

      return false;
    } catch (e) {
      LoggingService.severe('Error checking barcode uniqueness: $e');
      return false;
    }
  }
}
