import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/models/financial_breakdown.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/dashboard_screen.dart';
import 'package:inventory/screens/product_sales_report_screen.dart';
import 'package:inventory/screens/product_screen.dart';
import 'package:inventory/screens/top_inventory_items_report_screen.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/dashboard_widgets.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products;

  _FakeInventoryService(this.items, this.products);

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

class _FakeFinancialService implements FinancialService {
  @override
  Future<double> getTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<double> getCostOfGoodsSold({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<double> getGrossProfit({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<double> getProfit({DateTime? startDate, DateTime? endDate}) async => 0;

  @override
  Future<double> getProfitMargin({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<int> getSoldUnitCount({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<FinancialBreakdown> getFinancialBreakdown({
    DateTime? startDate,
    DateTime? endDate,
  }) async => FinancialBreakdown(
    transactions: const [],
    cogsLines: const [],
    expenses: const [],
    revenue: 0,
    cogs: 0,
    totalExpenses: 0,
  );

  @override
  Future<Map<PaymentMethod, double>> getRevenueByPaymentMethod({
    DateTime? startDate,
    DateTime? endDate,
  }) async => const {};

  @override
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) async => const {};

  @override
  Future<Map<String, dynamic>> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async => const {};
}

InventoryItem _item({
  required String id,
  required String name,
  double quantity = 1,
  double costPerUnit = 10000,
}) {
  return InventoryItem(
    id: id,
    name: name,
    description: '',
    quantity: quantity,
    unit: 'kg',
    costPerUnit: costPerUnit,
    category: 'Bahan Baku',
    dateAdded: DateTime(2026, 11, 23),
  );
}

Product _product({
  required String id,
  required String name,
  double sellingPrice = 20000,
}) {
  return Product(
    id: id,
    name: name,
    description: '',
    sellingPrice: sellingPrice,
    components: const [],
    dateCreated: DateTime(2026, 11, 23),
    category: 'Minuman',
  );
}

Widget _wrap(Widget child, {InventoryProvider? provider}) {
  final app = MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: InventoryTheme.theme,
    home: child,
  );
  if (provider == null) return app;
  return ChangeNotifierProvider<InventoryProvider>.value(
    value: provider,
    child: app,
  );
}

void main() {
  testWidgets(
    'DashboardTopProducts ranks by actual sold units and shows sold',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: SizedBox(
              width: 620,
              child: DashboardTopProducts(
                products: [
                  _product(id: 'slow', name: 'Produk Sepi'),
                  _product(id: 'top', name: 'Produk Laku'),
                ],
                inventoryItems: const [],
                salesMix: const {'slow': 1, 'top': 9},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Terjual'), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find.byKey(const Key('dashboard-top-product-sold-top')),
            )
            .data,
        '9',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const Key('dashboard-top-product-sold-slow')),
            )
            .data,
        '1',
      );

      final topY = tester
          .getTopLeft(find.byKey(const Key('dashboard-top-product-top')))
          .dy;
      final slowY = tester
          .getTopLeft(find.byKey(const Key('dashboard-top-product-slow')))
          .dy;
      expect(topY, lessThan(slowY));
    },
  );

  testWidgets('ProductSalesReportScreen shows actual sold ranking read-only', (
    tester,
  ) async {
    final provider = InventoryProvider.forTesting(
      _FakeInventoryService(const [], [
        _product(id: 'a', name: 'Produk Sepi'),
        _product(id: 'b', name: 'Kopi Laris', sellingPrice: 18000),
        _product(id: 'c', name: 'Teh Sedang', sellingPrice: 12000),
      ]),
    );
    await provider.loadProducts();

    final mix = {'a': 1, 'b': 12, 'c': 3};
    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(
        ProductSalesReportScreen(
          title: 'Produk Terlaris (30 Hari)',
          initialSalesMix: mix,
          salesMixLoader: (_) async => mix,
        ),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('product-sales-report-screen')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('read-only-badge')), findsOneWidget);
    expect(find.text('Produk Terlaris (30 Hari)'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('product-sales-sold-b'))).data,
      '12',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('product-sales-sold-c'))).data,
      '3',
    );

    final topY = tester
        .getTopLeft(find.byKey(const Key('product-sales-row-b')))
        .dy;
    final midY = tester
        .getTopLeft(find.byKey(const Key('product-sales-row-c')))
        .dy;
    final bottomY = tester
        .getTopLeft(find.byKey(const Key('product-sales-row-a')))
        .dy;
    expect(topY, lessThan(midY));
    expect(midY, lessThan(bottomY));
    expect(
      find.descendant(
        of: find.byKey(const Key('product-sales-top-product')),
        matching: find.textContaining('Kopi Laris'),
      ),
      findsOneWidget,
    );

    // Halaman laporan tidak boleh punya kontrol ubah/tambah/hapus.
    expect(find.byKey(const Key('product-add-button')), findsNothing);
    expect(find.text('Tambah Produk'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Hapus bahan'), findsNothing);
    expect(find.byIcon(Icons.delete), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('TopInventoryItemsReportScreen lists inventory read-only', (
    tester,
  ) async {
    final provider = InventoryProvider.forTesting(
      _FakeInventoryService([
        _item(id: 'low', name: 'Gula Aren', quantity: 2, costPerUnit: 20000),
        _item(id: 'high', name: 'Susu UHT', quantity: 12, costPerUnit: 18000),
      ], const []),
    );
    await provider.loadInventoryItems();

    await tester.binding.setSurfaceSize(const Size(1100, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(const TopInventoryItemsReportScreen(), provider: provider),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('top-inventory-report-screen')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('read-only-badge')), findsOneWidget);
    expect(find.text('Item Inventori Teratas'), findsOneWidget);
    expect(find.text('Susu UHT'), findsOneWidget);
    expect(find.text('Gula Aren'), findsOneWidget);

    final highY = tester
        .getTopLeft(find.byKey(const Key('top-inventory-row-high')))
        .dy;
    final lowY = tester
        .getTopLeft(find.byKey(const Key('top-inventory-row-low')))
        .dy;
    expect(highY, lessThan(lowY));

    expect(find.text('Tambah Bahan'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Hapus bahan'), findsNothing);
    expect(find.byKey(const Key('inventory-edit-high')), findsNothing);
    expect(find.byKey(const Key('inventory-row-menu-high')), findsNothing);
    expect(find.byIcon(Icons.delete), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets(
    'Dashboard links open read-only reports instead of editable product forms',
    (tester) async {
      final provider = InventoryProvider.forTesting(
        _FakeInventoryService(
          [_item(id: 'i1', name: 'Kopi Arabika', quantity: 4)],
          [_product(id: 'p1', name: 'Es Kopi Susu')],
        ),
      );
      await provider.loadInventoryItems();
      await provider.loadProducts();

      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrap(
          AnalyticsDashboard(financialService: _FakeFinancialService()),
          provider: provider,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Produk Teratas → laporan read-only, bukan ProductScreen.
      await tester.tap(find.byKey(const Key('dashboard-top-products-link')));
      await tester.pumpAndSettle();
      expect(find.byType(ProductSalesReportScreen), findsOneWidget);
      expect(find.byType(ProductScreen), findsNothing);
      expect(find.text('Tambah Produk'), findsNothing);
      expect(find.byKey(const Key('product-add-button')), findsNothing);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Produk Terlaris → laporan read-only, bukan ProductScreen.
      await tester.ensureVisible(
        find.byKey(const Key('dashboard-best-sellers-link')),
      );
      await tester.tap(find.byKey(const Key('dashboard-best-sellers-link')));
      await tester.pumpAndSettle();
      expect(find.byType(ProductSalesReportScreen), findsOneWidget);
      expect(find.byType(ProductScreen), findsNothing);
      expect(find.text('Tambah Produk'), findsNothing);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();

      // Item Inventori Teratas → laporan read-only, bukan layar kelola stok.
      await tester.tap(find.byKey(const Key('dashboard-top-inventory-link')));
      await tester.pumpAndSettle();
      expect(find.byType(TopInventoryItemsReportScreen), findsOneWidget);
      expect(find.text('Tambah Bahan'), findsNothing);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Hapus bahan'), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);

      // Hindari timer tertunda dari provider.
      await tester.pump(const Duration(milliseconds: 300));
    },
  );
}
