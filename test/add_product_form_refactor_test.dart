import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/screens/add_product_screen.dart';
import 'package:inventory/services/inventory_service_interface.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:provider/provider.dart';

class _FakeInventoryService implements IInventoryService {
  final List<InventoryItem> items;
  final List<Product> products = const [];

  _FakeInventoryService({required this.items});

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

InventoryItem _item({
  required String id,
  required String name,
  required String unit,
  required double costPerUnit,
}) {
  return InventoryItem(
    id: id,
    name: name,
    description: '',
    quantity: 10,
    unit: unit,
    costPerUnit: costPerUnit,
    dateAdded: DateTime(2026, 1, 1),
    category: 'Umum',
  );
}

Future<List<String>> _categories() async => const [
  'Umum',
  'Makanan',
  'Minuman',
  'Elektronik',
  'Pakaian',
  'Lainnya',
];

Widget _wrapApp(
  Widget child, {
  required InventoryProvider provider,
  Size surfaceSize = const Size(1400, 1000),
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
        home: child,
      ),
    ),
  );
}

Future<InventoryProvider> _providerWith(List<InventoryItem> items) async {
  final provider = InventoryProvider.forTesting(
    _FakeInventoryService(items: items),
  );
  await provider.loadInventoryItems(forceRefresh: true);
  return provider;
}

