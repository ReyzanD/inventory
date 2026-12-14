import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/receipt.dart';
import 'package:inventory/services/esc_pos_builder.dart';

PosTransaction sale({
  TransactionStatus status = TransactionStatus.completed,
  List<RefundLine> refunds = const [],
  String? reference,
}) {
  return PosTransaction(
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
    discount: 5000,
    total: 35000,
    paymentMethod: PaymentMethod.transfer,
    paymentReference: reference,
    transactionDate: DateTime(2026, 12, 10, 9, 30),
    status: status,
    refundLines: refunds,
  );
}

void main() {
  test('58 mm receipt lines fit the paper width', () {
    final receipt = Receipt.fromTransaction(
      sale(reference: 'TRX-99'),
      storeName: 'Kopi Senja',
      header: 'Jl. Merdeka 1',
      footer: 'Terima kasih',
      cashierName: 'Sari',
    );
    final lines = const EscPosBuilder(paperWidthMm: 58).buildLines(receipt);

    expect(lines.every((line) => line.length <= 32), isTrue);
    expect(lines.first, '=' * 32);
    expect(lines.any((line) => line.contains('Kopi Senja')), isTrue);
    expect(lines.any((line) => line.contains('Jl. Merdeka 1')), isTrue);
    expect(
      lines.any((line) => line.contains('Sari')),
      isTrue,
      reason: 'Kasir tercetak',
    );
    expect(lines.any((line) => line.contains('TOTAL')), isTrue);
    expect(lines.any((line) => line.contains('TRX-99')), isTrue);
  });

  test('80 mm receipt uses wider columns', () {
    final receipt = Receipt.fromTransaction(
      sale(),
      storeName: 'Kopi Senja',
    );
    final lines = const EscPosBuilder(paperWidthMm: 80).buildLines(receipt);
    expect(lines.first, '=' * 48);
    expect(lines.every((line) => line.length <= 48), isTrue);
  });

  test('void and refund are marked on the receipt', () {
    final voided = Receipt.fromTransaction(
      sale(status: TransactionStatus.voided),
      storeName: 'Kopi Senja',
    );
    final voidLines = const EscPosBuilder().buildLines(voided);
    expect(voidLines.any((line) => line.contains('*** VOID ***')), isTrue);
    expect(voided.total, 0);

    final refunded = Receipt.fromTransaction(
      sale(
        status: TransactionStatus.refunded,
        refunds: const [
          RefundLine(
            productId: 'kopi',
            productName: 'Kopi Susu',
            quantity: 1,
            amount: 20000,
          ),
        ],
      ),
      storeName: 'Kopi Senja',
    );
    expect(
      const EscPosBuilder().buildLines(refunded).any(
        (line) => line.contains('*** REFUND ***'),
      ),
      isTrue,
    );
    expect(refunded.lines.single.quantity, 1);
    expect(refunded.total, 15000);
  });

  test('ESC/POS bytes start with init, hold text and end with a cut', () {
    final receipt = Receipt.fromTransaction(sale(), storeName: 'Kopi Senja');
    final bytes = const EscPosBuilder().buildBytes(receipt);

    expect(bytes.sublist(0, 2), [0x1B, 0x40]);
    expect(bytes.sublist(bytes.length - 4), [0x1D, 0x56, 0x42, 0x00]);

    final text = String.fromCharCodes(bytes);
    expect(text, contains('Kopi Senja'));
    expect(text, contains('TOTAL'));
  });
}
