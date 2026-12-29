import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'dart:async';
import '../models/inventory_item.dart';
import '../models/extensions/inventory_item_extensions.dart';
import '../models/product.dart';
import '../models/inventory_notification.dart';
import '../models/inventory_transaction.dart';
import '../models/waste_event.dart';
import '../services/inventory_service.dart';
import '../services/waste_service.dart';
import '../services/logging_service.dart';
import '../services/audit_service.dart';
import '../services/inventory_service_interface.dart';
import '../services/notification_preference_service.dart';
import '../services/cache_service.dart';
import '../services/service_locator.dart';
import '../services/local_database_service.dart';
import '../utils/currency_utils.dart';
import '../utils/list_extensions.dart';
import '../utils/inventory_reduction_helper.dart';
import '../utils/unit_converter.dart';
import '../constants.dart';

class InventoryProvider extends ChangeNotifier {
  final IInventoryService _inventoryService;
  final AuditService _auditService = AuditService();
  final CacheService _cacheService;
  final LocalDatabaseService _localService = LocalDatabaseService.shared;
  final NotificationPreferenceService _notificationPreferences;
  final WasteService _wasteService = WasteService();

  /// Status baca/dismiss notifikasi; hanya ID yang disimpan di preferensi.
  Set<String> _readNotificationIds = <String>{};
  Set<String> _dismissedNotificationIds = <String>{};
  bool _isRefreshingNotifications = false;

  // Public constructor for normal use
  InventoryProvider({NotificationPreferenceService? notificationPreferences})
    : _inventoryService = InventoryService(),
      _notificationPreferences =
          notificationPreferences ?? NotificationPreferenceService(),
      _cacheService = locator<CacheService>();

  // Named constructor for testing purposes to inject mock services
  InventoryProvider.forTesting(
    IInventoryService inventoryService, {
    NotificationPreferenceService? notificationPreferences,
  }) : _inventoryService = inventoryService,
       _notificationPreferences =
           notificationPreferences ?? NotificationPreferenceService(),
       _cacheService = CacheService();
  List<InventoryItem> _inventoryItems = [];
  List<Product> _products = [];
  List<Product> _archivedProducts = [];

  List<InventoryItem> get inventoryItems => _inventoryItems;
  List<Product> get products => _products;

