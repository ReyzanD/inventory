import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'dart:async';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../models/inventory_notification.dart';
import '../models/inventory_transaction.dart';
import '../services/inventory_service.dart';
import '../services/logging_service.dart';
import '../services/audit_service.dart';
import '../services/inventory_service_interface.dart';
import '../services/cache_service.dart';
import '../services/service_locator.dart';
import '../utils/list_extensions.dart';
import '../utils/inventory_reduction_helper.dart';
import '../utils/unit_converter.dart';
import '../constants.dart';

class InventoryProvider extends ChangeNotifier {
  final IInventoryService _inventoryService;
  final AuditService _auditService = AuditService();
  final CacheService _cacheService;

  // Public constructor for normal use
  InventoryProvider()
    : _inventoryService = InventoryService(),
      _cacheService = locator<CacheService>();

  // Named constructor for testing purposes to inject mock services
  InventoryProvider.forTesting(IInventoryService inventoryService)
    : _inventoryService = inventoryService,
      _cacheService = CacheService();
  List<InventoryItem> _inventoryItems = [];
  List<Product> _products = [];

  List<InventoryItem> get inventoryItems => _inventoryItems;
  List<Product> get products => _products;
  List<InventoryNotification> _notifications = [];
  List<InventoryNotification> get notifications => _notifications;

  // Loading states
  bool _isLoadingInventory = false;
  String? _inventoryError;
  bool _isLoadingProducts = false;
  String? _productsError;
  bool _isLoadingNotifications = false;

  bool get isLoadingInventory => _isLoadingInventory;
  String? get inventoryError => _inventoryError;
  bool get isLoadingProducts => _isLoadingProducts;
  String? get productsError => _productsError;
  bool get isLoadingNotifications => _isLoadingNotifications;

  // Initialize data
  Future<void> init() async {
    await _inventoryService.init();
    await loadInventoryItems();
    await loadProducts();
    await checkNotifications();
  }

  // Track operations that are in progress to avoid conflicts with mouse tracker
  bool _isLoadingInventoryOperation = false;
  bool _isLoadingProductsOperation = false;
  bool _isLoadingNotificationsOperation = false;

  // Debouncing variables to prevent multiple rapid notifications
  Timer? _inventoryNotificationTimer;
  Timer? _productsNotificationTimer;
  Timer? _notificationsNotificationTimer;

