import '../models/inventory_item.dart';
import '../models/product.dart';
import '../services/logging_service.dart';

/// Service untuk caching data yang sering diakses
/// Mengurangi query database yang berulang
class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  // Cache untuk inventory items
  final Map<String, InventoryItem> _inventoryCache = {};
  List<InventoryItem>? _inventoryListCache;
  DateTime? _inventoryCacheTimestamp;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  // Cache untuk products
  final Map<String, Product> _productCache = {};
  List<Product>? _productListCache;
  DateTime? _productCacheTimestamp;

  // Cache untuk computed values
  final Map<String, dynamic> _computedCache = {};
  final Map<String, DateTime> _computedCacheTimestamp = {};
  static const Duration _computedCacheExpiry = Duration(minutes: 2);

  /// Get inventory item from cache
  InventoryItem? getInventoryItem(String id) {
    return _inventoryCache[id];
  }

  /// Cache inventory item
  void cacheInventoryItem(InventoryItem item) {
    _inventoryCache[item.id] = item;
  }

  /// Cache inventory list
  void cacheInventoryList(List<InventoryItem> items) {
    _inventoryListCache = items;
    _inventoryCacheTimestamp = DateTime.now();
    // Update individual item cache
    for (var item in items) {
      _inventoryCache[item.id] = item;
    }
  }

  /// Get cached inventory list if still valid
  List<InventoryItem>? getCachedInventoryList() {
    if (_inventoryListCache == null) return null;
    if (_inventoryCacheTimestamp == null) return null;
    
    final age = DateTime.now().difference(_inventoryCacheTimestamp!);
    if (age > _cacheExpiry) {
      _inventoryListCache = null;
      _inventoryCacheTimestamp = null;
      return null;
    }
    
    return _inventoryListCache;
  }

  /// Get product from cache
  Product? getProduct(String id) {
    return _productCache[id];
  }

  /// Cache product
  void cacheProduct(Product product) {
    _productCache[product.id] = product;
  }

  /// Cache product list
  void cacheProductList(List<Product> products) {
    _productListCache = products;
    _productCacheTimestamp = DateTime.now();
    // Update individual product cache
    for (var product in products) {
      _productCache[product.id] = product;
    }
  }

  /// Get cached product list if still valid
  List<Product>? getCachedProductList() {
    if (_productListCache == null) return null;
    if (_productCacheTimestamp == null) return null;
    
    final age = DateTime.now().difference(_productCacheTimestamp!);
    if (age > _cacheExpiry) {
      _productListCache = null;
      _productCacheTimestamp = null;
      return null;
    }
    
    return _productListCache;
  }

  /// Cache computed value
  void cacheComputed(String key, dynamic value) {
    _computedCache[key] = value;
    _computedCacheTimestamp[key] = DateTime.now();
  }

  /// Get cached computed value
  T? getCachedComputed<T>(String key) {
    final timestamp = _computedCacheTimestamp[key];
    if (timestamp == null) return null;
    
    final age = DateTime.now().difference(timestamp);
    if (age > _computedCacheExpiry) {
      _computedCache.remove(key);
      _computedCacheTimestamp.remove(key);
      return null;
    }
    
    return _computedCache[key] as T?;
  }

  /// Invalidate inventory cache
  void invalidateInventoryCache() {
    _inventoryCache.clear();
    _inventoryListCache = null;
    _inventoryCacheTimestamp = null;
    _computedCache.clear();
    _computedCacheTimestamp.clear();
    LoggingService.info('Inventory cache invalidated');
  }

  /// Invalidate product cache
  void invalidateProductCache() {
    _productCache.clear();
    _productListCache = null;
    _productCacheTimestamp = null;
    _computedCache.clear();
    _computedCacheTimestamp.clear();
    LoggingService.info('Product cache invalidated');
  }

  /// Invalidate specific inventory item from cache
  void invalidateInventoryItem(String id) {
    _inventoryCache.remove(id);
    _inventoryListCache = _inventoryListCache
        ?.where((item) => item.id != id)
        .toList();
    _computedCache.clear();
    _computedCacheTimestamp.clear();
    LoggingService.info('Inventory item $id removed from cache');
  }

  /// Invalidate specific product from cache
  void invalidateProduct(String id) {
    _productCache.remove(id);
    _productListCache = _productListCache
        ?.where((product) => product.id != id)
        .toList();
    _computedCache.clear();
    _computedCacheTimestamp.clear();
    LoggingService.info('Product $id removed from cache');
  }

  /// Clear all caches
  void clearAll() {
    invalidateInventoryCache();
    invalidateProductCache();
    _computedCache.clear();
    _computedCacheTimestamp.clear();
    LoggingService.info('All caches cleared');
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'inventoryItems': _inventoryCache.length,
      'products': _productCache.length,
      'computedValues': _computedCache.length,
      'inventoryListCached': _inventoryListCache != null,
      'productListCached': _productListCache != null,
    };
  }
}