  /// Produk yang diarsipkan (soft delete). Resep dan riwayat penjualannya
  /// masih tersimpan dan bisa dipulihkan.
  List<Product> get archivedProducts => _archivedProducts;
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
    // Status baca notifikasi disimpan di preferensi. Jangan tahan startup
    // menunggunya; daftar diperbarui sendiri setelah preferensi selesai dibaca.
    unawaited(checkNotifications());
  }

  // Track operations that are in progress to avoid conflicts with mouse tracker
  bool _isLoadingInventoryOperation = false;
  bool _isLoadingProductsOperation = false;

  // Muatan yang datang saat muatan lain sedang berjalan tidak boleh dibuang:
  // dulu permintaan refresh tepat setelah menyimpan produk baru bisa hilang,
  // sehingga produk baru tidak muncul sampai aplikasi dibuka ulang.
  bool _pendingInventoryRefresh = false;
  bool _pendingProductsRefresh = false;



  /// Mengirim notifikasi saat frame tidak sedang sibuk. Jika dipanggil di
  /// tengah frame, coba lagi setelah frame selesai — versi lama membuang
  /// notifikasi dalam kondisi itu, sehingga dashboard bisa tetap kosong
  /// setelah data selesai dimuat saat aplikasi dibuka.
  /// Binding jendela tidak selalu ada: unit test murni memakai provider tanpa
  /// widget tree, dan getter `instance` melempar error pada kondisi itu.
  SchedulerBinding? get _schedulerBinding {
    try {
      return SchedulerBinding.instance;
    } catch (_) {
      return null;
    }
  }

  void _notifyListenersSafely() {
    try {
      notifyListeners();
    } catch (e) {
      // Abaikan error saat provider sudah dibuang.
      LoggingService.warning('Error notifying listeners: $e');
    }
  }

  void _dispatchNotification() {
    final binding = _schedulerBinding;
    if (binding == null) {
      // Tanpa binding tidak ada frame untuk ditunggu: kirim langsung.
      _notifyListenersSafely();
      return;
    }

    final phase = binding.schedulerPhase;
    if (phase == SchedulerPhase.transientCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks ||
        phase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) => _dispatchNotification());
      // Pastikan frame berikutnya benar-benar dijalankan; tanpa ini callback
      // post-frame tidak pernah dieksekusi saat layar diam.
      binding.ensureVisualUpdate();
      return;
    }

    _notifyListenersSafely();
  }

  /// Kirim notifikasi segera. Bila dipanggil di tengah frame (build/layout),
  /// tunggu satu frame selesai supaya widget tidak dibangun ulang saat sibuk.
  /// Tidak ada timer atau jeda buatan: layar menerima data pada frame berikutnya.
  void _safeNotifyListeners(String operation) {
    _dispatchNotification();
  }

  /// Peringatan dari kondisi stok, kadaluarsa, dan margin saat ini.
  List<InventoryNotification> _generateNotifications() => [
    ..._checkProductMargins(),
    ..._checkLowStockItems(),
    ..._checkExpiryItems(),
  ];

  /// Hitung ulang peringatan memakai status baca/dismiss yang sudah di memori.
  /// Tidak menyentuh preferensi, jadi aman dipanggil setelah muat inventori.
  void _refreshNotificationsQuietly() {
    try {
      final generated = _generateNotifications();
      final generatedIds = generated.map((n) => n.id).toSet();
      _readNotificationIds.retainAll(generatedIds);
      _dismissedNotificationIds.retainAll(generatedIds);
      _notifications = generated
          .where((n) => !_dismissedNotificationIds.contains(n.id))
          .map((n) => n.copyWith(isRead: _readNotificationIds.contains(n.id)))
          .toList();
      _safeNotifyListeners('notifications');
    } catch (e) {
      LoggingService.severe('Error refreshing notifications: $e');
    }
  }

  // Check for notifications (low stock, expiry, etc.)
  Future<void> checkNotifications() async {
    _isLoadingNotifications = true;
    _safeNotifyListeners('notifications');
    try {
      final generated = _generateNotifications();

      // Status baca/dismiss hanya berlaku selama peringatan masih muncul.
      // Setelah stok pulih, ID dibuang agar peringatan berikutnya tampil lagi
      // sebagai belum dibaca.
      final generatedIds = generated.map((n) => n.id).toSet();
      _readNotificationIds = (await _notificationPreferences.loadReadIds())
          .intersection(generatedIds);
      _dismissedNotificationIds =
          (await _notificationPreferences.loadDismissedIds()).intersection(
            generatedIds,
          );
      await _notificationPreferences.saveReadIds(_readNotificationIds);
      await _notificationPreferences.saveDismissedIds(
        _dismissedNotificationIds,
      );

      _notifications = generated
          .where((n) => !_dismissedNotificationIds.contains(n.id))
          .map((n) => n.copyWith(isRead: _readNotificationIds.contains(n.id)))
          .toList();
    } catch (e) {
      LoggingService.severe('Error checking notifications: $e');
    } finally {
      _isLoadingNotifications = false;
      // Use safe notification to avoid conflicts with mouse updates
      _safeNotifyListeners('notifications');
    }
  }

  /// Memuat ulang stok dan produk dari database lalu menghitung peringatan.
  Future<void> refreshNotificationsFromDatabase() async {
    if (_isRefreshingNotifications) return;
    _isRefreshingNotifications = true;
    try {
      await loadInventoryItems();
      await loadProducts();
    } finally {
      _isRefreshingNotifications = false;
    }
  }

  /// Tandai satu notifikasi sudah dibaca dan simpan statusnya.
  Future<void> markNotificationRead(String id) async {
    _readNotificationIds.add(id);
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    _safeNotifyListeners('notifications');
    await _notificationPreferences.saveReadIds(_readNotificationIds);
  }

  /// Sembunyikan satu notifikasi dan simpan statusnya.
  Future<void> dismissNotification(String id) async {
    _dismissedNotificationIds.add(id);
    _readNotificationIds.remove(id);
    _notifications = _notifications.where((n) => n.id != id).toList();
    _safeNotifyListeners('notifications');
    await _notificationPreferences.saveDismissedIds(
      _dismissedNotificationIds,
    );
    await _notificationPreferences.saveReadIds(_readNotificationIds);
  }

  /// Tandai semua notifikasi yang tampil sebagai sudah dibaca.
  Future<void> markAllNotificationsRead() async {
    _readNotificationIds.addAll(_notifications.map((n) => n.id));
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    _safeNotifyListeners('notifications');
    await _notificationPreferences.saveReadIds(_readNotificationIds);
  }

  /// Produk beresep yang harga jualnya sama atau di bawah HPP, jadi tidak
  /// pernah menyumbang laba (dan tak bisa menutup target keuntungan).
  List<InventoryNotification> _checkProductMargins() {
    final notifications = <InventoryNotification>[];

    for (final product in _products) {
      if (product.components.isEmpty) continue;

      final cogs = calculateProductCogs(product.id);
      if (cogs <= 0) continue;
      if (product.sellingPrice - cogs > 0) continue;

      notifications.add(
        InventoryNotification.lowMargin(
          id: 'margin_${product.id}',
          productName: product.name,
          sellingPrice: product.sellingPrice,
          cogs: cogs,
        ),
      );
    }

    return notifications;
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
            // ID stabil agar status baca/dismiss bertahan antar pengecekan.
            id: 'expiry_${item.id}',
            itemName: item.name,
            expiryDate: item.expiryDate!,
          );
          notifications.add(notification);
        } else if (item.expiryDate!.isBefore(now)) {
          // Alert if item is already expired
          final notification = InventoryNotification.expiry(
            id: 'expired_${item.id}',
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
      // Satu definisi stok rendah untuk seluruh aplikasi.
      if (item.isLowStock) {
                  final notification = InventoryNotification.lowStock(
            // ID stabil agar status baca/dismiss bertahan antar pengecekan.
            id: 'low_stock_${item.id}',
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
    if (_isLoadingInventoryOperation) {
      if (forceRefresh) _pendingInventoryRefresh = true;
      return;
    }
    _isLoadingInventoryOperation = true;

    // Check cache first if not forcing refresh
    if (!forceRefresh) {
      final cachedItems = _cacheService.getCachedInventoryList();
      if (cachedItems != null && cachedItems.isNotEmpty) {
        _inventoryItems = cachedItems;
        _isLoadingInventory = false;
        _inventoryError = null;
        _safeNotifyListeners('inventory');
        _finishInventoryLoad();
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
      // Peringatan dihitung dari stok yang baru dimuat. Tidak perlu menunda
      // dengan frame/timer: itu membuat layar menunggu dan bisa memicu
      // perulangan muat ulang tanpa akhir.
      _refreshNotificationsQuietly();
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
      _finishInventoryLoad();
    }
  }

  void _finishInventoryLoad() {
    _isLoadingInventoryOperation = false;
    if (_pendingInventoryRefresh) {
      _pendingInventoryRefresh = false;
      unawaited(loadInventoryItems(forceRefresh: true));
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
      // Invalidate cache before refreshing to ensure fresh data
      _cacheService.invalidateInventoryCache();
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
          reason: 'Stok diperbarui',
          userId: AppConstants
              .defaultUserId, // In a real app, this would be the actual user ID
        );
      }
    } catch (e) {
      LoggingService.severe('Error updating inventory item: $e');
      rethrow; // Re-throw to be handled by UI layer
    }
  }

  /// Menyimpan hasil hitung fisik (stock opname).
  ///
  /// Hanya item yang ada di [countedQuantities] yang diproses; item lain
  /// dibiarkan apa adanya. Setiap selisih dicatat ke riwayat stok dengan
  /// alasan "Stock opname" agar bisa ditelusuri.
  Future<int> applyStockOpname(
    Map<String, double> countedQuantities, {
    String? note,
  }) async {
    if (countedQuantities.isEmpty) return 0;

    final trimmedNote = note?.trim() ?? '';
    final reason = trimmedNote.isEmpty
        ? 'Stock opname'
        : 'Stock opname: $trimmedNote';
    final updatedItems = <InventoryItem>[];
    final transactions = <InventoryTransaction>[];
    final timestamp = DateTime.now();

    try {
      for (final item in List<InventoryItem>.from(_inventoryItems)) {
        final counted = countedQuantities[item.id];
        if (counted == null) continue;
        if (counted < 0) {
          throw ArgumentError('Stok fisik tidak boleh negatif');
        }

        final difference = counted - item.quantity;
        if (difference.abs() < 0.0000001) continue;

        updatedItems.add(
          InventoryItem(
            id: item.id,
            name: item.name,
            description: item.description,
            quantity: counted,
            unit: item.unit,
            costPerUnit: item.costPerUnit,
            sellingPricePerUnit: item.sellingPricePerUnit,
            dateAdded: item.dateAdded,
            category: item.category,
            lowStockThreshold: item.lowStockThreshold,
            expiryDate: item.expiryDate,
            supplierId: item.supplierId,
          ),
        );
        transactions.add(
          InventoryTransaction(
            id: '${timestamp.microsecondsSinceEpoch}_opname_${updatedItems.length}',
            inventoryItemId: item.id,
            itemName: item.name,
            type: difference > 0
                ? TransactionType.addition
                : TransactionType.deduction,
            quantity: difference.abs(),
            unit: item.unit,
            reason: reason,
            timestamp: timestamp,
            userId: AppConstants.defaultUserId,
          ),
        );
      }

      if (updatedItems.isNotEmpty) {
        // Satu transaksi database: bila satu item gagal, tidak ada perubahan
        // yang tersimpan dan stok di UI tetap sesuai kondisi sebelumnya.
        await _commitInventoryAdjustments(updatedItems, transactions);
        for (final item in updatedItems) {
          _cacheService.invalidateInventoryItem(item.id);
        }
        _cacheService.invalidateInventoryCache();
        await loadInventoryItems(forceRefresh: true);
      }
    } catch (e) {
      LoggingService.severe('Error applying stock opname: $e');
      rethrow;
    }

    return updatedItems.length;
  }

  /// Menulis perubahan stok beserta riwayatnya secara atomik bila layanan
  /// mendukungnya. Implementasi uji lama tetap memakai jalur per item.
  Future<void> _commitInventoryAdjustments(
    List<InventoryItem> updatedItems,
    List<InventoryTransaction> transactions,
  ) async {
    final service = _inventoryService;
    if (service is IAtomicInventoryAdjuster) {
      final atomic = service as IAtomicInventoryAdjuster;
      await atomic.applyInventoryAdjustments(
        updatedItems: updatedItems,
        transactions: transactions,
      );
      return;
    }

    for (final item in updatedItems) {
      await service.updateInventoryItem(item);
    }
    for (final transaction in transactions) {
      await _auditService.logTransaction(
        inventoryItemId: transaction.inventoryItemId,
        itemName: transaction.itemName,
        type: transaction.type,
        quantity: transaction.quantity,
        unit: transaction.unit,
        reason: transaction.reason,
        userId: transaction.userId,
      );
    }
  }

  Future<InventoryItem?> _findInventoryItem(String id) async {
    try {
      return _inventoryItems.firstWhere((item) => item.id == id);
    } catch (_) {
      return _inventoryService.getInventoryItemById(id);
    }
  }

  /// Memotong stok untuk satu baris penjualan sebagai satu transaksi database.
  ///
  /// Berbeda dari [reduceInventoryForSoldProductWithQuantity], kegagalan
  /// komponen dilempar ke pemanggil. Pos memakai ini sebelum menyimpan
  /// transaksi, sehingga penjualan tidak pernah tersimpan tanpa potongan stok.
  Future<void> reduceInventoryForSale(
    String productId,
    int quantity, {
    String? variantId,
    List<String>? addOnIds,
  }) async {
    Product? product;
    try {
      product = _products.firstWhere((p) => p.id == productId);
    } catch (_) {
      product = await _inventoryService.getProductById(productId);
    }
    if (product == null) {
      // Item inventori yang dijual langsung (bukan lewat produk): kurangi
      // stok item itu sendiri sebanyak jumlah yang dijual.
      final directItem = await _findInventoryItem(productId);
      if (directItem == null) return; // Produk tanpa kaitan inventori.
      final amount = quantity.toDouble();
      if (amount <= 0) return;
      final timestamp = DateTime.now();
      final updated = InventoryReductionHelper.createReducedItem(
        directItem,
        amount,
      );
      final transaction = InventoryTransaction(
        id: '${timestamp.microsecondsSinceEpoch}_sale_direct',
        inventoryItemId: directItem.id,
        itemName: directItem.name,
        type: TransactionType.deduction,
        quantity: amount,
        unit: directItem.unit,
        reason: 'Sold directly: ${directItem.name}',
        timestamp: timestamp,
        userId: AppConstants.defaultUserId,
      );
      await _commitInventoryAdjustments([updated], [transaction]);
      _cacheService.invalidateInventoryItem(directItem.id);
      _cacheService.invalidateInventoryCache();
      await loadInventoryItems(forceRefresh: true);
      return;
    }

    final components = product.componentsForSale(
      variantId: variantId,
      addOnIds: addOnIds,
    );
    final updates = <String, InventoryItem>{};
    final transactions = <InventoryTransaction>[];
    final timestamp = DateTime.now();

    for (final component in components) {
      if (component.quantityNeeded <= 0) continue;

      final current =
          updates[component.inventoryItemId] ??
          await _findInventoryItem(component.inventoryItemId);
      if (current == null) {
        throw StateError(
          'Bahan untuk ${product.name} tidak ditemukan di inventori',
        );
      }

      final adjustedComponent = ProductComponent(
        inventoryItemId: component.inventoryItemId,
        quantityNeeded: component.quantityNeeded * quantity,
        unit: component.unit,
      );
      final amount = InventoryReductionHelper.calculateReductionAmount(
        current,
        adjustedComponent,
      );
      updates[current.id] = InventoryReductionHelper.createReducedItem(
        current,
        amount,
      );
      transactions.add(
        InventoryTransaction(
          id: '${timestamp.microsecondsSinceEpoch}_sale_${transactions.length}',
          inventoryItemId: current.id,
          itemName: current.name,
          type: TransactionType.deduction,
          quantity: amount,
          unit: current.unit,
          reason: 'Used in product: ${product.name}',
          timestamp: timestamp,
          userId: AppConstants.defaultUserId,
        ),
      );
    }

    if (updates.isEmpty) return;

    await _commitInventoryAdjustments(updates.values.toList(), transactions);
    for (final id in updates.keys) {
      _cacheService.invalidateInventoryItem(id);
    }
    _cacheService.invalidateInventoryCache();
    await loadInventoryItems(forceRefresh: true);
  }

  /// Catat limbah: stok dikurangi, harga pokok disalin saat kejadian, dan
  /// kejadian disimpan untuk laporan terpisah dari HPP penjualan.
  Future<WasteEvent> logWaste({
    required String inventoryItemId,
    required double quantity,
    required WasteReason reason,
    String? note,
    String recordedBy = '',
  }) async {
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError('Jumlah limbah harus lebih dari 0');
    }

    final item = await _findInventoryItem(inventoryItemId);
    if (item == null) {
      throw StateError('Item inventori tidak ditemukan');
    }
    if (quantity > item.quantity) {
      throw ArgumentError(
        'Jumlah limbah melebihi stok saat ini '
        '(${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit})',
      );
    }

    final event = WasteEvent(
      id: WasteService.newId(),
      inventoryItemId: item.id,
      itemName: item.name,
      quantity: quantity,
      unit: item.unit,
      reason: reason,
      note: (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      unitCost: item.costPerUnit,
      createdAt: DateTime.now(),
      recordedBy: recordedBy,
    );

    await _adjustItemStock(
      itemId: item.id,
      delta: -quantity,
      type: TransactionType.deduction,
      reason: 'Limbah: ${reason.name}'
          '${event.note == null ? '' : ' (${event.note})'}',
    );
    await _wasteService.insert(event);
    return event;
  }

  /// Terapkan limbah yang datang dari file shift kasir. Tiap ID hanya
  /// diterapkan satu kali supaya impor ulang tidak mengurangi stok lagi.
  Future<WasteApplyResult> applyWasteEventsFromHandoff(
    List<WasteEvent> events,
  ) async {
    var applied = 0;
    var skipped = 0;
    for (final event in events) {
      final exists = await _wasteService.exists(event.id);
      if (exists) {
        skipped++;
        continue;
      }
      final item = await _findInventoryItem(event.inventoryItemId);
      if (item == null) {
        // Barang sudah tidak ada: tetap simpan catatannya agar total laporan
        // tidak hilang, tetapi stok tidak bisa dikurangi.
        await _wasteService.insert(event.withAppliedAt(DateTime.now()));
        skipped++;
        continue;
      }
      final quantity = event.quantity > item.quantity
          ? item.quantity
          : event.quantity;
      if (quantity > 0) {
        await _adjustItemStock(
          itemId: item.id,
          delta: -quantity,
          type: TransactionType.deduction,
          reason: 'Limbah: ${event.reason.name}',
        );
      }
      await _wasteService.insert(event.withAppliedAt(DateTime.now()));
      applied++;
    }
    return WasteApplyResult(applied: applied, skipped: skipped);
  }

  Future<double> getWasteTotalCost({DateTime? start, DateTime? end}) =>
      _wasteService.totalCost(start: start, end: end);

  Future<List<WasteEvent>> getWasteEvents({DateTime? start, DateTime? end}) =>
      start != null && end != null
      ? _wasteService.getByDateRange(start, end)
      : _wasteService.getAll();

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
      // Remove immediately from in-memory state and invalidate list/item caches
      // so ProductComponentsWidget and Dashboard reflect the deletion right away,
      // even if a background loadInventoryItems() is currently in flight.
      _inventoryItems = _inventoryItems.where((i) => i.id != id).toList();
      _cacheService.invalidateInventoryCache();
      _safeNotifyListeners('inventory');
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
    if (!quantityToAdd.isFinite || quantityToAdd <= 0) {
      throw ArgumentError('Jumlah stok yang ditambahkan harus lebih dari 0');
    }

    await _adjustItemStock(
      itemId: itemId,
      delta: quantityToAdd,
      type: TransactionType.addition,
      reason: reason?.trim().isNotEmpty == true
          ? reason!.trim()
          : 'Stok ditambahkan',
    );
  }

  /// Kurangi stok item inventori secara manual (mis. kedaluwarsa, rusak, hilang).
  Future<void> deductStockFromItem(
    String itemId,
    double quantityToDeduct, {
    required String reason,
  }) async {
    if (!quantityToDeduct.isFinite || quantityToDeduct <= 0) {
      throw ArgumentError('Jumlah stok yang dikurangi harus lebih dari 0');
    }
    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError('Alasan pengurangan stok wajib diisi');
    }

    await _adjustItemStock(
      itemId: itemId,
      delta: -quantityToDeduct,
      type: TransactionType.deduction,
      reason: trimmedReason,
    );
  }

  Future<void> _adjustItemStock({
    required String itemId,
    required double delta,
    required TransactionType type,
    required String reason,
  }) async {
    try {
      final item = _inventoryItems.firstWhere(
        (i) => i.id == itemId,
        orElse: () => throw Exception('Item tidak ditemukan'),
      );

      final nextQuantity = item.quantity + delta;
      if (nextQuantity < 0) {
        throw ArgumentError(
          'Jumlah pengurangan melebihi stok saat ini '
          '(${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit})',
        );
      }

      final updatedItem = InventoryItem(
        id: item.id,
        name: item.name,
        description: item.description,
        quantity: nextQuantity,
        unit: item.unit,
        costPerUnit: item.costPerUnit,
        sellingPricePerUnit: item.sellingPricePerUnit,
        dateAdded: item.dateAdded,
        category: item.category,
        lowStockThreshold: item.lowStockThreshold,
        expiryDate: item.expiryDate,
        supplierId: item.supplierId,
      );

      await _inventoryService.updateInventoryItem(updatedItem);
      _cacheService.invalidateInventoryItem(itemId);
      await loadInventoryItems(forceRefresh: true);

      await _auditService.logTransaction(
        inventoryItemId: item.id,
        itemName: item.name,
        type: type,
        quantity: delta.abs(),
        unit: item.unit,
        reason: reason,
        userId: AppConstants.defaultUserId,
      );

      LoggingService.info(
        '${type == TransactionType.addition ? 'Added' : 'Deducted'} ${delta.abs()} ${item.unit} ${type == TransactionType.addition ? 'to' : 'from'} ${item.name} (ID: $itemId)',
      );
    } catch (e) {
      LoggingService.severe('Error adjusting stock for item: $e');
      rethrow;
    }
  }

  // Products
  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (_isLoadingProductsOperation) {
      if (forceRefresh) _pendingProductsRefresh = true;
      return;
    }
    _isLoadingProductsOperation = true;

    // Check cache first if not forcing refresh
    if (!forceRefresh) {
      final cachedProducts = _cacheService.getCachedProductList();
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        _products = cachedProducts;
        _isLoadingProducts = false;
        _productsError = null;
        _safeNotifyListeners('products');
        _finishProductsLoad();
        LoggingService.info('Loaded ${_products.length} products from cache');
        return;
      }
    }

    _isLoadingProducts = true;
    _productsError = null;
    _safeNotifyListeners('products');
    try {
      final allProducts = await _inventoryService.getAllProducts();
      _products = allProducts.where((p) => !p.isArchived).toList();
      _archivedProducts = allProducts.where((p) => p.isArchived).toList();
      // Cache the results
      _cacheService.cacheProductList(_products);
      LoggingService.info(
        'Loaded ${_products.length} products '
        '(+${_archivedProducts.length} archived) from database',
      );
    } catch (e) {
      _productsError = e.toString();
      LoggingService.severe('Error loading products: $e');
      rethrow;
    } finally {
      _isLoadingProducts = false;
      _safeNotifyListeners('products');
      _finishProductsLoad();
    }
  }

  void _finishProductsLoad() {
    _isLoadingProductsOperation = false;
    if (_pendingProductsRefresh) {
      _pendingProductsRefresh = false;
      unawaited(loadProducts(forceRefresh: true));
    }
  }

  Future<void> addProduct(Product product, {bool alsoAddToPos = true}) async {
    try {
      await _inventoryService.addProduct(product);

      // If alsoAddToPos is true, also add to POS products table
      if (alsoAddToPos) {
        try {
          final posProductService = await _localService.posProductService;
          // Check if product already exists in POS products
          final existing = await posProductService.getPosProductById(
            product.id,
          );
          if (existing == null) {
            // Only add if it doesn't exist (to avoid duplicates)
            await posProductService.insertPosProduct(product);
            LoggingService.info(
              'Product ${product.name} automatically added to POS system',
            );
          } else {
            // Product already exists - update it to ensure it's current
            await posProductService.updatePosProduct(product);
            LoggingService.info(
              'Product ${product.name} already exists in POS system, updated',
            );
          }
        } catch (e) {
          // Log but don't fail the main operation if POS add fails
          LoggingService.warning('Failed to add product to POS system: $e');
        }
      }

      // Invalidate cache and refresh
      _cacheService.invalidateProductCache();
      await loadProducts(forceRefresh: true); // Refresh the list
    } catch (e) {
      LoggingService.severe('Error adding product: $e');
      rethrow;
    }
  }

  /// Soft delete: produk disembunyikan dari daftar produk dan POS, tetapi
  /// resep serta riwayat penjualannya tetap tersimpan.
  Future<void> archiveProduct(String id) async {
    try {
      await _inventoryService.setProductArchived(id, DateTime.now());

      // Produk terarsip tidak boleh bisa dijual lagi.
      try {
        final posProductService = await _localService.posProductService;
        final existing = await posProductService.getPosProductById(id);
        if (existing != null) {
          await posProductService.deletePosProduct(id);
        }
      } catch (e) {
        LoggingService.warning(
          'Failed to remove archived product from POS: $e',
        );
      }

      _cacheService.invalidateProduct(id);
      await loadProducts(forceRefresh: true);
    } catch (e) {
      LoggingService.severe('Error archiving product: $e');
      rethrow;
    }
  }

  /// Memulihkan produk terarsip dan mengembalikannya ke POS.
  Future<void> restoreProduct(String id) async {
    try {
      final product = [
        ..._archivedProducts,
        ..._products,
      ].firstWhere((p) => p.id == id);
      await _inventoryService.setProductArchived(id, null);

      try {
        final posProductService = await _localService.posProductService;
        final existing = await posProductService.getPosProductById(id);
        if (existing == null) {
          await posProductService.insertPosProduct(
            product.withArchivedAt(null),
          );
        }
      } catch (e) {
        LoggingService.warning('Failed to restore product to POS: $e');
      }

      _cacheService.invalidateProduct(id);
      await loadProducts(forceRefresh: true);
    } catch (e) {
      LoggingService.severe('Error restoring product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(
    Product product, {
    bool alsoUpdatePos = true,
  }) async {
    try {
      await _inventoryService.updateProduct(product);

      // If alsoUpdatePos is true, also update in POS products table
      if (alsoUpdatePos) {
        try {
          final posProductService = await _localService.posProductService;
          // Check if product exists in POS products
          final existing = await posProductService.getPosProductById(
            product.id,
          );
          if (existing != null) {
            // Update existing product in POS
            await posProductService.updatePosProduct(product);
            LoggingService.info(
              'Product ${product.name} automatically updated in POS system',
            );
          }
        } catch (e) {
          // Log but don't fail the main operation if POS update fails
          LoggingService.warning('Failed to update product in POS system: $e');
        }
      }

      // Invalidate cache for this product
      _cacheService.invalidateProduct(product.id);
      await loadProducts(forceRefresh: true); // Refresh the list
    } catch (e) {
      LoggingService.severe('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id, {bool alsoDeleteFromPos = true}) async {
    try {
      await _inventoryService.deleteProduct(id);

      // If alsoDeleteFromPos is true, also delete from POS products table
      if (alsoDeleteFromPos) {
        try {
          final posProductService = await _localService.posProductService;
          // Check if product exists in POS products before deleting
          final existing = await posProductService.getPosProductById(id);
          if (existing != null) {
            await posProductService.deletePosProduct(id);
            LoggingService.info(
              'Product ${existing.name} (ID: $id) automatically deleted from POS system',
            );
            // Verify deletion
            final verify = await posProductService.getPosProductById(id);
            if (verify != null) {
              LoggingService.warning(
                'Product $id still exists in POS after deletion attempt!',
              );
            } else {
              LoggingService.info(
                'Product $id successfully deleted from POS system (verified)',
              );
            }
          } else {
            LoggingService.info(
              'Product $id not found in POS system, skipping deletion',
            );
          }
        } catch (e, stackTrace) {
          // Log but don't fail the main operation if POS delete fails
          LoggingService.warning(
            'Failed to delete product from POS system: $e',
          );
          LoggingService.warning('Stack trace: $stackTrace');
        }
      }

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
    return calculateProductCogsForItem(productId);
  }

  /// HPP satu unit untuk produk + varian + add-on yang dijual, memakai harga
  /// bahan saat ini. Dipakai sebagai snapshot saat transaksi dibuat.
  double calculateProductCogsForItem(
    String productId, {
    String? variantId,
    List<String>? addOnIds,
  }) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);

      // Create a map of inventory items for quick lookup
      final inventoryMap = _inventoryItems.toMapById();

      return product.calculateCogsWithOptions(
        inventory: inventoryMap,
        variantId: variantId,
        addOnIds: addOnIds,
      );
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

  // Reduce inventory after selling a product with specific quantity.
  //
  // `variantId` dan `addOnIds` ikut dipotong karena komponennya juga memakai
  // bahan. Jumlah komponen dikonversi ke satuan inventori sebelum dikurangi.
  Future<void> reduceInventoryForSoldProductWithQuantity(
    String productId,
    int quantity, {
    String? variantId,
    List<String>? addOnIds,
  }) async {
    try {
      // Try to get product from in-memory list first
      Product? product;
      try {
        product = _products.firstWhere((p) => p.id == productId);
      } catch (e) {
        // Product not in memory, fetch from database
        product = await _inventoryService.getProductById(productId);
        if (product == null) {
          LoggingService.warning(
            'Product $productId not found in database for inventory reduction',
          );
          return;
        }
      }

      // Process each component reduction with quantity multiplier, including
      // the components of the selected variant and add-ons.
      final components = product.componentsForSale(
        variantId: variantId,
        addOnIds: addOnIds,
      );
      for (final component in components) {
        if (component.quantityNeeded <= 0) continue;
        try {
          // Try to get inventory item from in-memory list first
          InventoryItem? item;
          try {
            item = _inventoryItems.firstWhere(
              (i) => i.id == component.inventoryItemId,
            );
          } catch (e) {
            // Item not in memory, fetch from database
            item = await _inventoryService.getInventoryItemById(
              component.inventoryItemId,
            );
            if (item == null) {
              LoggingService.warning(
                'Inventory item ${component.inventoryItemId} not found for product ${product.name}',
              );
              continue;
            }
          }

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
            // Invalidate cache for this item before updating
            _cacheService.invalidateInventoryItem(updatedItem.id);
            await updateInventoryItem(updatedItem, skipTransactionLog: true);
          }
        } catch (e) {
          // Item processing failed, log and continue
          LoggingService.warning('Error processing component reduction: $e');
          continue;
        }
      }

      // Invalidate entire cache and refresh inventory items list to ensure UI shows updated quantities
      _cacheService.invalidateInventoryCache();
      await loadInventoryItems(forceRefresh: true);
    } catch (e) {
      // Product processing failed
      LoggingService.severe(
        'Error reducing inventory for product $productId: $e',
      );
      rethrow;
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
            // Reduce inventory for each sold item with quantity, including
            // the selected variant and add-ons.
            await reduceInventoryForSoldProductWithQuantity(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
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

  // Restore inventory when a transaction is cancelled/undone.
  //
  // Variant dan add-on ikut dikembalikan supaya stok persis seperti sebelum
  // penjualan. Produk dibaca ulang dari database bila belum ada di memori.
  Future<void> restoreInventoryForCancelledTransaction(
    String productId,
    int quantity, {
    String? variantId,
    List<String>? addOnIds,
  }) async {
    try {
      Product? product;
      try {
        product = _products.firstWhere((p) => p.id == productId);
      } catch (e) {
        product = await _inventoryService.getProductById(productId);
        if (product == null) {
          // Item inventori yang dijual langsung: kembalikan stoknya.
          final directItem = await _findInventoryItem(productId);
          if (directItem != null) {
            final amount = quantity.toDouble();
            if (amount > 0) {
              final restoredItem = InventoryReductionHelper.createReducedItem(
                directItem,
                -amount,
              );
              await _auditService.logTransaction(
                inventoryItemId: directItem.id,
                itemName: directItem.name,
                type: TransactionType.addition,
                quantity: amount,
                unit: directItem.unit,
                reason: 'Transaction cancelled: $productId',
                userId: AppConstants.defaultUserId,
              );
              await updateInventoryItem(restoredItem, skipTransactionLog: true);
            }
            return;
          }
          LoggingService.warning(
            'Product $productId not found for inventory restoration',
          );
          return;
        }
      }

      final components = product.componentsForSale(
        variantId: variantId,
        addOnIds: addOnIds,
      );

      // Process each component restoration with quantity multiplier
      for (final component in components) {
        if (component.quantityNeeded <= 0) continue;
        try {
          InventoryItem? item;
          try {
            item = _inventoryItems.firstWhere(
              (i) => i.id == component.inventoryItemId,
            );
          } catch (e) {
            item = await _inventoryService.getInventoryItemById(
              component.inventoryItemId,
            );
            if (item == null) {
              LoggingService.warning(
                'Inventory item ${component.inventoryItemId} not found for '
                'restoration of product ${product.name}',
              );
              continue;
            }
          }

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
            supplierId: item.supplierId,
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

  // Removed _getConversionFactor - using InventoryReductionHelper instead

  // Methods for backup/restore functionality
  List<InventoryItem> getExportableInventoryItems() {
    return List.from(_inventoryItems);
  }

  List<Product> getExportableProducts() {
    // Arsip ikut diekspor supaya backup tetap lengkap.
    return [..._products, ..._archivedProducts];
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
