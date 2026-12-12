import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/utils/shift_reconciliation.dart';

PosTransaction _transaction({
  required String id,
  required double total,
  PaymentMethod method = PaymentMethod.cash,
}) {
  return PosTransaction(
    id: id,
    items: const [],
    subtotal: total,
    tax: 0,
    discount: 0,
    total: total,
    paymentMethod: method,
    transactionDate: DateTime(2026, 1, 1),
  );
}

void main() {
  group('ShiftReconciliation', () {
    test('menandai cocok saat semua transaksi dan metode sama', () {
      final reported = [
        _transaction(id: 'a', total: 10000),
        _transaction(id: 'b', total: 25000, method: PaymentMethod.transfer),
      ];

      final result = ShiftReconciliation.build(
        reported: reported,
        imported: reported,
      );

      expect(result.totalMatched, isTrue);
      expect(result.hasMismatch, isFalse);
      expect(result.paymentMethods, hasLength(2));
      expect(result.paymentMethods.every((method) => method.isMatched), isTrue);
      expect(result.missingTransactionIds, isEmpty);
    });

    test('menghitung selisih per metode pembayaran', () {
      final result = ShiftReconciliation.build(
        reported: [
          _transaction(id: 'a', total: 20000),
          _transaction(id: 'b', total: 30000, method: PaymentMethod.transfer),
        ],
        imported: [
          _transaction(id: 'a', total: 20000),
          _transaction(id: 'b', total: 25000, method: PaymentMethod.transfer),
        ],
      );

      final transfer = result.paymentMethods.firstWhere(
        (method) => method.method == PaymentMethod.transfer,
      );

      expect(result.totalVariance, -5000);
      expect(result.totalMatched, isFalse);
      expect(result.hasMismatch, isTrue);
      expect(transfer.reported, 30000);
      expect(transfer.imported, 25000);
      expect(transfer.variance, -5000);
      expect(transfer.isMatched, isFalse);
    });

    test('transaksi yang gagal masuk dilaporkan sebagai belum masuk', () {
      final result = ShiftReconciliation.build(
        reported: [
          _transaction(id: 'a', total: 10000),
          _transaction(id: 'gagal', total: 15000),
        ],
        imported: [_transaction(id: 'a', total: 10000)],
      );

      expect(result.missingTransactionIds, {'gagal'});
      expect(result.reportedTotal, 25000);
      expect(result.importedTotal, 10000);
      expect(result.hasMismatch, isTrue);
    });

    test('metode yang hanya ada di laporan tetap ditampilkan', () {
      final result = ShiftReconciliation.build(
        reported: [
          _transaction(id: 'a', total: 10000, method: PaymentMethod.eWallet),
        ],
        imported: const [],
      );

      expect(result.paymentMethods, hasLength(1));
      expect(result.paymentMethods.single.method, PaymentMethod.eWallet);
      expect(result.paymentMethods.single.isVisible, isTrue);
      expect(result.paymentMethods.single.importedCount, 0);
    });
  });
}
