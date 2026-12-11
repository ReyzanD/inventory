import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/product.dart';

abstract class IInventoryService {
  Future<void> init();
  Future<List<InventoryItem>> getAllInventoryItems();
  Future<InventoryItem?> getInventoryItemById(String id);
  Future<void> addInventoryItem(InventoryItem item);
  Future<void> updateInventoryItem(InventoryItem item);
  Future<void> deleteInventoryItem(String id);
  Future<List<Product>> getAllProducts();
  Future<Product?> getProductById(String id);
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String id);

  /// Soft delete: `null` memulihkan produk, tanggal menandainya diarsipkan.
  Future<void> setProductArchived(String id, DateTime? archivedAt);
}

/// Kemampuan opsional untuk menulis beberapa perubahan stok sekaligus.
///
/// Dipisah dari [IInventoryService] supaya implementasi uji yang hanya butuh
/// operasi dasar tidak harus ikut menyediakan jalur transaksi database.
/// Provider memakai ini bila tersedia agar penyesuaian stok tidak tersimpan
/// setengah jalan.
abstract class IAtomicInventoryAdjuster {
  Future<void> applyInventoryAdjustments({
    required List<InventoryItem> updatedItems,
    required List<InventoryTransaction> transactions,
  });
}
