import 'package:intl/intl.dart';

enum PaymentMethod {
  cash, // Tunai
  card, // Kartu (Debit/Kredit)
  transfer, // Transfer Bank
  eWallet, // E-Wallet (OVO, GoPay, dll)
  other, // Lain-lain
}

class PosTransactionItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalItemPrice;

  PosTransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalItemPrice,
  });
}

class PosTransaction {
  final String id;
  final List<PosTransactionItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final DateTime transactionDate;
  final String transactionDateFormatted;

  PosTransaction({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    this.paymentMethod = PaymentMethod.cash,
    required this.transactionDate,
  }) : transactionDateFormatted = DateFormat(
         'yyyy-MM-dd HH:mm',
       ).format(transactionDate);

  String get paymentMethodName {
    switch (paymentMethod) {
      case PaymentMethod.cash:
        return 'Tunai';
      case PaymentMethod.card:
        return 'Kartu';
      case PaymentMethod.transfer:
        return 'Transfer';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.other:
        return 'Lain-lain';
    }
  }

  // Calculate subtotal, tax, and total
  static PosTransaction create({
    required String id,
    required List<PosTransactionItem> items,
    double taxRate = 0.0,
    double discount = 0.0,
    PaymentMethod paymentMethod = PaymentMethod.cash,
  }) {
    double subtotal = items.fold(0, (sum, item) => sum + item.totalItemPrice);
    double taxAmount = subtotal * taxRate;
    double discountAmount = discount;
    double total = subtotal + taxAmount - discountAmount;

    return PosTransaction(
      id: id,
      items: items,
      subtotal: subtotal,
      tax: taxAmount,
      discount: discountAmount,
      total: total,
      paymentMethod: paymentMethod,
      transactionDate: DateTime.now(),
    );
  }
}
