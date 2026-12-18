import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/widgets/pos/payment_dialog.dart';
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
  testWidgets('PaymentDialog menghitung kembalian dan mengembalikan pilihan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    PaymentSelection? result;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await PaymentDialog.show(context, total: 20000);
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('Kembalian'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('pos-payment-change'))).data,
      'Rp 0',
    );

    await tester.tap(find.byKey(const Key('pos-cash-quick-50000')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('pos-payment-change'))).data,
      'Rp 30.000',
    );

    await tester.tap(find.byKey(const Key('pos-payment-confirm')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.method, PaymentMethod.cash);
    expect(result!.cashReceived, 50000);
  });

  testWidgets('PaymentDialog menonaktifkan konfirmasi bila uang kurang', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => PaymentDialog.show(context, total: 50000),
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('pos-cash-received-field')),
      '20000',
    );
    await tester.pump();

    expect(find.text('Kurang'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('pos-payment-change'))).data,
      'Rp 30.000',
    );
    final confirm = tester.widget<FilledButton>(
      find.byKey(const Key('pos-payment-confirm')),
    );
    expect(confirm.onPressed, isNull);
  });

  testWidgets('PaymentDialog memilih Transfer tanpa uang tunai', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    PaymentSelection? result;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await PaymentDialog.show(context, total: 20000);
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pos-cash-received-field')), findsNothing);

    await tester.tap(find.byKey(const Key('pos-payment-confirm')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.method, PaymentMethod.transfer);
    expect(result!.cashReceived, isNull);
  });

  testWidgets('POSCart menyembunyikan pajak/diskon dan mendukung urungkan hapus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var cart = [
      PosTransactionItem(
        productId: 'p1',
        productName: 'Kopi',
        quantity: 2,
        unitPrice: 10000,
        totalItemPrice: 20000,
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) => POSCart(
            cart: cart,
            taxRate: 0,
            discount: 0,
            onCartChanged: (newCart) => setState(() => cart = newCart),
            onTaxRateChanged: (_) {},
            onDiscountChanged: (_) {},
            onProcessTransaction: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('pos-tax-field')), findsNothing);
    expect(find.text('Tambah diskon / pajak'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pos-tax-discount-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pos-tax-field')), findsOneWidget);

    final increase = tester.getSize(
      find.byKey(const Key('pos-qty-increase-0')),
    );
    expect(increase.width, greaterThanOrEqualTo(40));
    expect(increase.height, greaterThanOrEqualTo(40));

    await tester.tap(find.byKey(const Key('pos-cart-delete-0')));
    await tester.pumpAndSettle();
    expect(cart, isEmpty);
    expect(find.text('Urungkan'), findsOneWidget);

    await tester.tap(find.text('Urungkan'));
    await tester.pumpAndSettle();
    expect(cart, hasLength(1));
    expect(cart.single.productName, 'Kopi');
  });
}
