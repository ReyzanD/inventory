import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/providers/pos_product_provider.dart';
import 'package:inventory/providers/settings_provider.dart';
import 'package:inventory/screens/responsive_dashboard_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:provider/provider.dart' as provider;

/// Regresi: mengganti peran ke Kasir lalu menekan Simpan harus langsung
/// mengganti menu shell (bukan masih menampilkan menu Pemilik).
class _StubSettingsService extends SettingsService {
  AppSettings settings;

  _StubSettingsService(this.settings);

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<bool> saveSettings(AppSettings newSettings) async {
    settings = newSettings;
    return true;
  }
}

class _StubInventoryService implements IInventoryService {
  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => const [];

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async => null;

  @override
  Future<void> addInventoryItem(InventoryItem item) async {}

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<List<Product>> getAllProducts() async => const [];

  @override
  Future<Product?> getProductById(String id) async => null;

  @override
  Future<void> addProduct(Product product) async {}

  @override
  Future<void> updateProduct(Product product) async {}

  @override
  Future<void> deleteProduct(String id) async {}

  @override
  Future<void> setProductArchived(String id, DateTime? archivedAt) async {}
}

void main() {
  testWidgets('saving the Kasir role swaps the shell immediately', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final service = _StubSettingsService(AppSettings());
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith((ref) => SettingsNotifier(service)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: provider.MultiProvider(
          providers: [
            provider.ChangeNotifierProvider<InventoryProvider>(
              create: (_) =>
                  InventoryProvider.forTesting(_StubInventoryService()),
            ),
            provider.ChangeNotifierProvider<PosProductProvider>(
              create: (_) => PosProductProvider(),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ResponsiveDashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // Menu Pemilik tampil lebih dulu.
    expect(find.text('OPERATIONS'), findsOneWidget);

    // Sidebar memakai ListView, jadi menu Sistem (Pengaturan) bisa berada di
    // bawah layar. Gulir dulu sampai terlihat.
    await tester.scrollUntilVisible(
      find.text('Settings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Buka Pengaturan dan pilih Kasir. Pengaturan menyimpan otomatis setelah
    // jeda 400 ms, jadi tidak ada tombol Simpan yang perlu ditekan.
    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cashier').last);
    await tester.pumpAndSettle();

    // Ganti peran minta konfirmasi lebih dulu.
    await tester.tap(find.byKey(const Key('role-change-confirm')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Peran tersimpan dan shell langsung memakai menu Kasir.
    expect(service.settings.storeRole, 'cashier');
    expect(container.read(settingsProvider).isCashier, isTrue);
    expect(find.text('OPERATIONS'), findsNothing);
    expect(find.text('CASHIER'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
