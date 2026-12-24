import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/pos_export_service.dart';
import 'package:inventory/services/pos_import_service.dart';

void main() {
  final transaction = PosTransaction(
    id: 'trx-1',
    orderNumber: 7,
    items: [
      PosTransactionItem(
        productId: 'kopi',
        productName: 'Kopi Dingin',
        quantity: 2,
        unitPrice: 25000,
        totalItemPrice: 50000,
        variantId: 'v-ice',
        variantName: 'Dingin',
        addOnIds: const ['a-shot', 'a-sugar'],
        addOnNames: const ['Extra Shot', 'Extra Sugar'],
        unitCogs: 12000,
      ),
    ],
    subtotal: 50000,
    tax: 5000,
    discount: 2000,
    total: 53000,
    paymentMethod: PaymentMethod.eWallet,
    transactionDate: DateTime.fromMillisecondsSinceEpoch(1767225600000),
  );

  group('JSON', () {
    test(
      'round-trip mempertahankan varian, add-on, dan metode bayar',
      () async {
        final json = await PosExportService().exportTransactionsToJson([
          transaction,
        ]);

        final imported = PosImportService().importTransactionsFromJson(json);

        expect(imported, hasLength(1));
        final result = imported.single;
        expect(result.paymentMethod, PaymentMethod.eWallet);
        expect(result.orderNumber, 7);
        expect(result.receiptNumber, '#007');
        expect(result.items.single.variantId, 'v-ice');
        expect(result.items.single.variantName, 'Dingin');
        expect(result.items.single.addOnIds, ['a-shot', 'a-sugar']);
        expect(result.items.single.addOnNames, ['Extra Shot', 'Extra Sugar']);
        expect(result.items.single.unitCogs, 12000);
      },
    );

    test('file lama tanpa field opsional tetap bisa diimpor', () {
      const legacy = '''
      [
        {
          "id": "old-1",
          "date": 1767225600000,
          "subtotal": 10000,
          "tax": 0,
          "discount": 0,
          "total": 10000,
          "items": [
            {
              "productId": "teh",
              "productName": "Teh",
              "quantity": 1,
              "unitPrice": 10000,
              "totalItemPrice": 10000
            }
          ]
        }
      ]
      ''';

      final imported = PosImportService().importTransactionsFromJson(legacy);

      expect(imported.single.paymentMethod, PaymentMethod.cash);
      expect(imported.single.orderNumber, isNull);
      expect(imported.single.items.single.variantId, isNull);
      expect(imported.single.items.single.addOnIds, isEmpty);
    });

    test('menerima metode bayar berupa teks tampilan dan indeks lama', () {
      const json = '''
      [
        {
          "id": "old-2",
          "date": 1767225600000,
          "paymentMethod": "E-Wallet",
          "items": [
            {
              "productId": "teh",
              "productName": "Teh",
              "quantity": 1,
              "unitPrice": 10000,
              "totalItemPrice": 10000
            }
          ]
        },
        {
          "id": "old-3",
          "date": 1767225600000,
          "paymentMethod": 2,
          "items": [
            {
              "productId": "teh",
              "productName": "Teh",
              "quantity": 1,
              "unitPrice": 10000,
              "totalItemPrice": 10000
            }
          ]
        }
      ]
      ''';

      final imported = PosImportService().importTransactionsFromJson(json);

      expect(imported[0].paymentMethod, PaymentMethod.eWallet);
      expect(imported[1].paymentMethod, PaymentMethod.transfer);
    });
  });

  group('CSV', () {
    test(
      'round-trip mempertahankan varian, add-on, dan metode bayar',
      () async {
        final csv = await PosExportService().exportTransactionsToCsv([
          transaction,
        ]);

        final imported = PosImportService().importTransactionsFromCsv(csv);

        expect(imported, hasLength(1));
        final result = imported.single;
        expect(result.paymentMethod, PaymentMethod.eWallet);
        expect(result.orderNumber, 7);
        expect(result.receiptNumber, '#007');
        expect(result.items.single.variantId, 'v-ice');
        expect(result.items.single.variantName, 'Dingin');
        expect(result.items.single.addOnIds, ['a-shot', 'a-sugar']);
        expect(result.items.single.addOnNames, ['Extra Shot', 'Extra Sugar']);
        expect(result.items.single.unitCogs, 12000);
      },
    );

    test('file CSV 11 kolom lama tetap bisa diimpor', () {
      const legacy =
          'Transaction ID,Date,Product ID,Product Name,Quantity,Unit Price,'
          'Item Total,Subtotal,Tax,Discount,Total\n'
          'old-1,1767225600000,teh,Teh,1,10000,10000,10000,0,0,10000\n';

      final imported = PosImportService().importTransactionsFromCsv(legacy);

      expect(imported.single.paymentMethod, PaymentMethod.cash);
      expect(imported.single.orderNumber, isNull);
      expect(imported.single.items.single.variantId, isNull);
      expect(imported.single.items.single.addOnIds, isEmpty);
    });

    test('kolom opsional tambahan dibaca berdasarkan nama header', () {
      const csv =
          'Transaction ID,Date,Product ID,Product Name,Quantity,Unit Price,'
          'Item Total,Subtotal,Tax,Discount,Total,Payment Method,Variant ID,'
          'Variant Name,Add-on IDs,Add-on Names,Unit COGS\n'
          'trx-9,1767225600000,kopi,Kopi,1,25000,25000,25000,0,0,25000,'
          'Kartu,v-ice,Dingin,"[""a-shot""]","[""Extra Shot""]",12000\n';

      final imported = PosImportService().importTransactionsFromCsv(csv);

      final result = imported.single;
      expect(result.paymentMethod, PaymentMethod.card);
      expect(result.items.single.variantId, 'v-ice');
      expect(result.items.single.variantName, 'Dingin');
      expect(result.items.single.addOnIds, ['a-shot']);
      expect(result.items.single.addOnNames, ['Extra Shot']);
      expect(result.items.single.unitCogs, 12000);
    });
  });
}
