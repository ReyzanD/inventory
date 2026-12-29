import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/inventory_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/models/product_addon.dart';
import 'package:inventory/models/product_variant.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/inventory_service.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/utils/transaction_history_utils.dart';
import 'package:inventory/widgets/dashboard_widgets.dart';
import 'package:inventory/widgets/financial/cash_flow_report_widget.dart';
import 'package:inventory/widgets/financial/chart_legend.dart';
import 'package:inventory/widgets/financial/financial_chart_empty_state.dart';
import 'package:inventory/widgets/financial/operational_action_queue.dart';
import 'package:inventory/widgets/pos/pos_product_card.dart';
import 'package:inventory/widgets/pos/product_import_preview_dialog.dart';
import 'package:inventory/widgets/pos/product_avatar.dart';
import 'package:inventory/widgets/product_addons_widget.dart';
import 'package:inventory/widgets/product_variants_widget.dart';
import 'package:inventory/widgets/transaction_history/transaction_detail_dialog.dart';

Widget _wrap(Widget child, {InventoryProvider? provider}) {
  final app = MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: InventoryTheme.theme,
    home: Scaffold(body: child),
  );
  if (provider == null) return app;
  return ChangeNotifierProvider<InventoryProvider>.value(
    value: provider,
    child: app,
  );
}

Product _product({String name = 'Kopi Susu', double price = 18000}) => Product(
  id: 'p1',
  name: name,
  description: 'Kopi susu gula aren',
  sellingPrice: price,
  components: const [],
  dateCreated: DateTime(2026, 1, 1),
  category: 'Minuman',
);

InventoryItem _item() => InventoryItem(
  id: 'i1',
  name: 'Susu Segar',
  description: '',
  quantity: 5,
  unit: 'L',
  costPerUnit: 18000,
  dateAdded: DateTime(2026, 1, 1),
  category: 'Bahan Baku',
);

final _l10n = lookupAppLocalizations(const Locale('id'));

