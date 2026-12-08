import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/dashboard_screen.dart';
import 'package:inventory/screens/inventory_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/themes/app_theme.dart';

class _FakeDashboardInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products;

  _FakeDashboardInventoryService(this.items, this.products);

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => items;

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async => null;

  @override
  Future<void> addInventoryItem(InventoryItem item) async {}

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {}

  @override
  Future<List<Product>> getAllProducts() async => products;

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

List<InventoryItem> _sampleItems() => [
  InventoryItem(
    id: 'i1',
    name: 'Gula Aren',
    description: 'Gula aren cair',
    quantity: 10,
    unit: 'kg',
    costPerUnit: 20000,
    sellingPricePerUnit: 30000,
    category: 'General',
    dateAdded: DateTime.now(),
    lowStockThreshold: 5,
  ),
  InventoryItem(
    id: 'i2',
    name: 'Kopi Arabika',
    description: 'Biji kopi',
    quantity: 2,
    unit: 'kg',
    costPerUnit: 50000,
    sellingPricePerUnit: 70000,
    category: 'Food',
    dateAdded: DateTime.now(),
    lowStockThreshold: 5,
  ),
];

List<Product> _sampleProducts() => [
  Product(
    id: 'p1',
    name: 'Es Kopi Susu',
    description: 'Kopi susu gula aren',
    sellingPrice: 18000,
    components: [
      ProductComponent(
        inventoryItemId: 'i1',
        quantityNeeded: 0.05,
        unit: 'kg',
      ),
      ProductComponent(
        inventoryItemId: 'i2',
        quantityNeeded: 0.02,
        unit: 'kg',
      ),
    ],
    category: 'Beverage',
    dateCreated: DateTime.now(),
  ),
];

Widget _wrapDashboard(
  InventoryProvider provider, {
  Size surfaceSize = const Size(1280, 900),
}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: ChangeNotifierProvider<InventoryProvider>.value(
      value: provider,
      child: MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: InventoryTheme.theme,
        home: const AnalyticsDashboard(),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'Dashboard renders 4 KPI cards, bento layout, consolidated financials, and side-by-side tables in Bahasa Indonesia',
    (tester) async {
      final provider = InventoryProvider.forTesting(
        _FakeDashboardInventoryService(_sampleItems(), _sampleProducts()),
      );
      await provider.loadInventoryItems();
      await provider.loadProducts();

      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_wrapDashboard(provider));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // 1. Top KPI cards
      expect(find.byKey(const Key('dashboard-kpi-inventory')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-kpi-products')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-kpi-total-value')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-kpi-low-stock')), findsOneWidget);

      // Redundant Status Inventori card is removed
      expect(find.text('Status Inventori'), findsNothing);

      // 2. Mid-section bento cards
      expect(
        find.byKey(const Key('dashboard-distribution-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-financial-cost-card')),
        findsOneWidget,
      );
      expect(find.textContaining('Total Nilai Inventori:'), findsOneWidget);
      expect(find.textContaining('Total Inventory Value:'), findsNothing);
      expect(find.text('Ringkasan Keuangan & Biaya'), findsOneWidget);
      expect(find.byKey(const Key('dashboard-margin-pill')), findsOneWidget);
      expect(find.text('Hari Ini'), findsOneWidget);
      expect(find.text('Minggu Ini'), findsOneWidget);
      expect(find.text('Bulan Ini'), findsOneWidget);
      expect(find.text('Tahun Ini'), findsOneWidget);

      // 3. Bottom side-by-side tables
      expect(
        find.byKey(const Key('dashboard-top-inventory-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('dashboard-top-products-card')),
        findsOneWidget,
      );
      expect(find.text('Nama Bahan'), findsOneWidget);
      expect(find.text('Stok'), findsOneWidget);
      expect(find.text('Total Nilai'), findsNWidgets(2)); // KPI + table header
      expect(find.text('Nama Produk'), findsOneWidget);
      expect(find.text('Harga Jual'), findsOneWidget);
      expect(find.text('Estimasi Laba'), findsOneWidget);
      expect(find.text('Lihat Semua →'), findsNWidgets(2));

      // 4. Standardized Rupiah format (no ,00 decimals)
      expect(find.textContaining(',00'), findsNothing);

      // Verify side-by-side placement on desktop
      final distRect = tester.getRect(
        find.byKey(const Key('dashboard-distribution-card')),
      );
      final finRect = tester.getRect(
        find.byKey(const Key('dashboard-financial-cost-card')),
      );
      expect(distRect.top, finRect.top);
      expect(distRect.right, lessThan(finRect.left));

      final topInvRect = tester.getRect(
        find.byKey(const Key('dashboard-top-inventory-card')),
      );
      final topProdRect = tester.getRect(
        find.byKey(const Key('dashboard-top-products-card')),
      );
      expect(topInvRect.top, topProdRect.top);
      expect(topInvRect.right, lessThan(topProdRect.left));

      // Drain InventoryProvider._scheduleNotification timer
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets('Clicking Stok Rendah KPI card navigates to InventoryScreen', (
    tester,
  ) async {
    final provider = InventoryProvider.forTesting(
      _FakeDashboardInventoryService(_sampleItems(), _sampleProducts()),
    );
    await provider.loadInventoryItems();
    await provider.loadProducts();

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_wrapDashboard(provider));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dashboard-kpi-low-stock')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryScreen), findsOneWidget);
    expect(
      find.text('Hanya menampilkan bahan dengan stok menipis'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 300));
  });
}
