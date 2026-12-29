import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/product_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/product/product_table_view.dart';

class _FakeProductInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products;

  _FakeProductInventoryService(this.items, this.products);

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

List<InventoryItem> _sampleInventory() => [
  InventoryItem(
    id: 'i1',
    name: 'Kopi Espresso',
    description: 'Biji kopi',
    quantity: 10,
    unit: 'kg',
    costPerUnit: 100000,
    sellingPricePerUnit: null,
    category: 'Beverage',
    dateAdded: DateTime(2026, 3, 1),
    lowStockThreshold: 2,
  ),
  InventoryItem(
    id: 'i2',
    name: 'Air Mineral',
    description: 'Air galon',
    quantity: 50,
    unit: 'liter',
    costPerUnit: 10,
    sellingPricePerUnit: null,
    category: 'Beverage',
    dateAdded: DateTime(2026, 3, 1),
    lowStockThreshold: 5,
  ),
];

List<Product> _sampleProducts() => [
  Product(
    id: 'p1',
    name: 'Americano',
    description: 'Kopi hitam dingin',
    sellingPrice: 20000,
    components: [
      ProductComponent(
        inventoryItemId: 'i1',
        quantityNeeded: 0.05,
        unit: 'kg',
      ),
    ],
    category: 'Beverage',
    dateCreated: DateTime(2026, 3, 2),
  ),
  Product(
    id: 'p2',
    name: 'Es Batu Jumbo',
    description: 'HPP sangat rendah',
    sellingPrice: 5000,
    components: [
      ProductComponent(
        inventoryItemId: 'i2',
        quantityNeeded: 0.2,
        unit: 'liter',
      ),
    ],
    category: 'General',
    dateCreated: DateTime(2026, 3, 3),
  ),
  Product(
    id: 'p3',
    name: 'Roti Bakar',
    description: 'Belum ada resep',
    sellingPrice: 15000,
    components: [],
    category: 'Food',
    dateCreated: DateTime(2026, 3, 4),
  ),
];

Widget _wrapProductScreen(
  InventoryProvider provider, {
  Size surfaceSize = const Size(1280, 860),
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
        home: const ProductScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'ProductScreen renders header actions without FAB, compact toolbar, and expandable table with guardrails',
    (tester) async {
      final provider = InventoryProvider.forTesting(
        _FakeProductInventoryService(_sampleInventory(), _sampleProducts()),
      );
      await provider.loadInventoryItems();
      await provider.loadProducts();

      await tester.binding.setSurfaceSize(const Size(1280, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_wrapProductScreen(provider));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // 1. Header actions, no FAB
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byKey(const Key('product-archive-button')), findsOneWidget);
      expect(find.byKey(const Key('product-export-button')), findsOneWidget);
      expect(find.byKey(const Key('product-add-button')), findsOneWidget);
      expect(find.text('Arsip (0)'), findsOneWidget);
      expect(find.text('Ekspor ke POS'), findsOneWidget);
      expect(find.text('Tambah Produk'), findsOneWidget);

      // 2. Compact toolbar
      expect(find.text('Cari menu atau produk...'), findsOneWidget);
      expect(find.text('Status: Semua'), findsOneWidget);

      // 3. Expandable table columns
      expect(find.byType(ProductTableView), findsOneWidget);
      expect(find.text('Nama Produk'), findsOneWidget);
      expect(find.text('Kategori'), findsNWidgets(2)); // toolbar + table header
      expect(find.text('Harga Modal (HPP)'), findsOneWidget);
      expect(find.text('Harga Jual'), findsOneWidget);
      expect(find.text('Laba & Margin'), findsOneWidget);
      expect(find.text('Komponen'), findsOneWidget);
      expect(find.text('Aksi'), findsOneWidget);

      // 4. Guardrails: missing recipe & extreme margin
      expect(find.text('Belum ada resep'), findsWidgets);
      expect(find.text('+ Atur Resep'), findsOneWidget);
      // Gross margin = laba / harga jual. Es Batu Jumbo: (5.000 - 2) / 5.000.
      expect(find.text('100.0%'), findsOneWidget);
      expect(find.text('75.0%'), findsOneWidget);
      expect(find.textContaining('N/A'), findsNothing);

      // 5. Expand Americano row to see recipe breakdown
      await tester.tap(find.byKey(const Key('product-expand-p1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('product-expanded-p1')), findsOneWidget);
      expect(find.text('Komponen Resep (1)'), findsOneWidget);
      expect(find.text('Kopi Espresso'), findsOneWidget);

      // 6. Filter by Belum Ada Resep
      await tester.tap(find.byKey(const Key('product-recipe-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Belum Ada Resep').last);
      await tester.pumpAndSettle();

      expect(find.text('Roti Bakar'), findsOneWidget);
      expect(find.text('Americano'), findsNothing);

      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets('table shows units needed to close the monthly profit target', (
    tester,
  ) async {
    Product priced(String id, {bool withRecipe = true}) => Product(
      id: id,
      name: id,
      description: '',
      sellingPrice: 50000,
      components: withRecipe
          ? [
              ProductComponent(
                inventoryItemId: 'i1',
                quantityNeeded: 0.1,
                unit: 'kg',
              ),
            ]
          : const [],
      category: 'Beverage',
      dateCreated: DateTime(2026, 1, 1),
    );
    final products = [
      priced('Americano'),
      priced('Latte'),
      priced('Roti Bakar', withRecipe: false),
      // Harga jual 15.000 < HPP 20.000: tidak akan pernah menutup target.
      Product(
        id: 'Rugi',
        name: 'Rugi',
        description: '',
        sellingPrice: 15000,
        components: [
          ProductComponent(
            inventoryItemId: 'i1',
            quantityNeeded: 0.1,
            unit: 'kg',
          ),
        ],
        category: 'Beverage',
        dateCreated: DateTime(2026, 1, 1),
      ),
    ];
    final inventory = {
      for (final item in _sampleInventory()) item.id: item,
    };

    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: InventoryTheme.theme,
        home: Scaffold(
          body: ProductTableView(
            products: products,
            inventoryById: inventory,
            // Laba per unit = 30.000 (harga jual 50.000 - HPP 20.000).
            calculateCogs: (_) => 20000,
            targetRemaining: 300000,
            hasProfitTarget: true,
            onEdit: (_) {},
            onArchive: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unit ke Target'), findsOneWidget);
    // 300.000 / 30.000 = 10 unit per produk yang punya resep.
    expect(find.text('≈ 10 unit'), findsNWidgets(2));
    // Produk tanpa resep tidak punya angka unit.
    expect(find.byKey(const Key('product-target-units')), findsNWidgets(2));
    // Produk dengan margin negatif ditandai, bukan diberi angka unit.
    expect(find.byKey(const Key('product-target-warning')), findsOneWidget);
    expect(find.text('Tak capai target'), findsOneWidget);

    // Ringkasan kontribusi muncul saat baris dibuka.
    await tester.tap(find.byKey(const Key('product-expand-Americano')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('product-contribution-summary')), findsOneWidget);
    expect(find.textContaining('Laba/unit: +'), findsOneWidget);
    expect(find.textContaining('≈ 10 unit untuk target'), findsOneWidget);
  });
}
