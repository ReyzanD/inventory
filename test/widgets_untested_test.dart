import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_notification.dart';
import 'package:inventory/models/inventory_transaction.dart';
import 'package:inventory/models/product_addon.dart';
import 'package:inventory/models/product_variant.dart';
import 'package:inventory/models/supplier.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/add_stock_dialog.dart';
import 'package:inventory/widgets/common/read_only_badge.dart';
import 'package:inventory/widgets/empty_state_widget.dart';
import 'package:inventory/widgets/notification_badge.dart';
import 'package:inventory/widgets/notification_item.dart';
import 'package:inventory/widgets/pos/product_addon_dialog.dart';
import 'package:inventory/widgets/pos/product_variant_dialog.dart';
import 'package:inventory/widgets/product/product_filter_toolbar.dart';
import 'package:inventory/widgets/shell/shell_models.dart';
import 'package:inventory/widgets/supplier/supplier_card.dart';
import 'package:inventory/widgets/transaction_history/transaction_type_badge.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('id'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: InventoryTheme.theme,
  home: Scaffold(body: child),
);

void main() {
  group('EmptyStateWidget', () {
    testWidgets('shows title, subtitle, and runs the action', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        _wrap(
          EmptyStateWidget(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada bahan',
            subtitle: 'Tambahkan bahan dulu',
            actionLabel: 'Tambah Bahan',
            onAction: () => tapped++,
          ),
        ),
      );

      expect(find.text('Belum ada bahan'), findsOneWidget);
      expect(find.text('Tambahkan bahan dulu'), findsOneWidget);
      await tester.tap(find.text('Tambah Bahan'));
      expect(tapped, 1);
    });

    testWidgets('search empty state is localized', (tester) async {
      await tester.pumpWidget(_wrap(const EmptySearchStateWidget()));

      expect(
        find.text('Tidak ada item yang cocok dengan pencarian Anda'),
        findsOneWidget,
      );
    });
  });

  group('NotificationBadge', () {
    testWidgets('hides when count is zero and caps at 9+', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const NotificationBadge(count: 0, child: Icon(Icons.notifications)),
        ),
      );
      expect(find.text('0'), findsNothing);

      await tester.pumpWidget(
        _wrap(
          const NotificationBadge(count: 3, child: Icon(Icons.notifications)),
        ),
      );
      expect(find.text('3'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          const NotificationBadge(count: 12, child: Icon(Icons.notifications)),
        ),
      );
      expect(find.text('9+'), findsOneWidget);
    });
  });

  group('NotificationItem', () {
    testWidgets('shows low-stock copy and view-stock action', (tester) async {
      var viewed = 0;
      var dismissed = 0;
      final notification = InventoryNotification.lowStock(
        id: 'low_stock_milk',
        itemName: 'Susu Segar',
        currentQuantity: 2,
        unit: 'L',
        threshold: 5,
      );

      await tester.pumpWidget(
        _wrap(
          NotificationItem(
            notification: notification,
            onTap: () {},
            onDismiss: () => dismissed++,
            onViewItem: () => viewed++,
          ),
        ),
      );

      expect(find.text('Stok Menipis'), findsOneWidget);
      expect(find.textContaining('Susu Segar'), findsOneWidget);
      expect(find.text('Baru saja'), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('notification-view-stock-low_stock_milk')),
      );
      expect(viewed, 1);

      await tester.tap(find.byIcon(Icons.close));
      expect(dismissed, 1);
    });
  });

  group('AddStockDialog', () {
    testWidgets('returns quantity and expense flag', (tester) async {
      tester.view.physicalSize = const Size(900, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      Map<String, dynamic>? result;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDialog<Map<String, dynamic>>(
                  context: context,
                  builder: (_) => const AddStockDialog(
                    itemName: 'Susu Segar',
                    unit: 'L',
                    currentQuantity: 2,
                  ),
                );
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Stok'), findsOneWidget);
      expect(find.text('Stok saat ini: 2.00 L'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '2.5');
      await tester.pump();
      expect(
        find.textContaining('Stok setelah penambahan: 4.50'),
        findsOneWidget,
      );

      await tester.tap(find.text('Catat sebagai pengeluaran'));
      await tester.pump();
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!['quantity'], 2.5);
      expect(result!['recordAsExpense'], isTrue);
    });
  });

  group('POS selection dialogs', () {
    testWidgets('variant dialog returns the tapped variant id', (tester) async {
      String? selected;
      final variants = [
        ProductVariant(
          id: 'v-hot',
          productId: 'p1',
          name: 'Hot',
          priceModifier: 0,
          components: const [],
        ),
        ProductVariant(
          id: 'v-ice',
          productId: 'p1',
          name: 'Ice',
          priceModifier: 2000,
          components: const [],
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                selected = await ProductVariantDialog.show(context, variants);
              },
              child: const Text('Pilih'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Varian'), findsOneWidget);
      expect(find.text('Ice'), findsOneWidget);
      await tester.tap(find.text('Ice'));
      await tester.pumpAndSettle();

      expect(selected, 'v-ice');
    });

    testWidgets('add-on dialog returns selected add-on ids', (tester) async {
      List<String>? selected;
      final addOns = [
        ProductAddOn(
          id: 'a-shot',
          productId: 'p1',
          name: 'Extra Shot',
          price: 5000,
          components: const [],
        ),
      ];

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                selected = await ProductAddOnDialog.show(context, addOns);
              },
              child: const Text('Pilih'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pilih'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Tambahan'), findsOneWidget);
      await tester.tap(find.text('Extra Shot'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('product-addon-confirm')));
      await tester.pumpAndSettle();

      expect(selected, ['a-shot']);
    });
  });

  testWidgets('SupplierCard shows status, contact, and counts', (tester) async {
    var tapped = 0;
    final supplier = Supplier(
      id: 'sup-1',
      name: 'CV Sumber Susu',
      contactName: 'Pak Andi',
      email: 'andi@sumbersusu.co.id',
      phone: '08123456789',
      address: 'Jl. Pasar Baru 12',
      city: 'Bandung',
      country: 'Indonesia',
      taxId: '',
    );

    await tester.pumpWidget(
      _wrap(
        SupplierCard(
          supplier: supplier,
          itemCount: 2,
          purchaseCount: 3,
          onTap: () => tapped++,
        ),
      ),
    );

    expect(find.text('CV Sumber Susu'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.textContaining('Pak Andi'), findsOneWidget);
    expect(find.text('2 item · 3 PO'), findsOneWidget);

    await tester.tap(find.text('CV Sumber Susu'));
    expect(tapped, 1);
  });

  testWidgets('ReadOnlyBadge and TransactionTypeBadge render labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: [
            ReadOnlyBadge(),
            TransactionTypeBadge(
              type: TransactionType.addition,
              label: 'Penambahan',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Hanya baca'), findsOneWidget);
    expect(find.text('Penambahan'), findsOneWidget);
    expect(
      find.byKey(const Key('transaction-type-badge-addition')),
      findsOneWidget,
    );
  });

  testWidgets('PageHeader shows a back button only on pushed routes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: InventoryTheme.theme,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: const PageHeader(title: 'Judul', subtitle: 'Keterangan'),
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: const PageHeader(title: 'Detail'),
                      body: const SizedBox(),
                    ),
                  ),
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Judul'), findsOneWidget);
    expect(find.text('Keterangan'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Judul'), findsOneWidget);
  });

  testWidgets(
    'ProductFilterToolbar localizes sort labels and uses input border token',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      String? sortedBy;
      await tester.pumpWidget(
        _wrap(
          ProductFilterToolbar(
            searchQuery: '',
            onSearchChanged: (_) {},
            categories: const [],
            selectedCategory: '',
            onCategoryChanged: (_) {},
            recipeFilter: ProductRecipeFilter.all,
            onRecipeFilterChanged: (_) {},
            startDate: null,
            endDate: null,
            onDateRangeChanged: (_, _) {},
            selectedSort: 'Name A-Z',
            onSortChanged: (value) => sortedBy = value,
          ),
        ),
      );

      final field = tester.widget<TextField>(
        find.byKey(const Key('product-search-input')),
      );
      final enabledBorder =
          field.decoration?.enabledBorder as OutlineInputBorder;
      expect(enabledBorder.borderSide.color, AppColors.light.inputBorder);

      expect(find.text('Urutkan: Nama A-Z'), findsOneWidget);
      await tester.tap(find.byKey(const Key('product-sort-filter')));
      await tester.pumpAndSettle();
      expect(find.text('Harga Tertinggi'), findsOneWidget);
      await tester.tap(find.text('Harga Tertinggi'));
      await tester.pumpAndSettle();
      expect(sortedBy, 'Price High-Low');
    },
  );
}
