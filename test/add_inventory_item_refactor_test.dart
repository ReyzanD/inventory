import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/screens/add_inventory_item_screen.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/utils/currency_utils.dart';

Widget _wrapApp(Widget child, {Size surfaceSize = const Size(1400, 1000)}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: InventoryTheme.theme,
      home: child,
    ),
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

void main() {
  testWidgets('desktop form is centered at 820px with paired rows', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(AddInventoryItemScreen(loadCategories: _categories)),
    );
    await tester.pumpAndSettle();

    final container = find.byKey(const Key('inventory-form-container'));
    expect(container, findsOneWidget);
    final containerRect = tester.getRect(container);
    expect(containerRect.width, closeTo(820, 1));
    expect(containerRect.center.dx, closeTo(700, 2));

    final nameRect = tester.getRect(
      find.byKey(const Key('inventory-name-field')),
    );
    final descriptionRect = tester.getRect(
      find.byKey(const Key('inventory-description-field')),
    );
    final categoryRect = tester.getRect(
      find.byKey(const Key('inventory-category-field')),
    );
    final thresholdRect = tester.getRect(
      find.byKey(const Key('inventory-low-stock-field')),
    );
    final quantityRect = tester.getRect(
      find.byKey(const Key('inventory-quantity-field')),
    );
    final unitRect = tester.getRect(
      find.byKey(const Key('inventory-unit-field')),
    );
    final costRect = tester.getRect(
      find.byKey(const Key('inventory-cost-field')),
    );

    expect(nameRect.width, greaterThan(700));
    expect(descriptionRect.top, greaterThan(nameRect.bottom));
    expect(descriptionRect.width, greaterThan(700));

    expect(categoryRect.top, closeTo(thresholdRect.top, 1));
    expect(categoryRect.right, lessThan(thresholdRect.left));

    expect(quantityRect.top, closeTo(unitRect.top, 1));
    expect(unitRect.top, closeTo(costRect.top, 1));
    expect(quantityRect.right, lessThan(unitRect.left));
    expect(unitRect.right, lessThan(costRect.left));

    expect(find.text('Tambah Item Inventori'), findsOneWidget);
  });

  testWidgets('footer is a right-aligned Batal and Simpan Item row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(AddInventoryItemScreen(loadCategories: _categories)),
    );
    await tester.pumpAndSettle();

    final footer = find.byKey(const Key('inventory-form-footer'));
    final cancel = find.byKey(const Key('inventory-cancel-button'));
    final save = find.byKey(const Key('inventory-save-button'));

    expect(footer, findsOneWidget);
    expect(cancel, findsOneWidget);
    expect(save, findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Item'), findsOneWidget);

    final footerRect = tester.getRect(footer);
    final cancelRect = tester.getRect(cancel);
    final saveRect = tester.getRect(save);

    expect(saveRect.right, closeTo(footerRect.right, 1));
    expect(cancelRect.right, lessThan(saveRect.left));
    expect(saveRect.width, lessThan(280));
    expect(tester.widget<OutlinedButton>(cancel), isA<OutlinedButton>());
    expect(tester.widget<ElevatedButton>(save), isA<ElevatedButton>());
  });

  testWidgets('total stock value updates live below the quantity row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(AddInventoryItemScreen(loadCategories: _categories)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Total Nilai Stok: ${CurrencyUtils.formatRupiah(0)}'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('inventory-quantity-field')),
      '5',
    );
    await tester.enterText(
      find.byKey(const Key('inventory-cost-field')),
      '10000',
    );
    await tester.pump();

    expect(
      find.text('Total Nilai Stok: ${CurrencyUtils.formatRupiah(50000)}'),
      findsOneWidget,
    );

    final summaryRect = tester.getRect(
      find.byKey(const Key('inventory-total-stock-value')),
    );
    final costRect = tester.getRect(
      find.byKey(const Key('inventory-cost-field')),
    );
    expect(summaryRect.top, greaterThan(costRect.bottom));
  });

  testWidgets('selling price and margin appear only when sold as product', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(AddInventoryItemScreen(loadCategories: _categories)),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('inventory-selling-price-field')),
      findsNothing,
    );

    await tester.enterText(
      find.byKey(const Key('inventory-cost-field')),
      '10000',
    );
    await tester.tap(find.byKey(const Key('inventory-sell-as-product')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('inventory-selling-price-field')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('inventory-selling-price-field')),
      '12500',
    );
    await tester.pump();

    expect(find.text('Margin keuntungan: 25.00%'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('inventory-selling-price-field')),
      '8000',
    );
    await tester.pump();

    final margin = tester.widget<Text>(
      find.byKey(const Key('inventory-margin-preview')),
    );
    expect(margin.data, contains('-20.00%'));
    expect(margin.style?.color, AppColors.light.danger);
  });

  testWidgets('all visible form copy is Bahasa Indonesia', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrapApp(AddInventoryItemScreen(loadCategories: _categories)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catat sebagai Pengeluaran'), findsOneWidget);
    expect(
      find.text('Otomatis buat catatan pengeluaran untuk pembelian stok ini'),
      findsOneWidget,
    );
    expect(find.text('Umum'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Batas Stok Rendah'), findsOneWidget);
    expect(find.text('Jumlah'), findsOneWidget);
    expect(find.text('Satuan'), findsOneWidget);
    expect(find.text('Biaya per Satuan'), findsOneWidget);

    expect(find.text('Record as Expense'), findsNothing);
    expect(
      find.text('Automatically create expense entry for this purchase'),
      findsNothing,
    );
    expect(find.text('General'), findsNothing);
    expect(find.text('Add Item'), findsNothing);
    expect(find.text('Quantity'), findsNothing);
    expect(find.text('Unit'), findsNothing);
  });
}
