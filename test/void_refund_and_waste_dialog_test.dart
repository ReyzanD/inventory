import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/waste_event.dart';
import 'package:inventory/widgets/transaction_history/void_refund_dialog.dart';
import 'package:inventory/widgets/waste_log_dialog.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('id'), Locale('en')],
    home: Scaffold(body: child),
  );
}

PosTransaction sale() => PosTransaction(
  id: 'sale-1',
  items: [
    PosTransactionItem(
      productId: 'kopi',
      productName: 'Kopi Susu',
      quantity: 2,
      unitPrice: 20000,
      totalItemPrice: 40000,
    ),
  ],
  subtotal: 40000,
  tax: 0,
  discount: 0,
  total: 40000,
  transactionDate: DateTime(2026, 12, 10, 9),
);

InventoryItem item() => InventoryItem(
  id: 'gula',
  name: 'Gula Pasir',
  description: '',
  quantity: 5,
  unit: 'kg',
  costPerUnit: 12000,
  dateAdded: DateTime(2026, 1, 1),
  category: 'Bahan Baku',
);

void main() {
  testWidgets('void refund dialog returns a partial refund request', (
    tester,
  ) async {
    TransactionAdjustmentRequest? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showVoidRefundDialog(context, sale());
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Pilih mode refund, tambah satu barang, lalu isi alasan.
    await tester.tap(find.text('Refund').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pembeli batal'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('void-refund-confirm-button')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.type, TransactionAdjustmentType.refund);
    expect(result!.reason, 'Pembeli batal');
    expect(result!.lines.single.quantity, 1);
    expect(result!.lines.single.amount, 20000);
  });

  testWidgets('void refund dialog needs a reason', (tester) async {
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showVoidRefundDialog(context, sale()),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('void-refund-confirm-button')));
    await tester.pumpAndSettle();

    expect(find.text('Alasan wajib diisi'), findsOneWidget);
  });

  testWidgets('waste dialog returns quantity, reason and note', (tester) async {
    WasteLogInput? result;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await WasteLogDialog.show(
                context,
                items: [item()],
                initialItem: item(),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('waste-quantity-field')),
      '2',
    );
    await tester.tap(find.text('Tumpah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('waste-save-button')));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.quantity, 2);
    expect(result!.reason, WasteReason.spilled);
    expect(result!.item.id, 'gula');
  });
}
