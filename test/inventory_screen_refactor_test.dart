import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/inventory_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/inventory/inventory_filter_toolbar.dart';
import 'package:inventory/widgets/inventory/inventory_status_badge.dart';
import 'package:inventory/widgets/inventory/inventory_table_view.dart';
import 'package:inventory/widgets/inventory_item_card.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;

  _FakeInventoryService(this.items);

  @override
  Future<void> init() async {}

  @override
  Future<List<InventoryItem>> getAllInventoryItems() async => items;

  @override
  Future<InventoryItem?> getInventoryItemById(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> addInventoryItem(InventoryItem item) async => items.add(item);

  @override
  Future<void> updateInventoryItem(InventoryItem item) async {}

  @override
  Future<void> deleteInventoryItem(String id) async {
    items.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<Product>> getAllProducts() async => [];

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
    id: '1',
    name: 'Gula Aren',
    description: 'Gula aren cair premium',
    quantity: 12,
    unit: 'kg',
    costPerUnit: 10000,
    sellingPricePerUnit: 12500,
    category: 'General',
    dateAdded: DateTime(2026, 3, 4),
    lowStockThreshold: 5,
  ),
  InventoryItem(
    id: '2',
    name: 'Susu Oat',
    description: '',
    quantity: 2,
    unit: 'liter',
    costPerUnit: 25000,
    sellingPricePerUnit: 32000,
    category: 'Beverage',
    dateAdded: DateTime(2026, 3, 5),
    lowStockThreshold: 5,
  ),
  InventoryItem(
    id: '3',
    name: 'Bubuk Matcha',
    description: 'Uji matcha',
    quantity: 0,
    unit: 'gr',
    costPerUnit: 1500,
    sellingPricePerUnit: null,
    category: 'Food',
    dateAdded: DateTime(2026, 3, 6),
    lowStockThreshold: 10,
  ),
];

Widget _wrapApp(
  Widget child, {
  ThemeData? theme,
  Size surfaceSize = const Size(1280, 800),
}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? InventoryTheme.theme,
      home: child,
    ),
  );
}