  // Safe notification method to debounce UI updates and prevent mouse tracking conflicts
  void _safeNotifyListeners(String operation) {
    // Schedule notification after current frame to avoid conflicts with mouse tracking
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduleNotification(operation);
    });
  }

  // Schedule notification with debouncing
  void _scheduleNotification(String operation) {
    switch (operation) {
      case 'inventory':
        _inventoryNotificationTimer?.cancel();
        _inventoryNotificationTimer = Timer(Duration(milliseconds: 250), () {
          // Wait for next frame to ensure semantics update is complete
          SchedulerBinding.instance.addPostFrameCallback((_) {
            // Wait one more frame to ensure semantics is fully updated
            SchedulerBinding.instance.addPostFrameCallback((_) {
              // Double check phase after frame
              final phase = SchedulerBinding.instance.schedulerPhase;
              if (phase != SchedulerPhase.transientCallbacks &&
                  phase != SchedulerPhase.midFrameMicrotasks &&
                  phase != SchedulerPhase.persistentCallbacks) {
                try {
                  notifyListeners();
                } catch (e) {
                  // If there's an error during notification (like during disposal), catch it silently
                  LoggingService.warning('Error notifying listeners: $e');
                }
              }
              _inventoryNotificationTimer = null;
            });
          });
        });
        break;
      case 'products':
        _productsNotificationTimer?.cancel();
        _productsNotificationTimer = Timer(Duration(milliseconds: 250), () {
          // Wait for next frame to ensure semantics update is complete
          SchedulerBinding.instance.addPostFrameCallback((_) {
            // Wait one more frame to ensure semantics is fully updated
            SchedulerBinding.instance.addPostFrameCallback((_) {
              // Double check phase after frame
              final phase = SchedulerBinding.instance.schedulerPhase;
              if (phase != SchedulerPhase.transientCallbacks &&
                  phase != SchedulerPhase.midFrameMicrotasks &&
                  phase != SchedulerPhase.persistentCallbacks) {
                try {
                  notifyListeners();
                } catch (e) {
                  // If there's an error during notification (like during disposal), catch it silently
                  LoggingService.warning('Error notifying listeners: $e');
                }
              }
              _productsNotificationTimer = null;
            });
          });
        });
        break;
      case 'notifications':
        _notificationsNotificationTimer?.cancel();
        _notificationsNotificationTimer = Timer(Duration(milliseconds: 250), () {
          // Wait for next frame to ensure semantics update is complete
          SchedulerBinding.instance.addPostFrameCallback((_) {
            // Wait one more frame to ensure semantics is fully updated
            SchedulerBinding.instance.addPostFrameCallback((_) {
              // Double check phase after frame
              final phase = SchedulerBinding.instance.schedulerPhase;
              if (phase != SchedulerPhase.transientCallbacks &&
                  phase != SchedulerPhase.midFrameMicrotasks &&
                  phase != SchedulerPhase.persistentCallbacks) {
                try {
                  notifyListeners();
                } catch (e) {
                  // If there's an error during notification (like during disposal), catch it silently
                  LoggingService.warning('Error notifying listeners: $e');
                }
              }
              _notificationsNotificationTimer = null;
            });
          });
        });
        break;
    }
  }

  // Check for notifications (low stock, expiry, etc.)
  Future<void> checkNotifications() async {
    if (_isLoadingNotificationsOperation)
      return; // Prevent concurrent operations
    _isLoadingNotificationsOperation = true;

    _isLoadingNotifications = true;
    _safeNotifyListeners('notifications');
    try {
      // Check for low stock items
      final lowStockNotifications = _checkLowStockItems();

      // Check for expiry items
      final expiryNotifications = _checkExpiryItems();

      // Combine all notifications
      _notifications = [...lowStockNotifications, ...expiryNotifications];
    } catch (e) {
      LoggingService.severe('Error checking notifications: $e');
    } finally {
      _isLoadingNotifications = false;
      // Use safe notification to avoid conflicts with mouse updates
      _safeNotifyListeners('notifications');
      _isLoadingNotificationsOperation = false;
    }
  }

  // Check for expiry items
  List<InventoryNotification> _checkExpiryItems() {
    List<InventoryNotification> notifications = [];
    final now = DateTime.now();
    const warningDays = 7; // Alert 7 days before expiry

    for (final item in _inventoryItems) {
      if (item.expiryDate != null) {
        final daysToExpiry = item.expiryDate!.difference(now).inDays;

        // Alert if item expires within the warning period
        if (daysToExpiry >= 0 && daysToExpiry <= warningDays) {
          final notification = InventoryNotification.expiry(
            id: 'expiry_${item.id}_${DateTime.now().millisecondsSinceEpoch}',
            itemName: item.name,
            expiryDate: item.expiryDate!,
          );
          notifications.add(notification);
        } else if (item.expiryDate!.isBefore(now)) {
          // Alert if item is already expired
          final notification = InventoryNotification.expiry(
            id: 'expired_${item.id}_${DateTime.now().millisecondsSinceEpoch}',
            itemName: item.name,
            expiryDate: item.expiryDate!,
          );
          notifications.add(notification);
        }
      }
    }

    return notifications;
  }

  // Check for low stock items
  List<InventoryNotification> _checkLowStockItems() {
    List<InventoryNotification> notifications = [];

    for (final item in _inventoryItems) {
      // Use item-specific low stock threshold
      if (item.quantity <= item.lowStockThreshold) {
        final notification = InventoryNotification.lowStock(
          id: 'low_stock_${item.id}_${DateTime.now().millisecondsSinceEpoch}',
          itemName: item.name,
          currentQuantity: item.quantity,
          unit: item.unit,
          threshold: item.lowStockThreshold,
        );
        notifications.add(notification);
      }
    }

    return notifications;
  }

  // Track an inventory transaction
  Future<void> addTransaction({
    required String inventoryItemId,
    required String itemName,
    required TransactionType type,
    required double quantity,
    required String unit,
    String? reason,
    String? userId,
  }) async {
    // Use AuditService to log the transaction
    await _auditService.logTransaction(
      inventoryItemId: inventoryItemId,
      itemName: itemName,
      type: type,
      quantity: quantity,
      unit: unit,
      reason: reason ?? 'Transaction logged',
      userId: userId ?? AppConstants.defaultUserId,
    );
    LoggingService.info(
      'Transaction: $type $quantity $unit of $itemName (ID: $inventoryItemId)',
    );
  }

  // Inventory Items
  Future<void> loadInventoryItems({bool forceRefresh = false}) async {
    if (_isLoadingInventoryOperation) return; // Prevent concurrent operations
    _isLoadingInventoryOperation = true;

    // Check cache first if not forcing refresh
    if (!forceRefresh) {
      final cachedItems = _cacheService.getCachedInventoryList();
      if (cachedItems != null && cachedItems.isNotEmpty) {
        _inventoryItems = cachedItems;
        _isLoadingInventory = false;
        _inventoryError = null;
        _safeNotifyListeners('inventory');
        _isLoadingInventoryOperation = false;
        LoggingService.info(
          'Loaded ${_inventoryItems.length} inventory items from cache',
        );
        return;
      }
    }

    _isLoadingInventory = true;
    _inventoryError = null;
    _safeNotifyListeners('inventory');
    try {
      _inventoryItems = await _inventoryService.getAllInventoryItems();
      // Cache the results
      _cacheService.cacheInventoryList(_inventoryItems);
      // Schedule notifications check after frame to avoid semantics conflicts
      // This prevents rebuild during layout when items are added (with or without expiry date)
      SchedulerBinding.instance.addPostFrameCallback((_) {
        Future.delayed(Duration(milliseconds: 150), () {
          checkNotifications();
        });
      });
      LoggingService.info(
        'Loaded ${_inventoryItems.length} inventory items from database',
      );
    } catch (e) {
      _inventoryError = e.toString();
      LoggingService.severe('Error loading inventory items: $e');
      rethrow;
    } finally {
      _isLoadingInventory = false;
      _safeNotifyListeners('inventory');
      _isLoadingInventoryOperation = false;
    }
  }

  Future<void> addInventoryItem(InventoryItem item) async {
    try {
      await _inventoryService.addInventoryItem(item);
      // Invalidate cache and refresh
      _cacheService.invalidateInventoryCache();
      await loadInventoryItems(forceRefresh: true); // Refresh the list

      // Log transaction for audit trail
      await _auditService.logTransaction(
        inventoryItemId: item.id,
        itemName: item.name,
        type: TransactionType.addition,
        quantity: item.quantity,
        unit: item.unit,
        reason: 'Item added to inventory',
        userId: AppConstants
            .defaultUserId, // In a real app, this would be the actual user ID
      );
    } catch (e) {
      LoggingService.severe('Error adding inventory item: $e');
      rethrow; // Re-throw to be handled by UI layer
    }
  }

  Future<void> updateInventoryItem(
    InventoryItem item, {
    bool skipTransactionLog = false,
  }) async {
    try {
      // Get the original item to determine the quantity change
      final originalItem = _inventoryItems.firstWhere(
        (i) => i.id == item.id,
        orElse: () => item,
      );
      // Invalidate cache for this item
      _cacheService.invalidateInventoryItem(item.id);
      final quantityDifference = item.quantity - originalItem.quantity;

      await _inventoryService.updateInventoryItem(item);
      await loadInventoryItems(forceRefresh: true); // Refresh the list

      // Log transaction for audit trail (skip if already logged, e.g., from inventory reduction)
      if (!skipTransactionLog && quantityDifference != 0) {
        final transactionType = quantityDifference > 0
            ? TransactionType.addition
            : TransactionType.deduction;
        await _auditService.logTransaction(
          inventoryItemId: item.id,
          itemName: item.name,
          type: transactionType,
          quantity: quantityDifference.abs(),
          unit: item.unit,
          reason: 'Item updated',
          userId: AppConstants
              .defaultUserId, // In a real app, this would be the actual user ID
        );
      }
    } catch (e) {
      LoggingService.severe('Error updating inventory item: $e');
      rethrow; // Re-throw to be handled by UI layer
    }
  }

  Future<void> deleteInventoryItem(String id) async {
    try {
      final item = _inventoryItems.firstWhere(
        (i) => i.id == id,
        orElse: () => InventoryItem(
          id: id,
          name: 'Unknown',
          description: '',
          quantity: 0,
          unit: '',
          costPerUnit: 0,
          sellingPricePerUnit: 0,
          dateAdded: DateTime.now(),
          category: '',
        ),
      );

      await _inventoryService.deleteInventoryItem(id);
      // Invalidate cache and refresh
      _cacheService.invalidateInventoryItem(id);
      await loadInventoryItems(forceRefresh: true); // Refresh the list

      // Log transaction for audit trail (log as deduction of all remaining quantity)
      if (item.quantity > 0) {
        await _auditService.logTransaction(
          inventoryItemId: item.id,
          itemName: item.name,
          type: TransactionType.deduction,
          quantity: item.quantity,
          unit: item.unit,
          reason: 'Item deleted from inventory',
          userId: AppConstants
              .defaultUserId, // In a real app, this would be the actual user ID
        );
      }
    } catch (e) {
      LoggingService.severe('Error deleting inventory item: $e');
      rethrow; // Re-throw to be handled by UI layer
    }
  }

  /// Menambahkan stok ke item inventory yang sudah ada
  /// [itemId] ID dari item yang akan ditambahkan stoknya
  /// [quantityToAdd] Jumlah stok yang akan ditambahkan
  /// [reason] Alasan penambahan stok (opsional)
  Future<void> addStockToItem(
    String itemId,
    double quantityToAdd, {
    String? reason,
  }) async {
    if (quantityToAdd <= 0) {
      throw ArgumentError('Jumlah stok yang ditambahkan harus lebih dari 0');
    }

    try {
      final item = _inventoryItems.firstWhere(
        (i) => i.id == itemId,
        orElse: () => throw Exception('Item tidak ditemukan'),
      );

      // Buat item baru dengan stok yang ditambahkan
      final updatedItem = InventoryItem(
        id: item.id,
        name: item.name,
        description: item.description,
        quantity: item.quantity + quantityToAdd,
        unit: item.unit,
        costPerUnit: item.costPerUnit,
        sellingPricePerUnit: item.sellingPricePerUnit,
        dateAdded: item.dateAdded,
        category: item.category,
        lowStockThreshold: item.lowStockThreshold,
        expiryDate: item.expiryDate,
      );

      // Update item di database
      await _inventoryService.updateInventoryItem(updatedItem);
      // Invalidate cache dan refresh
      _cacheService.invalidateInventoryItem(itemId);
      await loadInventoryItems(forceRefresh: true);

      // Log transaction untuk audit trail
      await _auditService.logTransaction(
        inventoryItemId: item.id,
        itemName: item.name,
        type: TransactionType.addition,
        quantity: quantityToAdd,
        unit: item.unit,
        reason: reason ?? 'Stok ditambahkan',
        userId: AppConstants.defaultUserId,
      );

      LoggingService.info(
        'Added $quantityToAdd ${item.unit} to ${item.name} (ID: $itemId)',
      );
    } catch (e) {
      LoggingService.severe('Error adding stock to item: $e');
      rethrow;
    }
  }

  // Products
  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (_isLoadingProductsOperation) return; // Prevent concurrent operations
    _isLoadingProductsOperation = true;

    // Check cache first if not forcing refresh
    if (!forceRefresh) {
      final cachedProducts = _cacheService.getCachedProductList();
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        _products = cachedProducts;
        _isLoadingProducts = false;
        _productsError = null;
        _safeNotifyListeners('products');
        _isLoadingProductsOperation = false;
        LoggingService.info('Loaded ${_products.length} products from cache');
        return;
      }
    }

    _isLoadingProducts = true;
    _productsError = null;
    _safeNotifyListeners('products');
    try {
      _products = await _inventoryService.getAllProducts();
      // Cache the results
      _cacheService.cacheProductList(_products);
      LoggingService.info('Loaded ${_products.length} products from database');
    } catch (e) {
      _productsError = e.toString();
      LoggingService.severe('Error loading products: $e');
      rethrow;
    } finally {
      _isLoadingProducts = false;
      _safeNotifyListeners('products');
      _isLoadingProductsOperation = false;
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      await _inventoryService.addProduct(product);
      // Invalidate cache and refresh
      _cacheService.invalidateProductCache();
      await loadProducts(forceRefresh: true); // Refresh the list
    } catch (e) {
      LoggingService.severe('Error adding product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _inventoryService.updateProduct(product);
      // Invalidate cache for this product
      _cacheService.invalidateProduct(product.id);
      await loadProducts(forceRefresh: true); // Refresh the list
    } catch (e) {
      LoggingService.severe('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _inventoryService.deleteProduct(id);
      // Invalidate cache and refresh
      _cacheService.invalidateProduct(id);
      await loadProducts(forceRefresh: true); // Refresh the list
    } catch (e) {
      LoggingService.severe('Error deleting product: $e');
      rethrow;
    }
  }

  // Find inventory item by ID
  InventoryItem? getInventoryItemById(String id) {
    try {
      return _inventoryItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  // Calculate COGS for a product
  double calculateProductCogs(String productId) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Create a map of inventory items for quick lookup
      final inventoryMap = _inventoryItems.toMapById();

      return product.calculateCogs(inventoryMap);
    } catch (e) {
      // Product not found
      return 0.0;
    }
  }

  // Check if there's enough inventory for a product
  bool hasEnoughInventoryForProduct(String productId) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Create a map of inventory items for quick lookup
      final inventoryMap = _inventoryItems.toMapById();

      return product.hasEnoughInventory(inventoryMap);
    } catch (e) {
      // Product not found
      return false;
    }
  }

  // Reduce inventory after selling a product
  Future<void> reduceInventoryForSoldProduct(String productId) async {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Process each component reduction
      for (final component in product.components) {
        try {
          final item = _inventoryItems.firstWhere(
            (i) => i.id == component.inventoryItemId,
          );

          final updatedItem =
              await InventoryReductionHelper.processComponentReduction(
                item: item,
                component: component,
                productName: product.name,
                auditService: _auditService,
              );

          if (updatedItem != null) {
            // Skip transaction log since it's already logged in processComponentReduction
            await updateInventoryItem(updatedItem, skipTransactionLog: true);
          }
        } catch (e) {
          // Item not found, continue to next component
          continue;
        }
      }
    } catch (e) {
      // Product not found, do nothing
      return;
    }
  }

  // Reduce inventory after selling a product with specific quantity
  Future<void> reduceInventoryForSoldProductWithQuantity(
    String productId,
    int quantity,
  ) async {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Process each component reduction with quantity multiplier
      for (final component in product.components) {
        try {
          final item = _inventoryItems.firstWhere(
            (i) => i.id == component.inventoryItemId,
          );

          // Calculate total quantity needed for all units sold
          final totalQuantityNeeded = component.quantityNeeded * quantity;

          // Create a new component with multiplied quantity
          final adjustedComponent = ProductComponent(
            inventoryItemId: component.inventoryItemId,
            quantityNeeded: totalQuantityNeeded,
            unit: component.unit,
          );

          final updatedItem =
              await InventoryReductionHelper.processComponentReduction(
                item: item,
                component: adjustedComponent,
                productName: product.name,
                auditService: _auditService,
              );

          if (updatedItem != null) {
            // Skip transaction log since it's already logged in processComponentReduction
            await updateInventoryItem(updatedItem, skipTransactionLog: true);
          }
        } catch (e) {
          // Item not found, continue to next component
          continue;
        }
      }
    } catch (e) {
      // Product not found, do nothing
      return;
    }
  }

  // Process imported POS transactions to update inventory
  Future<Map<String, int>> processImportedPosTransactions(
    List<dynamic> transactions,
  ) async {
    int processedCount = 0;
    int errorCount = 0;

    for (final transaction in transactions) {
      try {
        for (final item in transaction.items) {
          try {
            // Reduce inventory for each sold item with quantity
            await reduceInventoryForSoldProductWithQuantity(
              item.productId,
              item.quantity,
            );
            processedCount++;
          } catch (e) {
            LoggingService.warning(
              'Error processing item ${item.productId}: $e',
            );
            errorCount++;
          }
        }
      } catch (e) {
        LoggingService.warning('Error processing transaction: $e');
        errorCount++;
      }
    }

    // Refresh inventory after processing
    await loadInventoryItems();

    return {'processed': processedCount, 'errors': errorCount};
  }

  // Restore inventory when a transaction is cancelled/undone
  Future<void> restoreInventoryForCancelledTransaction(
    String productId,
    int quantity,
  ) async {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Process each component restoration with quantity multiplier
      for (final component in product.components) {
        try {
          final item = _inventoryItems.firstWhere(
            (i) => i.id == component.inventoryItemId,
          );

          // Calculate total quantity to restore for all units
          final totalQuantityToRestore = component.quantityNeeded * quantity;

          // Calculate amount to restore (with unit conversion)
          final conversionFactor = UnitConverter.getConversionFactor(
            item.unit,
            component.unit,
          );
          final amountToRestore = totalQuantityToRestore / conversionFactor;

          // Create updated item with restored quantity
          final restoredItem = InventoryItem(
            id: item.id,
            name: item.name,
            description: item.description,
            quantity: item.quantity + amountToRestore,
            unit: item.unit,
            costPerUnit: item.costPerUnit,
            sellingPricePerUnit: item.sellingPricePerUnit,
            dateAdded: item.dateAdded,
            category: item.category,
            lowStockThreshold: item.lowStockThreshold,
            expiryDate: item.expiryDate,
          );

          // Log restoration transaction
          await _auditService.logTransaction(
            inventoryItemId: item.id,
            itemName: item.name,
            type: TransactionType.addition,
            quantity: amountToRestore,
            unit: item.unit,
            reason: 'Transaction cancelled: $productId',
            userId: AppConstants.defaultUserId,
          );

          // Update inventory item (skip transaction log since we already logged it)
          await updateInventoryItem(restoredItem, skipTransactionLog: true);
        } catch (e) {
          // Item not found, continue to next component
          continue;
        }
      }
    } catch (e) {
      // Product not found, do nothing
      LoggingService.warning(
        'Error restoring inventory for product $productId: $e',
      );
      return;
    }
  }

  @override
  void dispose() {
    // Cancel all timers to prevent notifications after disposal
    _inventoryNotificationTimer?.cancel();
    _productsNotificationTimer?.cancel();
    _notificationsNotificationTimer?.cancel();
    super.dispose();
  }

  // Removed _getConversionFactor - using InventoryReductionHelper instead

  // Methods for backup/restore functionality
  List<InventoryItem> getExportableInventoryItems() {
    return List.from(_inventoryItems);
  }

  List<Product> getExportableProducts() {
    return List.from(_products);
  }

  Future<void> importInventoryItems(List<InventoryItem> items) async {
    for (final item in items) {
      try {
        // Check if item already exists (by ID)
        final existingItem = _inventoryItems.firstWhere(
          (i) => i.id == item.id,
          orElse: () => item, // If not found, return the imported item
        );

        if (existingItem.id == item.id) {
          // Item exists, update it
          await _inventoryService.updateInventoryItem(item);
        } else {
          // Item doesn't exist, add it
          await _inventoryService.addInventoryItem(item);
        }
      } catch (e) {
        // If firstWhere doesn't find an item, it throws an error
        // This means item doesn't exist, so we add it
        await _inventoryService.addInventoryItem(item);
      }
    }
    // Refresh the list after import
    await loadInventoryItems();
  }

  Future<void> importProducts(List<Product> products) async {
    for (final product in products) {
      try {
        // Check if product already exists (by ID)
        final existingProduct = _products.firstWhere(
          (p) => p.id == product.id,
          orElse: () => product, // If not found, return the imported product
        );

        if (existingProduct.id == product.id) {
          // Product exists, update it
          await _inventoryService.updateProduct(product);
        } else {
          // Product doesn't exist, add it
          await _inventoryService.addProduct(product);
        }
      } catch (e) {
        // If firstWhere doesn't find a product, it throws an error
        // This means product doesn't exist, so we add it
        await _inventoryService.addProduct(product);
      }
    }
    // Refresh the list after import
    await loadProducts();
  }
}