void main() {
  testWidgets('ProductAvatar shows the first letter of the name', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const ProductAvatar(name: 'Kopi Susu', seed: 'p1')),
    );
    expect(find.text('K'), findsOneWidget);
  });

  testWidgets('POSProductCard shows name and price and handles taps', (
    tester,
  ) async {
    var tapped = 0;
    var favoriteTaps = 0;
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 200,
          height: 220,
          child: POSProductCard(
            product: _product(),
            isFavorite: false,
            onToggleFavorite: () => favoriteTaps++,
            onTap: () => tapped++,
          ),
        ),
      ),
    );

    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Rp 18.000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pos-favorite-p1')));
    expect(favoriteTaps, 1);

    await tester.tap(find.text('Kopi Susu'));
    expect(tapped, 1);
  });

  testWidgets('ProductVariantsWidget shows empty copy and variant rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ProductVariantsWidget(
          variants: const [],
          productId: 'p1',
          onVariantsChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Varian Produk'), findsOneWidget);
    expect(
      find.text('Belum ada varian. Klik + untuk menambahkan varian.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _wrap(
        ProductVariantsWidget(
          variants: [
            ProductVariant(
              id: 'v1',
              productId: 'p1',
              name: 'Es',
              priceModifier: 2000,
              components: const [],
            ),
          ],
          productId: 'p1',
          onVariantsChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Es'), findsOneWidget);
  });

  testWidgets('ProductAddOnsWidget shows its empty copy', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ProductAddOnsWidget(
          addOns: const [],
          productId: 'p1',
          onAddOnsChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Tambahan (Add-on) Produk'), findsOneWidget);
    expect(
      find.text('Belum ada tambahan. Klik + untuk menambahkan item.'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _wrap(
        ProductAddOnsWidget(
          addOns: [
            ProductAddOn(
              id: 'a1',
              productId: 'p1',
              name: 'Extra Shot',
              price: 5000,
              components: const [],
            ),
          ],
          productId: 'p1',
          onAddOnsChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Extra Shot'), findsOneWidget);
  });

  testWidgets('DashboardCard renders title, trailing, and child', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 400,
          child: DashboardCard(
            title: 'Ringkasan',
            trailing: const Text('Aksi'),
            child: const Text('Isi kartu'),
          ),
        ),
      ),
    );

    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Aksi'), findsOneWidget);
    expect(find.text('Isi kartu'), findsOneWidget);
  });

  testWidgets('Dashboard list widgets show empty and populated rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const Column(
          children: [
            DashboardTopInventoryItems(items: []),
            DashboardBestSellers(products: []),
          ],
        ),
      ),
    );
    expect(find.text('Belum ada item inventori'), findsOneWidget);
    expect(
      find.text('Belum ada penjualan produk dalam 30 hari terakhir'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            DashboardTopInventoryItems(items: [_item()]),
            DashboardBestSellers(
              products: [_product()],
              salesMix: const {'p1': 4},
            ),
          ],
        ),
      ),
    );
    expect(find.text('Susu Segar'), findsOneWidget);
    expect(find.text('1. Kopi Susu'), findsOneWidget);
    expect(find.text('Terjual'), findsOneWidget);
  });

  testWidgets('ChartLegend shows labels and formatted values', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ChartLegend(
          entries: [
            ChartLegendEntry(label: 'Tunai', value: 50000, color: Colors.green),
          ],
        ),
      ),
    );

    expect(find.text('Tunai'), findsOneWidget);
    expect(find.text('Rp 50.000'), findsOneWidget);
  });

  testWidgets('TransactionDetailDialog shows the audit entry', (tester) async {
    final provider = InventoryProvider.forTesting(InventoryService());
    final transaction = InventoryTransaction(
      id: 'tx1',
      inventoryItemId: 'i1',
      itemName: 'Susu Segar',
      type: TransactionType.addition,
      quantity: 2,
      unit: 'L',
      timestamp: DateTime(2026, 1, 1, 10),
    );
    final entry = TransactionHistoryEntry(
      type: TransactionType.addition,
      timestamp: transaction.timestamp,
      transactions: [transaction],
    );

    await tester.pumpWidget(_wrap(const SizedBox(), provider: provider));
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => TransactionDetailDialog(entry: entry),
            ),
            child: const Text('Buka'),
          ),
        ),
        provider: provider,
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Transaksi'), findsOneWidget);
    expect(find.text('Penambahan'), findsOneWidget);
    expect(find.text('Susu Segar'), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
  });

  testWidgets('AppColors exposes a contrasting input border in both themes', (
    tester,
  ) async {
    expect(AppColors.light.inputBorder, isNot(AppColors.light.border));
    expect(AppColors.dark.inputBorder, isNot(AppColors.dark.border));
  });

  testWidgets('FinancialChartEmptyState shows title, message and action', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        FinancialChartEmptyState(
          icon: Icons.pie_chart_outline,
          title: 'Belum ada data',
          message: 'Tidak ada transaksi pada periode ini',
          actionLabel: 'Muat ulang',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.text('Belum ada data'), findsOneWidget);
    expect(find.text('Tidak ada transaksi pada periode ini'), findsOneWidget);
    await tester.tap(find.text('Muat ulang'));
    expect(taps, 1);
  });

  testWidgets('CashFlowReportWidget shows the report title and figures', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SingleChildScrollView(
          child: CashFlowReportWidget(
            revenue: 100000,
            expenses: 40000,
            operatingCashFlow: 60000,
            investingCashFlow: 0,
            financingCashFlow: 0,
            netCashFlow: 60000,
          ),
        ),
      ),
    );

    expect(find.text(_l10n.cashFlowReportTitle), findsOneWidget);
    expect(find.text('Rp 100.000'), findsOneWidget);
  });

  testWidgets('OperationalActionQueue lists low stock actions', (tester) async {
    var lowStockTaps = 0;
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          height: 500,
          child: OperationalActionQueue(
            items: [_item()],
            onLowStockTap: () => lowStockTaps++,
            onExpiryTap: () {},
            onRestockTap: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('financial-action-queue')), findsOneWidget);
    expect(find.text(_l10n.actionQueueTitle), findsOneWidget);
    expect(find.text(_l10n.actionQueueLowStock(1)), findsOneWidget);

    await tester.tap(find.text(_l10n.actionQueueView).first);
    await tester.pump();
    expect(lowStockTaps, 1);
  });

  testWidgets('ProductImportPreviewDialog shows the product summary', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 900);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(ProductImportPreviewDialog(products: [_product()])),
    );
    await tester.pumpAndSettle();

    expect(find.text(_l10n.importProductsPreviewTitle), findsOneWidget);
    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text(_l10n.importAction), findsOneWidget);
  });
}
