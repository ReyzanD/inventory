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
  final String? variantId; // Selected variant ID
  final String? variantName; // Selected variant name (for display)
  final List<String> addOnIds; // Selected add-on IDs
  final List<String> addOnNames; // Selected add-on names (for display)

  /// HPP per unit saat transaksi terjadi.
  ///
  /// Disimpan supaya laporan lama tidak ikut berubah ketika harga bahan atau
  /// resep diubah hari ini. Null pada transaksi lama: laporan memakai HPP
  /// saat ini sebagai cadangan.
  final double? unitCogs;

  PosTransactionItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalItemPrice,
    this.variantId,
    this.variantName,
    this.addOnIds = const [],
    this.addOnNames = const [],
    this.unitCogs,
  });

  PosTransactionItem copyWith({
    String? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? totalItemPrice,
    String? variantId,
    String? variantName,
    List<String>? addOnIds,
    List<String>? addOnNames,
    double? unitCogs,
  }) {
    return PosTransactionItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalItemPrice: totalItemPrice ?? this.totalItemPrice,
      variantId: variantId ?? this.variantId,
      variantName: variantName ?? this.variantName,
      addOnIds: addOnIds ?? this.addOnIds,
      addOnNames: addOnNames ?? this.addOnNames,
      unitCogs: unitCogs ?? this.unitCogs,
    );
  }

  // Helper method to check if two items are the same (same product + variant + add-ons)
  bool isSameItem(PosTransactionItem other) {
    if (productId != other.productId) return false;
    if (variantId != other.variantId) return false;
    if (addOnIds.length != other.addOnIds.length) return false;

    // Check if add-on IDs match (order doesn't matter)
    final sortedThis = List<String>.from(addOnIds)..sort();
    final sortedOther = List<String>.from(other.addOnIds)..sort();
    for (int i = 0; i < sortedThis.length; i++) {
      if (sortedThis[i] != sortedOther[i]) return false;
    }

    return true;
  }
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
      // Simpan salinan agar perubahan pada list keranjang setelah transaksi
      // tidak mengosongkan item transaksi yang sudah tersimpan.
      items: List<PosTransactionItem>.from(items),
      subtotal: subtotal,
      tax: taxAmount,
      discount: discountAmount,
      total: total,
      paymentMethod: paymentMethod,
      transactionDate: DateTime.now(),
    );
  }
}
