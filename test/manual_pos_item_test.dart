import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/open_bill.dart';
import 'package:inventory/models/pos_transaction.dart';

void main() {
  group('PosTransactionItem.manual', () {
    test('ditandai manual dan totalnya harga dikali jumlah', () {
      final item = PosTransactionItem.manual(
        description: 'Air mineral botol',
        quantity: 3,
        unitPrice: 4000,
      );

      expect(item.isManual, isTrue);
      expect(item.productName, 'Air mineral botol');
      expect(item.quantity, 3);
      expect(item.unitPrice, 4000);
      expect(item.totalItemPrice, 12000);
      expect(item.variantId, isNull);
      expect(item.addOnIds, isEmpty);
    });

    test('setiap baris manual punya ID sendiri agar tidak tergabung', () {
      final first = PosTransactionItem.manual(
        description: 'Air mineral botol',
        quantity: 1,
        unitPrice: 4000,
      );
      final second = PosTransactionItem.manual(
        description: 'Air mineral botol',
        quantity: 1,
        unitPrice: 4000,
      );

      expect(first.productId, isNot(second.productId));
      expect(first.isSameItem(second), isFalse);
    });

    test('item produk biasa tidak dianggap manual', () {
      final product = PosTransactionItem(
        productId: 'product-1',
        productName: 'Kopi Susu',
        quantity: 1,
        unitPrice: 20000,
        totalItemPrice: 20000,
      );

      expect(product.isManual, isFalse);
    });
  });

  test('transaksi POS menghitung total termasuk item manual', () {
    final transaction = PosTransaction.create(
      id: 'trx-1',
      items: [
        PosTransactionItem(
          productId: 'product-1',
          productName: 'Kopi Susu',
          quantity: 2,
          unitPrice: 20000,
          totalItemPrice: 40000,
        ),
        PosTransactionItem.manual(
          description: 'Air mineral botol',
          quantity: 1,
          unitPrice: 5000,
        ),
      ],
      taxRate: 0.1,
      discount: 5000,
    );

    expect(transaction.subtotal, 45000);
    expect(transaction.tax, closeTo(4500, 0.001));
    expect(transaction.total, 44500);
  });

  test('item manual bertahan saat bill ditahan dan dibuka lagi', () {
    final bill = OpenBill(
      id: 'bill-1',
      label: 'Meja 2',
      items: [
        PosTransactionItem.manual(
          description: 'Roti bakar',
          quantity: 2,
          unitPrice: 15000,
        ),
      ],
      createdAt: DateTime(2026, 12, 10, 9),
      updatedAt: DateTime(2026, 12, 10, 9),
    );

    final restored = OpenBill.fromMap(bill.toMap());

    expect(restored.items, hasLength(1));
    expect(restored.items.single.isManual, isTrue);
    expect(restored.items.single.productName, 'Roti bakar');
    expect(restored.items.single.quantity, 2);
    expect(restored.subtotal, 30000);
  });
}
