import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/riverpod_inventory_provider.dart';
import 'package:inventory/screens/inventory_screen.dart';
import 'package:inventory/screens/notification_screen.dart';
import 'package:inventory/services/audit_service.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/services/notification_preference_service.dart';
import 'package:inventory/themes/app_theme.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products = const [];

  _FakeInventoryService({required this.items});

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => items;

  @override
  Future<List<Product>> getAllProducts() async => products;

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<Product?> getProductById(String id) async {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  @override
  Future<void> addInventoryItem(InventoryItem item) async {}

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> updateProduct(Product product) async {}
}

class _FakeNotificationPreferences extends NotificationPreferenceService {
  Set<String> readIds;
  Set<String> dismissedIds;

  _FakeNotificationPreferences({Set<String>? read, Set<String>? dismissed})
    : readIds = Set.of(read ?? const <String>[]),
      dismissedIds = Set.of(dismissed ?? const <String>[]);

  @override
  Future<Set<String>> loadReadIds() async => Set.of(readIds);

  @override
  Future<Set<String>> loadDismissedIds() async => Set.of(dismissedIds);

  @override
  Future<void> saveReadIds(Set<String> ids) async {
    readIds = Set.of(ids);
  }

  @override
  Future<void> saveDismissedIds(Set<String> ids) async {
    dismissedIds = Set.of(ids);
  }
}

InventoryItem _item({double quantity = 2}) => InventoryItem(
  id: 'i1',
  name: 'Susu',
  description: 'Susu segar',
  quantity: quantity,
  unit: 'pcs',
  costPerUnit: 1000,
  sellingPricePerUnit: 2000,
  dateAdded: DateTime(2025, 1, 1),
  category: 'Minuman',
);

Future<InventoryNotifier> _buildNotifier(
  _FakeNotificationPreferences preferences, {
  double quantity = 2,
}) async {
  final notifier = InventoryNotifier(
    _FakeInventoryService(items: [_item(quantity: quantity)]),
    AuditService(),
    notificationPreferences: preferences,
  );
  await notifier.loadInventoryItems();
  await notifier.loadProducts();
  await notifier.checkNotifications();
  return notifier;
}

void main() {
  group('Persistensi notifikasi', () {
    test('ID notifikasi stok stabil antar pengecekan', () async {
      final prefs = _FakeNotificationPreferences();
      final notifier = await _buildNotifier(prefs);

      final firstId = notifier.state.notifications.single.id;
      expect(firstId, 'low_stock_i1');

      await notifier.checkNotifications();
      expect(notifier.state.notifications.single.id, firstId);
    });

    test('status dibaca bertahan pada instance berikutnya', () async {
      final prefs = _FakeNotificationPreferences();
      final notifier = await _buildNotifier(prefs);
      final id = notifier.state.notifications.single.id;

      await notifier.markNotificationRead(id);
      expect(notifier.state.notifications.single.isRead, isTrue);
      expect(prefs.readIds, contains(id));

      final reloaded = await _buildNotifier(prefs);
      expect(reloaded.state.notifications.single.isRead, isTrue);
    });

    test('notifikasi yang di-dismiss tidak muncul lagi', () async {
      final prefs = _FakeNotificationPreferences();
      final notifier = await _buildNotifier(prefs);
      final id = notifier.state.notifications.single.id;

      await notifier.dismissNotification(id);
      expect(notifier.state.notifications, isEmpty);
      expect(prefs.dismissedIds, contains(id));

      final reloaded = await _buildNotifier(prefs);
      expect(reloaded.state.notifications, isEmpty);
    });

    test(
      'dismiss dibuang saat stok pulih agar peringatan baru tampil',
      () async {
        final prefs = _FakeNotificationPreferences();
        final lowNotifier = await _buildNotifier(prefs);
        final id = lowNotifier.state.notifications.single.id;
        await lowNotifier.dismissNotification(id);

        // Stok diisi ulang: peringatan hilang dan ID dismiss lama dibuang.
        final recovered = await _buildNotifier(prefs, quantity: 10);
        expect(recovered.state.notifications, isEmpty);
        expect(prefs.dismissedIds, isEmpty);

        // Stok menipis lagi: peringatan yang sama muncul kembali.
        final lowAgain = await _buildNotifier(prefs);
        expect(lowAgain.state.notifications.single.id, id);
        expect(lowAgain.state.notifications.single.isRead, isFalse);
      },
    );

    test('stok tepat di batas tidak dianggap rendah', () async {
      final prefs = _FakeNotificationPreferences();
      final notifier = await _buildNotifier(prefs, quantity: 5);

      expect(notifier.state.notifications, isEmpty);
    });

    test('tandai semua dibaca menyimpan seluruh ID', () async {
      final prefs = _FakeNotificationPreferences();
      final notifier = await _buildNotifier(prefs);

      await notifier.markAllNotificationsRead();
      expect(notifier.state.notifications.every((n) => n.isRead), isTrue);
      expect(prefs.readIds, contains('low_stock_i1'));
    });
  });

  testWidgets('low stock notification opens the filtered inventory list', (
    tester,
  ) async {
    final service = _FakeInventoryService(items: [_item(quantity: 2)]);
    final notifier = InventoryNotifier(
      service,
      AuditService(),
      notificationPreferences: _FakeNotificationPreferences(),
    );
    await notifier.loadInventoryItems();
    await notifier.loadProducts();
    await notifier.checkNotifications();

    final inventoryChangeNotifier = InventoryProvider.forTesting(service);
    await inventoryChangeNotifier.loadInventoryItems();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [inventoryProvider.overrideWith((ref) => notifier)],
        child: ChangeNotifierProvider<InventoryProvider>.value(
          value: inventoryChangeNotifier,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: InventoryTheme.theme,
            home: const NotificationScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Low Stock Alert'), findsOneWidget);
    await tester.tap(find.text('Low Stock Alert'));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryScreen), findsOneWidget);
    expect(
      find.text('Hanya menampilkan bahan dengan stok menipis'),
      findsOneWidget,
    );
  });

  test('modal awal shift tersimpan di AppSettings', () {
    final settings = AppSettings(shiftOpeningCash: 250000);

    final restored = AppSettings.fromMap(settings.toMap());

    expect(restored.shiftOpeningCash, 250000);
    expect(restored.copyWith(shiftOpeningCash: 0).shiftOpeningCash, 0);
  });
}
