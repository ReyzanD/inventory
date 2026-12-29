import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/product.dart';
import 'local_database_service.dart';
import 'inventory_service_interface.dart';

class InventoryService implements IInventoryService, IAtomicInventoryAdjuster {
  final LocalDatabaseService _localService = LocalDatabaseService.shared;

  @override
  // Initialize services
  Future<void> init() async {
    // Initialize local database
    await _localService.database;
  }

  // Inventory Items - Local database only
  @override
  Future<void> addInventoryItem(InventoryItem item) async {
    await _localService.insertInventoryItem(item);
  }

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {
    await _localService.updateInventoryItem(item);
  }

  @override
  Future<void> deleteInventoryItem(String id) async {
    await _localService.deleteInventoryItem(id);
  }

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async {
    return await _localService.getAllInventoryItems();
  }

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async {
    return await _localService.getInventoryItemById(id);
  }

  // Products - Local database only
  @override
  Future<void> addProduct(Product product) async {
    await _localService.insertProduct(product);
  }

  @override
  Future<void> updateProduct(Product product) async {
    await _localService.updateProduct(product);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _localService.deleteProduct(id);
  }

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {
    await _localService.setProductArchived(id, archivedAt);
  }

  @override
  Future<void> applyInventoryAdjustments({
    required List<InventoryItem> updatedItems,
    required List<InventoryTransaction> transactions,
  }) async {
    await _localService.applyInventoryAdjustments(
      updatedItems: updatedItems,
      transactions: transactions,
    );
  }

  @override
  Future<List<Product>> getAllProducts() async {
    return await _localService.getAllProducts();
  }

  @override
  Future<Product?> getProductById(String id) async {
    return await _localService.getProductById(id);
  }
}
