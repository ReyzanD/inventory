import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/widgets/pos/pos_cart.dart';

void main() {
  testWidgets('checkout is disabled and explained while no shift is open', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: POSCart(
            cart: [
              PosTransactionItem(
                productId: 'p1',
                productName: 'Kopi',
                quantity: 1,
                unitPrice: 20000,
                totalItemPrice: 20000,
              ),
            ],
            taxRate: 0,
            discount: 0,
            onCartChanged: (_) {},
            onTaxRateChanged: (_) {},
            onDiscountChanged: (_) {},
            onProcessTransaction: () {},
            checkoutEnabled: false,
          ),
        ),
      ),
    );

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'PROCESS TRANSACTION'),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Start a shift before completing a transaction.'),
      findsOneWidget,
    );
  });
}
