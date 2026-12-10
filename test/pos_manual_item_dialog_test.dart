import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/widgets/pos/manual_item_dialog.dart';

void main() {
  Future<PosTransactionItem?> openAndSubmit(
    WidgetTester tester, {
    required Future<void> Function() fill,
  }) async {
    PosTransactionItem? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await ManualItemDialog.show(context);
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await fill();
    await tester.tap(find.byKey(const Key('manual-item-submit')));
    await tester.pumpAndSettle();

    return result;
  }

  testWidgets('mengembalikan item manual dengan keterangan, jumlah, dan harga', (
    tester,
  ) async {
    final result = await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-item-description-field')),
          'Air mineral botol',
        );
        await tester.enterText(
          find.byKey(const Key('manual-item-quantity-field')),
          '3',
        );
        await tester.enterText(
          find.byKey(const Key('manual-item-price-field')),
          '4000',
        );
        await tester.pump();
      },
    );

    expect(result, isNotNull);
    expect(result!.productName, 'Air mineral botol');
    expect(result.quantity, 3);
    expect(result.unitPrice, 4000);
    expect(result.totalItemPrice, 12000);
    expect(result.isManual, isTrue);
  });

  testWidgets('subtotal mengikuti jumlah dan harga yang diketik', (
    tester,
  ) async {
    await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-item-description-field')),
          'Roti bakar',
        );
        await tester.enterText(
          find.byKey(const Key('manual-item-quantity-field')),
          '2',
        );
        await tester.enterText(
          find.byKey(const Key('manual-item-price-field')),
          '15000',
        );
        await tester.pump();

        expect(find.text('Subtotal: Rp 30.000'), findsOneWidget);
      },
    );
  });

  testWidgets('menolak keterangan kosong dan harga nol', (tester) async {
    final result = await openAndSubmit(
      tester,
      fill: () async {
        await tester.enterText(
          find.byKey(const Key('manual-item-price-field')),
          '0',
        );
        await tester.pump();
      },
    );

    expect(result, isNull);
    // Dialog tetap terbuka dan menampilkan dua kesalahan validasi.
    expect(find.text('Keterangan wajib diisi'), findsOneWidget);
    expect(find.text('Harga harus lebih dari 0'), findsOneWidget);
  });
}
