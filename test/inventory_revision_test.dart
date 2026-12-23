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
import 'package:inventory/widgets/inventory/inventory_status_badge.dart';
import 'package:inventory/widgets/inventory/inventory_table_view.dart';
import 'package:inventory/widgets/shell/app_sidebar.dart';
import 'package:inventory/widgets/shell/app_top_bar.dart';
import 'package:inventory/widgets/shell/shell_models.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  int deleteCalls = 0;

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
    deleteCalls++;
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

InventoryItem _item({
  String id = '1',
  String name = 'Gula Aren',
  String description = 'Gula aren cair premium',
  double quantity = 12,
  String unit = 'kg',
  double costPerUnit = 10000,
  double? sellingPricePerUnit = 12500,
  String category = 'General',
  DateTime? dateAdded,
  double lowStockThreshold = 5,
}) {
  return InventoryItem(
    id: id,
    name: name,
    description: description,
    quantity: quantity,
    unit: unit,
    costPerUnit: costPerUnit,
    sellingPricePerUnit: sellingPricePerUnit,
    category: category,
    dateAdded: dateAdded ?? DateTime(2026, 11, 23),
    lowStockThreshold: lowStockThreshold,
  );
}

List<InventoryItem> _sampleItems() => [
  _item(
    id: '1',
    name: 'Biji Kopi Arabika',
    description: 'Kopi sangrai kemasan 1 kg',
    quantity: 3,
    costPerUnit: 145000,
    sellingPricePerUnit: null,
    category: 'Bahan Baku',
  ),
  _item(
    id: '2',
    name: 'Susu UHT',
    description: 'Susu segar 1 liter',
    quantity: 12,
    unit: 'liter',
    costPerUnit: 18000,
    sellingPricePerUnit: 21000,
    category: 'Bahan Baku',
    dateAdded: DateTime(2026, 3, 4),
  ),
  _item(
    id: '3',
    name: 'Gula Aren Cair',
    description: 'Gula aren 1 liter',
    quantity: 2,
    unit: 'liter',
    costPerUnit: 10000,
    sellingPricePerUnit: 12500,
    category: 'Bahan Baku',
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

bool _hasTabularFigures(TextStyle? style) {
  return style?.fontFeatures?.any((feature) => feature.feature == 'tnum') ??
      false;
}

void main() {
  test('inventory dates use readable Indonesian abbreviations', () {
    expect(formatInventoryDate(DateTime(2026, 11, 23)), '23 Nov 2026');
    expect(formatInventoryDate(DateTime(2026, 3, 4)), '4 Mar 2026');
    expect(formatInventoryDate(DateTime(2026, 8, 17)), '17 Agu 2026');
  });

  testWidgets(
    'InventoryTableView uses a pinned header, right-aligned cost, tabular numbers, and Via resep copy',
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

      // Dedicated vertical scroll view with a pinned, opaque header.
      expect(find.byKey(const Key('inventory-table-scroll')), findsOneWidget);
      final sliverHeader = tester.widget<SliverPersistentHeader>(
        find.byType(SliverPersistentHeader),
      );
      expect(sliverHeader.pinned, isTrue);

      final header = tester.widget<Container>(
        find.byKey(const Key('inventory-table-header')),
      );
      final headerDecoration = header.decoration! as BoxDecoration;
      expect(headerDecoration.color, isNotNull);
      expect(headerDecoration.color!.a, 1.0);
      expect(headerDecoration.boxShadow, isNotEmpty);

      final table = tester.widget<Container>(
        find.byKey(const Key('inventory-table-view')),
      );
      expect(
        (table.decoration! as BoxDecoration).color,
        const Color(0xFF162622),
      );

      // Harga Modal is right-aligned, including its header.
      final costHeader = tester.widget<Text>(
        find.byKey(const Key('inventory-cost-header')),
      );
      expect(costHeader.textAlign, TextAlign.right);
      final costText = tester.widget<Text>(find.text('Rp 145.000/kg'));
      expect(costText.textAlign, TextAlign.right);
      expect(_hasTabularFigures(costText.style), isTrue);

      final totalText = tester.widget<Text>(find.text('Total: Rp 435.000'));
      expect(_hasTabularFigures(totalText.style), isTrue);

      // Indonesian dates and Via resep instead of a bare dash.
      expect(find.text('23 Nov 2026'), findsNWidgets(2));
      expect(find.text('4 Mar 2026'), findsOneWidget);
      expect(find.text('Via resep'), findsOneWidget);
      expect(find.text('-'), findsNothing);

      // Status pills keep the required copy.
      expect(find.text('Stok Menipis'), findsNWidgets(2));
      expect(find.text('Aman'), findsOneWidget);
    },
  );

  testWidgets('table header stays pinned while rows scroll', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 420));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final items = [
      for (var i = 0; i < 25; i++)
        _item(
          id: 'row-$i',
          name: 'Bahan $i',
          description: 'Deskripsi bahan $i',
          quantity: 10,
          costPerUnit: 5000 + i * 100,
        ),
    ];

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: InventoryTableView(
            items: items,
            onRowTap: (_) {},
            onAddStock: (_) {},
            onEdit: (_) {},
            onDelete: (_) {},
          ),
        ),
      ),
    );

    final headerFinder = find.byKey(const Key('inventory-table-header'));
    final initialTop = tester.getTopLeft(headerFinder).dy;
    expect(find.text('Bahan 0'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('inventory-table-scroll')),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bahan 0'), findsNothing);
    expect(headerFinder, findsOneWidget);
    expect(tester.getTopLeft(headerFinder).dy, initialTop);
    expect(
      tester.getTopLeft(headerFinder).dy,
      lessThan(tester.getTopLeft(find.text('Bahan 6')).dy),
    );
  });

  testWidgets(
    'row actions expose a compact stock stepper, Edit, and overflow Hapus bahan',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var added = 0;
      var deducted = 0;
      var edited = 0;
      var deleted = 0;

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: InventoryTableView(
              items: [_item()],
              onRowTap: (_) {},
              onAddStock: (_) => added++,
              onDeductStock: (_) => deducted++,
              onEdit: (_) => edited++,
              onDelete: (_) => deleted++,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('inventory-stepper-1')), findsOneWidget);
      expect(find.byKey(const Key('inventory-delete-1')), findsNothing);

      await tester.tap(find.byKey(const Key('inventory-deduct-1')));
      await tester.tap(find.byKey(const Key('inventory-add-stock-1')));
      await tester.pump();
      expect(deducted, 1);
      expect(added, 1);

      await tester.tap(find.byKey(const Key('inventory-edit-1')));
      await tester.pump();
      expect(edited, 1);

      await tester.tap(find.byKey(const Key('inventory-row-menu-1')));
      await tester.pumpAndSettle();
      expect(find.text('Hapus bahan'), findsOneWidget);

      await tester.tap(find.text('Hapus bahan'));
      await tester.pumpAndSettle();
      expect(deleted, 1);
    },
  );

  testWidgets(
    'InventoryScreen header, filter bar, and delete confirmation match the revised page',
    (tester) async {
      final service = _FakeInventoryService(_sampleItems());
      final provider = InventoryProvider.forTesting(service);
      await provider.loadInventoryItems();

      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider<InventoryProvider>.value(
          value: provider,
          child: _wrapApp(const InventoryScreen()),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Header title/subtitle and exact action copy.
      expect(find.text('Inventori'), findsOneWidget);
      expect(
        find.text('Bahan baku, harga modal, dan stok tersisa.'),
        findsOneWidget,
      );
      expect(find.text('Catat Limbah'), findsOneWidget);
      expect(find.text('Impor'), findsOneWidget);
      expect(find.text('Tambah Bahan'), findsOneWidget);

      // Prototype filter bar: search, category, stock, sort, view toggle.
      expect(find.byKey(const Key('inventory-search-input')), findsOneWidget);
      expect(
        find.byKey(const Key('inventory-category-filter')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('inventory-stock-filter-button')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('inventory-sort-filter')), findsOneWidget);
      expect(find.byKey(const Key('inventory-view-table-btn')), findsOneWidget);
      expect(find.byKey(const Key('inventory-view-grid-btn')), findsOneWidget);
      expect(
        find.byKey(const Key('inventory-date-range-button')),
        findsNothing,
      );
      expect(find.text('Rentang Tanggal'), findsNothing);

      // Deleting goes through the overflow menu and asks for confirmation.
      await tester.tap(find.byKey(const Key('inventory-row-menu-1')));
      await tester.pumpAndSettle();
      expect(find.text('Hapus bahan'), findsOneWidget);
      await tester.tap(find.text('Hapus bahan'));
      await tester.pumpAndSettle();

      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining('Biji Kopi Arabika'),
        ),
        findsOneWidget,
      );
      expect(provider.inventoryItems.length, 3);
      expect(service.deleteCalls, 0);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(provider.inventoryItems.length, 3);
      expect(service.deleteCalls, 0);

      // Drain provider notification timers.
      await tester.pump(const Duration(milliseconds: 300));
    },
  );

  testWidgets('app bar toggle exists and shell surfaces use the slate tokens', (
    tester,
  ) async {
    var themeToggles = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: InventoryTheme.darkTheme,
        home: Scaffold(
          body: AppTopBar(
            onSearch: () {},
            onNotifications: () {},
            onToggleTheme: () => themeToggles++,
            storeName: 'Kopi Bonanno',
            roleLabel: 'Pemilik',
            isCashier: false,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('top-bar-theme-toggle')), findsOneWidget);
    await tester.tap(find.byKey(const Key('top-bar-theme-toggle')));
    await tester.pump();
    expect(themeToggles, 1);
    final topBar = tester.widget<Container>(
      find.byKey(const Key('app-top-bar')),
    );
    expect(
      (topBar.decoration! as BoxDecoration).color,
      const Color(0xFF111D1A),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: InventoryTheme.darkTheme,
        home: Scaffold(
          body: AppSidebar(
            groups: [
              ShellNavGroup(
                label: 'Operasional',
                items: [
                  ShellDestination(
                    icon: Icons.inventory_2_outlined,
                    label: 'Inventori',
                    screen: const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
            selectedIndex: 0,
            onSelect: (_) {},
            collapsed: false,
            onToggleCollapsed: () {},
          ),
        ),
      ),
    );

    final sidebar = tester.widget<AnimatedContainer>(
      find.byKey(const Key('app-sidebar')),
    );
    expect(
      (sidebar.decoration! as BoxDecoration).color,
      const Color(0xFF111D1A),
    );
  });

  test('shell and theme expose the revised emerald/slate tokens', () {
    expect(AppSidebar.expandedWidth, 240);
    expect(
      InventoryTheme.darkTheme.scaffoldBackgroundColor,
      const Color(0xFF0B1311),
    );
    expect(AppColors.dark.surface, const Color(0xFF162622));
    expect(AppColors.dark.accent, const Color(0xFF10B981));
  });
}