void main() {
  testWidgets('desktop form is centered at 640px with standard footer', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final provider = await _providerWith([
      _item(id: 'i1', name: 'Kopi', unit: 'kg', costPerUnit: 100000),
    ]);

    await tester.pumpWidget(
      _wrapApp(
        AddProductScreen(loadCategories: _categories),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    final container = find.byKey(const Key('product-form-container'));
    expect(container, findsOneWidget);
    final containerRect = tester.getRect(container);
    expect(containerRect.width, closeTo(640, 1));
    expect(containerRect.center.dx, closeTo(700, 2));

    expect(find.text('Buat Produk'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Produk'), findsOneWidget);

    final footerRect = tester.getRect(
      find.byKey(const Key('product-form-footer')),
    );
    final cancelRect = tester.getRect(
      find.byKey(const Key('product-cancel-button')),
    );
    final saveRect = tester.getRect(
      find.byKey(const Key('product-save-button')),
    );
    expect(saveRect.right, closeTo(footerRect.right, 1));
    expect(cancelRect.right, lessThan(saveRect.left));
    expect(saveRect.width, lessThan(280));

    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('component builder keeps all controls on one row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final provider = await _providerWith([
      _item(id: 'i1', name: 'Kopi', unit: 'kg', costPerUnit: 100000),
      _item(id: 'i2', name: 'Susu', unit: 'L', costPerUnit: 20000),
    ]);

    await tester.pumpWidget(
      _wrapApp(
        AddProductScreen(loadCategories: _categories),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    final builder = find.byKey(const Key('product-component-builder'));
    await tester.ensureVisible(builder);

    final inventoryRect = tester.getRect(
      find.byKey(const Key('product-component-inventory-field')),
    );
    final quantityRect = tester.getRect(
      find.byKey(const Key('product-component-quantity-field')),
    );
    final unitRect = tester.getRect(
      find.byKey(const Key('product-component-unit-field')),
    );
    final addRect = tester.getRect(
      find.byKey(const Key('product-add-component-button')),
    );

    expect(inventoryRect.center.dy, closeTo(quantityRect.center.dy, 2));
    expect(unitRect.center.dy, closeTo(quantityRect.center.dy, 2));
    expect(addRect.center.dy, closeTo(quantityRect.center.dy, 2));
    expect(inventoryRect.right, lessThan(quantityRect.left));
    expect(quantityRect.right, lessThan(unitRect.left));
    expect(unitRect.right, lessThan(addRect.left));
    expect(tester.getSize(builder).height, lessThan(90));

    expect(find.text('Pilih Bahan Inventori'), findsOneWidget);
    expect(find.text('Jumlah Dibutuhkan'), findsOneWidget);
    expect(find.text('Satuan'), findsOneWidget);
    expect(find.text('+ Pakai'), findsOneWidget);
    // Satuan awal mengikuti satuan stok bahan pertama (Kopi dalam kg).
    expect(find.text('kg'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('HPP card recomputes profit and turns red below cost', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final provider = await _providerWith([
      _item(id: 'coffee', name: 'Kopi', unit: 'kg', costPerUnit: 100000),
      _item(id: 'milk', name: 'Susu', unit: 'L', costPerUnit: 20000),
    ]);

    final product = Product(
      id: 'p1',
      name: 'Es Kopi Susu',
      description: '',
      sellingPrice: 20000,
      components: [
        ProductComponent(
          inventoryItemId: 'coffee',
          quantityNeeded: 50,
          unit: 'g',
        ),
        ProductComponent(
          inventoryItemId: 'milk',
          quantityNeeded: 100,
          unit: 'ml',
        ),
      ],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Umum',
    );

    await tester.pumpWidget(
      _wrapApp(
        AddProductScreen(product: product, loadCategories: _categories),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total HPP (Modal Resep)'), findsOneWidget);
    expect(find.text('Harga Jual'), findsWidgets);
    expect(find.text('Estimasi Keuntungan'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('product-hpp-total'))).data,
      'Rp 7.000',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('product-hpp-selling'))).data,
      'Rp 20.000',
    );

    var profit = tester.widget<Text>(
      find.byKey(const Key('product-hpp-profit')),
    );
    expect(profit.data, 'Rp 13.000');
    expect(profit.style?.color, AppColors.light.success);

    // Margin kotor dihitung dari harga jual; markup dari HPP.
    var caption = tester.widget<Text>(
      find.byKey(const Key('product-margin-caption')),
    );
    expect(caption.data, contains('Margin kotor 65.0% dari harga jual'));
    expect(caption.data, contains('Markup 185.7% dari HPP'));

    await tester.enterText(
      find.byKey(const Key('product-selling-price-field')),
      '5000',
    );
    await tester.pump();

    profit = tester.widget<Text>(find.byKey(const Key('product-hpp-profit')));
    expect(profit.data, '-Rp 2.000');
    expect(profit.style?.color, AppColors.light.danger);
    caption = tester.widget<Text>(
      find.byKey(const Key('product-margin-caption')),
    );
    expect(caption.data, contains('Margin kotor -40.0% dari harga jual'));
    expect(caption.data, contains('Markup -28.6% dari HPP'));

    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('HPP card updates when a component is added and removed', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final provider = await _providerWith([
      _item(id: 'coffee', name: 'Kopi', unit: 'kg', costPerUnit: 100000),
    ]);

    await tester.pumpWidget(
      _wrapApp(
        AddProductScreen(loadCategories: _categories),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('product-hpp-total'))).data,
      'Rp 0',
    );
    expect(find.byKey(const Key('product-hpp-warning')), findsOneWidget);

    final addButton = find.byKey(const Key('product-add-component-button'));
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    // 1 kg Kopi x Rp 100.000/kg karena satuan mengikuti stok bahan.
    expect(
      tester.widget<Text>(find.byKey(const Key('product-hpp-total'))).data,
      'Rp 100.000',
    );
    expect(find.byKey(const Key('product-hpp-warning')), findsNothing);

    final removeButton = find.byKey(const Key('component-remove-0'));
    await tester.ensureVisible(removeButton);
    await tester.tap(removeButton);
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('product-hpp-total'))).data,
      'Rp 0',
    );
    expect(find.byKey(const Key('product-hpp-warning')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('product form copy is fully Bahasa Indonesia', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final provider = await _providerWith([
      _item(id: 'i1', name: 'Kopi', unit: 'kg', costPerUnit: 100000),
    ]);

    await tester.pumpWidget(
      _wrapApp(
        AddProductScreen(loadCategories: _categories),
        provider: provider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barcode (Opsional)'), findsOneWidget);
    expect(find.text('Masukkan atau pindai barcode'), findsOneWidget);
    expect(find.text('Varian Produk'), findsOneWidget);
    expect(
      find.text('Belum ada varian. Klik + untuk menambahkan varian.'),
      findsOneWidget,
    );
    expect(find.text('Tambahan (Add-on) Produk'), findsOneWidget);
    expect(
      find.text('Belum ada tambahan. Klik + untuk menambahkan item.'),
      findsOneWidget,
    );
    expect(find.text('Umum'), findsOneWidget);
    expect(find.text('Komponen Produk'), findsOneWidget);

    expect(find.text('Barcode (Optional)'), findsNothing);
    expect(find.text('Product Variants'), findsNothing);
    expect(
      find.text('No variants added. Click + to add a variant.'),
      findsNothing,
    );
    expect(find.text('Product Add-ons'), findsNothing);
    expect(
      find.text('No add-ons added. Click + to add an add-on.'),
      findsNothing,
    );
    expect(find.text('Select Inventory Item'), findsNothing);
    expect(find.text('Quantity Needed'), findsNothing);
    expect(find.text('General'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
  });
}
