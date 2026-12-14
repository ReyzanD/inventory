import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/widgets/pos/manual_sale_item_dialog.dart';
import 'package:inventory/widgets/pos/pos_cart.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('ManualSaleItemDialog memvalidasi dan mengembalikan item kustom', (
    tester,
  ) async {
    ManualSaleItemInput? result;

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await ManualSaleItemDialog.show(context);
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    // Validasi kosong menolak submit.
    await tester.tap(find.byKey(const Key('manual-sale-submit')));
    await tester.pump();
    expect(find.text('Nama item wajib diisi'), findsOneWidget);
    expect(find.text('Harga harus lebih dari 0'), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(
      find.byKey(const Key('manual-sale-name-field')),
      'Jasa Bungkus',
    );
    await tester.enterText(
      find.byKey(const Key('manual-sale-price-field')),
      '12000',
    );
    await tester.enterText(
      find.byKey(const Key('manual-sale-quantity-field')),
      '3',
    );
    await tester.pump();

    expect(
      find.byKey(const Key('manual-sale-subtotal-preview')),
      findsOneWidget,
    );
    expect(find.textContaining('36.000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('manual-sale-submit')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.name, 'Jasa Bungkus');
    expect(result!.unitPrice, 12000);
    expect(result!.quantity, 3);
    expect(result!.totalPrice, 36000);
  });

  testWidgets('ManualSaleItemDialog mengisi item dari produk inventori', (
    tester,
  ) async {
    final product = Product(
      id: 'prod-1',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 18000,
      components: const [],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );
    ManualSaleItemInput? result;

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await ManualSaleItemDialog.show(
                context,
                products: [product],
              );
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('manual-sale-product-search')),
      'kopi',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manual-sale-product-prod-1')));
    await tester.pumpAndSettle();

    // Nama dan harga terisi dari produk yang dipilih.
    expect(find.text('Kopi Susu'), findsWidgets);
    expect(find.text('18.000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('manual-sale-submit')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.productId, 'prod-1');
    expect(result!.isLinkedToProduct, isTrue);
    expect(result!.name, 'Kopi Susu');
    expect(result!.unitPrice, 18000);
  });

  testWidgets(
    'POSCart memicu onShiftRequired saat shift belum aktif dan menampilkan badge Manual',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var shiftPrompted = false;
      var manualTapped = false;

      await tester.pumpWidget(
        _wrap(
          POSCart(
            cart: [
              PosTransactionItem(
                productId: 'manual_1',
                productName: 'Produk Kustom',
                quantity: 1,
                unitPrice: 25000,
                totalItemPrice: 25000,
                unitCogs: 0,
              ),
            ],
            taxRate: 0,
            discount: 0,
            onCartChanged: (_) {},
            onTaxRateChanged: (_) {},
            onDiscountChanged: (_) {},
            onProcessTransaction: () {},
            checkoutEnabled: false,
            onShiftRequired: () => shiftPrompted = true,
            onAddManualItem: () => manualTapped = true,
          ),
        ),
      );

      expect(find.text('Manual'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pos-cart-manual-sale-button')));
      await tester.pump();
      expect(manualTapped, isTrue);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(shiftPrompted, isTrue);
    },
  );
}