void main() {
  testWidgets('InventoryStatusBadge ties colors to stock status', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        const Scaffold(
          body: Column(
            children: [
              InventoryStatusBadge(
                quantity: 12,
                unit: 'kg',
                lowStockThreshold: 5,
              ),
              InventoryStatusBadge(
                quantity: 2,
                unit: 'kg',
                lowStockThreshold: 5,
              ),
              InventoryStatusBadge(
                quantity: 0,
                unit: 'kg',
                lowStockThreshold: 5,
              ),
            ],
          ),
        ),
      ),
    );

    final containers = tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(InventoryStatusBadge),
            matching: find.byType(Container),
          ),
        )
        .where(
          (c) =>
              c.decoration is BoxDecoration &&
              (c.decoration as BoxDecoration).border != null,
        )
        .toList();

    expect(containers.length, 3);
    expect(
      (containers[0].decoration as BoxDecoration).color,
      const Color(0xFFD1FAE5), // Emerald (Aman)
    );
    expect(
      (containers[1].decoration as BoxDecoration).color,
      const Color(0xFFFEF3C7), // Amber (Stok Menipis)
    );
    expect(
      (containers[2].decoration as BoxDecoration).color,
      const Color(0xFFE5E7EB), // Neutral gray (Habis)
    );
  });

  testWidgets(
    'InventoryTableView renders columns, Indonesian labels, and dark mode contrast',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: InventoryTableView(
              items: _sampleItems(),
              onRowTap: (_) {},
              onAddStock: (_) {},
              onEdit: (_) {},
              onDelete: (_) {},
            ),
          ),
          theme: InventoryTheme.darkTheme,
        ),
      );

      expect(find.text('Nama Bahan'), findsOneWidget);
      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Stok Tersisa'), findsOneWidget);
      expect(find.text('Harga Modal'), findsOneWidget);
      expect(find.text('Harga Jual & Margin'), findsOneWidget);
      expect(find.text('Ditambahkan'), findsOneWidget);
      expect(find.text('Aksi'), findsOneWidget);

      // Localized categories & labels
      expect(find.text('Umum'), findsOneWidget);
      expect(find.text('Minuman'), findsOneWidget);
      expect(find.text('Makanan'), findsOneWidget);
      expect(find.text('4 Mar 2026'), findsOneWidget);

      // Dark mode WCAG AA selling price color
      final sellText = tester.widget<Text>(find.textContaining('Jual:').first);
      expect(sellText.style?.color, AppColors.dark.success);

      // Compact stock stepper, inline Edit button, and overflow menu per row.
      expect(find.byTooltip('Tambah Stok'), findsNWidgets(3));
      expect(find.byTooltip('Aksi lainnya'), findsNWidgets(3));
      expect(find.byKey(const Key('inventory-edit-1')), findsOneWidget);
      expect(find.byKey(const Key('inventory-delete-1')), findsNothing);
    },
  );

  testWidgets('InventoryTableView shows the supplier under the item name', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final items = _sampleItems();
    final withSupplier = InventoryItem(
      id: items.first.id,
      name: items.first.name,
      description: items.first.description,
      quantity: items.first.quantity,
      unit: items.first.unit,
      costPerUnit: items.first.costPerUnit,
      sellingPricePerUnit: items.first.sellingPricePerUnit,
      dateAdded: items.first.dateAdded,
      category: items.first.category,
      lowStockThreshold: items.first.lowStockThreshold,
      supplierId: 'supplier-1',
    );

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: InventoryTableView(
            items: [withSupplier],
            supplierNames: const {'supplier-1': 'CV Sumber Gula'},
            onRowTap: (_) {},
            onAddStock: (_) {},
            onEdit: (_) {},
            onDelete: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Supplier: CV Sumber Gula'), findsOneWidget);
  });

  testWidgets(
    'InventoryFilterToolbar opens stock popover with synchronized Min/Max inputs',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      double currentMin = 0;
      double currentMax = 10000;

      await tester.pumpWidget(
        _wrapApp(
          StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: InventoryFilterToolbar(
                  searchQuery: '',
                  onSearchChanged: (_) {},
                  categories: const ['General', 'Food'],
                  selectedCategory: '',
                  onCategoryChanged: (_) {},
                  minStock: currentMin,
                  maxStock: currentMax,
                  onStockRangeChanged: (min, max) {
                    setState(() {
                      currentMin = min ?? 0;
                      currentMax = max ?? 10000;
                    });
                  },
                  selectedSort: 'Name A-Z',
                  onSortChanged: (_) {},
                  isTableView: true,
                  onViewModeChanged: (_) {},
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Cari bahan baku...'), findsOneWidget);
      expect(find.text('Stok: Semua'), findsOneWidget);

      await tester.tap(find.byKey(const Key('inventory-stock-filter-button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('inventory-stock-range-slider')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('inventory-stock-min-input')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('inventory-stock-max-input')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('inventory-stock-min-input')),
        '25',
      );
      await tester.pumpAndSettle();

      expect(currentMin, 25);
      expect(find.text('Stok: 25–10000'), findsOneWidget);
    },
  );

  testWidgets(
    'InventoryScreen moves primary action to header, removes FAB, and toggles Table/Grid view',
    (tester) async {
      final provider = InventoryProvider.forTesting(
        _FakeInventoryService(_sampleItems()),
      );
      await provider.loadInventoryItems();
      expect(provider.inventoryError, isNull);
      expect(provider.inventoryItems.length, 3);

      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider<InventoryProvider>.value(
          value: provider,
          child: _wrapApp(
            const InventoryScreen(),
            surfaceSize: const Size(1280, 800),
          ),
        ),
      );

      // Let initState postFrameCallback + delayed loadInventoryItems (100ms) complete
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // No FloatingActionButton
      expect(find.byType(FloatingActionButton), findsNothing);

      // Header has Impor & Tambah Bahan
      expect(find.byKey(const Key('inventory-import-button')), findsOneWidget);
      expect(find.byKey(const Key('inventory-add-button')), findsOneWidget);
      expect(find.text('Impor'), findsOneWidget);
      expect(find.text('Tambah Bahan'), findsOneWidget);

      // Desktop >= 1024px defaults to Table View
      expect(find.byType(InventoryTableView), findsOneWidget);
      expect(find.byType(InventoryItemCard), findsNothing);

      // Toggle to Grid View
      await tester.tap(find.byKey(const Key('inventory-view-grid-btn')));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryTableView), findsNothing);
      expect(find.byType(InventoryItemCard), findsNWidgets(3));

      // Drain InventoryProvider._scheduleNotification 250ms timer
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets('InventoryScreen defaults to Grid View on mobile (< 1024px)', (
    tester,
  ) async {
    final provider = InventoryProvider.forTesting(
      _FakeInventoryService(_sampleItems()),
    );
    await provider.loadInventoryItems();
    expect(provider.inventoryError, isNull);
    expect(provider.inventoryItems.length, 3);

    await tester.binding.setSurfaceSize(const Size(600, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ChangeNotifierProvider<InventoryProvider>.value(
        value: provider,
        child: _wrapApp(
          const InventoryScreen(),
          surfaceSize: const Size(600, 800),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(InventoryTableView), findsNothing);
    expect(find.byType(InventoryItemCard), findsNWidgets(3));

    // Drain InventoryProvider._scheduleNotification 250ms timer
    await tester.pump(const Duration(milliseconds: 300));
  });
}
