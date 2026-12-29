import '../models/product.dart';
import 'local_database_service.dart';
import 'pos_product_database_service.dart';

class PosProductService {
  final LocalDatabaseService _localService = LocalDatabaseService.shared;
  PosProductDatabaseService? _posProductDbService;

  Future<PosProductDatabaseService> get _dbService async {
    if (_posProductDbService != null) return _posProductDbService!;
    final db = await _localService.database;
    _posProductDbService = PosProductDatabaseService(db);
    return _posProductDbService!;
  }

  /// Import products into POS database
  /// If a product with the same ID exists, it will be updated
  Future<void> importProducts(List<Product> products) async {
    final dbService = await _dbService;
    final importedAt = DateTime.now().millisecondsSinceEpoch;

    for (final product in products) {
      // Check if product exists
      final existing = await dbService.getPosProductById(product.id);
      if (existing != null) {
        // Update existing product
        await dbService.updatePosProduct(product);
      } else {
        // Insert new product
        await dbService.insertPosProduct(product, importedAt: importedAt);
      }
    }
  }

  /// Get all imported products
  Future<List<Product>> getImportedProducts() async {
    final dbService = await _dbService;
    return await dbService.getAllPosProducts();
  }

  /// Clear all imported products
  Future<void> clearImportedProducts() async {
    final dbService = await _dbService;
    await dbService.clearAllPosProducts();
  }

  /// Update a single imported product
  Future<void> updateImportedProduct(Product product) async {
    final dbService = await _dbService;
    await dbService.updatePosProduct(product);
  }

  /// Delete an imported product
  Future<void> deleteImportedProduct(String id) async {
    final dbService = await _dbService;
    await dbService.deletePosProduct(id);
  }

  /// Get product by ID
  Future<Product?> getImportedProductById(String id) async {
    final dbService = await _dbService;
    return await dbService.getPosProductById(id);
  }

  /// Get count of imported products
  Future<int> getImportedProductsCount() async {
    final dbService = await _dbService;
    return await dbService.getPosProductsCount();
  }

  /// Get last import date
  Future<DateTime?> getLastImportDate() async {
    final dbService = await _dbService;
    return await dbService.getLastImportDate();
  }

  /// Get LocalDatabaseService instance (for syncing)
  LocalDatabaseService get localService => _localService;
}
