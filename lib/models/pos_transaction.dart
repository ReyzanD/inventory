import 'dart:convert';

import 'package:intl/intl.dart';

enum PaymentMethod {
  cash, // Tunai
  card, // Kartu (Debit/Kredit)
  transfer, // Transfer Bank
  eWallet, // E-Wallet (OVO, GoPay, dll)
  other, // Lain-lain
}

/// Status transaksi. Transaksi tidak pernah dihapus untuk pembatalan biasa:
/// statusnya diubah supaya jejak uang dan stok tetap ada.
enum TransactionStatus {
  completed,
  voided,
  refunded;

  static TransactionStatus fromName(Object? value) {
    final name = value?.toString();
    return TransactionStatus.values.firstWhere(
      (status) => status.name == name,
      orElse: () => TransactionStatus.completed,
    );
  }
}

/// Satu baris barang yang dikembalikan (refund sebagian).
class RefundLine {
  final String productId;
  final String productName;
  final int quantity;
  final double amount;
  final String? variantId;
  final String? variantName;

  const RefundLine({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.amount,
    this.variantId,
    this.variantName,
  });

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'amount': amount,
    'variantId': variantId,
    'variantName': variantName,
  };

  factory RefundLine.fromMap(Map<String, dynamic> map) => RefundLine(
    productId: map['productId']?.toString() ?? '',
    productName: map['productName']?.toString() ?? '',
    quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    amount: (map['amount'] as num?)?.toDouble() ?? 0,
    variantId: map['variantId']?.toString(),
    variantName: map['variantName']?.toString(),
  );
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

  /// Kunci baris: produk + varian + add-on.
  String get lineKey {
    final ids = List<String>.from(addOnIds)..sort();
    return '$productId|${variantId ?? ''}|${ids.join(',')}';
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

  /// Nomor antrean/transaksi harian yang ditampilkan di struk. Null untuk
  /// transaksi lama atau impor yang belum punya nomor.
  final int? orderNumber;
  final List<PosTransactionItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final DateTime transactionDate;
  final String transactionDateFormatted;

  /// Status pembatalan. Transaksi lama tidak punya kolom ini dan dianggap
  /// selesai.
  final TransactionStatus status;

  final String? voidReason;
  final DateTime? voidAt;
  final String? voidBy;

  /// Barang yang dikembalikan (refund sebagian). Kosong untuk void penuh.
  final List<RefundLine> refundLines;
  final String? refundReason;
  final DateTime? refundAt;
  final String? refundBy;

  /// Nomor referensi pembayaran non-tunai (transfer/e-wallet/kartu).
  final String? paymentReference;

  PosTransaction({
    required this.id,
    this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    this.paymentMethod = PaymentMethod.cash,
    required this.transactionDate,
    this.status = TransactionStatus.completed,
    this.voidReason,
    this.voidAt,
    this.voidBy,
    this.refundLines = const [],
    this.refundReason,
    this.refundAt,
    this.refundBy,
    this.paymentReference,
  }) : transactionDateFormatted = DateFormat(
         'yyyy-MM-dd HH:mm',
       ).format(transactionDate);

  bool get isVoided => status == TransactionStatus.voided;

  bool get isRefunded => status == TransactionStatus.refunded;

  /// Nomor singkat yang dicetak di struk pelanggan maupun barista.
  String get receiptNumber {
    final number = orderNumber;
    if (number != null && number > 0) {
      return '#${number.toString().padLeft(3, '0')}';
    }
    final compact = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (compact.isEmpty) return '#-';
    final short = compact.length <= 6
        ? compact
        : compact.substring(compact.length - 6);
    return '#$short';
  }

  /// Uang yang benar-benar diterima setelah void dan refund.
  double get refundAmount =>
      refundLines.fold<double>(0, (sum, line) => sum + line.amount);

  double get netTotal => isVoided ? 0 : total - refundAmount;

  /// Barang yang masih dianggap terjual (setelah refund sebagian).
  ///
  /// Dipakai laporan HPP dan hitungan unit. Transaksi yang di-void tidak
  /// menyumbang apa pun.
  List<PosTransactionItem> get effectiveItems {
    if (isVoided) return const [];
    if (refundLines.isEmpty) return items;

    // Refund dicatat per produk + varian; add-on tidak dirinci terpisah.
    final refundedByLine = <String, int>{};
    for (final line in refundLines) {
      final key = '${line.productId}|${line.variantId ?? ''}';
      refundedByLine.update(
        key,
        (value) => value + line.quantity,
        ifAbsent: () => line.quantity,
      );
    }

    final result = <PosTransactionItem>[];
    for (final item in items) {
      final refunded =
          refundedByLine['${item.productId}|${item.variantId ?? ''}'] ?? 0;
      final remaining = item.quantity - refunded;
      if (remaining <= 0) continue;
      if (remaining == item.quantity) {
        result.add(item);
      } else {
        result.add(
          item.copyWith(
            quantity: remaining,
            totalItemPrice: item.unitPrice * remaining,
          ),
        );
      }
    }
    return result;
  }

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

  PosTransaction copyWith({
    int? orderNumber,
    List<PosTransactionItem>? items,
    double? subtotal,
    double? tax,
    double? discount,
    double? total,
    PaymentMethod? paymentMethod,
    DateTime? transactionDate,
    TransactionStatus? status,
    String? voidReason,
    DateTime? voidAt,
    String? voidBy,
    List<RefundLine>? refundLines,
    String? refundReason,
    DateTime? refundAt,
    String? refundBy,
    String? paymentReference,
  }) {
    return PosTransaction(
      id: id,
      orderNumber: orderNumber ?? this.orderNumber,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionDate: transactionDate ?? this.transactionDate,
      status: status ?? this.status,
      voidReason: voidReason ?? this.voidReason,
      voidAt: voidAt ?? this.voidAt,
      voidBy: voidBy ?? this.voidBy,
      refundLines: refundLines ?? this.refundLines,
      refundReason: refundReason ?? this.refundReason,
      refundAt: refundAt ?? this.refundAt,
      refundBy: refundBy ?? this.refundBy,
      paymentReference: paymentReference ?? this.paymentReference,
    );
  }

  /// Bentuk JSON yang dipakai file shift dan backup.
  Map<String, dynamic> toHandoffMap() => {
    'id': id,
    'orderNumber': orderNumber,
    'date': transactionDate.millisecondsSinceEpoch,
    'subtotal': subtotal,
    'tax': tax,
    'discount': discount,
    'total': total,
    'paymentMethod': paymentMethod.name,
    'status': status.name,
    'voidReason': voidReason,
    'voidAt': voidAt?.millisecondsSinceEpoch,
    'voidBy': voidBy,
    'refundLines': refundLines.map((line) => line.toMap()).toList(),
    'refundReason': refundReason,
    'refundAt': refundAt?.millisecondsSinceEpoch,
    'refundBy': refundBy,
    'paymentReference': paymentReference,
    'items': items
        .map(
          (item) => {
            'productId': item.productId,
            'productName': item.productName,
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
            'totalItemPrice': item.totalItemPrice,
            'variantId': item.variantId,
            'variantName': item.variantName,
            'addOnIds': item.addOnIds,
            'addOnNames': item.addOnNames,
            'unitCogs': item.unitCogs,
          },
        )
        .toList(),
  };

  /// Membaca satu transaksi dari JSON shift. File lama tanpa status/refund
  /// tetap menjadi transaksi selesai.
  factory PosTransaction.fromHandoffMap(dynamic value) {
    final map = Map<String, dynamic>.from(value as Map);
    final items = (map['items'] as List<dynamic>? ?? []).map((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      return PosTransactionItem(
        productId: item['productId']?.toString() ?? '',
        productName: item['productName']?.toString() ?? '',
        quantity: (item['quantity'] as num?)?.toInt() ?? 0,
        unitPrice: (item['unitPrice'] as num?)?.toDouble() ?? 0.0,
        totalItemPrice: (item['totalItemPrice'] as num?)?.toDouble() ?? 0.0,
        variantId: item['variantId']?.toString(),
        variantName: item['variantName']?.toString(),
        addOnIds: (item['addOnIds'] as List<dynamic>? ?? [])
            .map((id) => id.toString())
            .toList(),
        addOnNames: (item['addOnNames'] as List<dynamic>? ?? [])
            .map((name) => name.toString())
            .toList(),
        unitCogs: (item['unitCogs'] as num?)?.toDouble(),
      );
    }).toList();

    final rawRefunds = map['refundLines'];
    final refundLines = rawRefunds is List
        ? rawRefunds
              .whereType<Map>()
              .map(
                (line) => RefundLine.fromMap(Map<String, dynamic>.from(line)),
              )
              .toList()
        : const <RefundLine>[];

    int? millis(Object? raw) => (raw as num?)?.toInt();

    return PosTransaction(
      id: map['id']?.toString() ?? '',
      orderNumber: (map['orderNumber'] as num?)?.toInt(),
      items: items,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: PaymentMethod.values.firstWhere(
        (method) => method.name == map['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      transactionDate: DateTime.fromMillisecondsSinceEpoch(
        (map['date'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
      status: TransactionStatus.fromName(map['status']),
      voidReason: map['voidReason']?.toString(),
      voidAt: millis(map['voidAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis(map['voidAt'])!),
      voidBy: map['voidBy']?.toString(),
      refundLines: refundLines,
      refundReason: map['refundReason']?.toString(),
      refundAt: millis(map['refundAt']) == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis(map['refundAt'])!),
      refundBy: map['refundBy']?.toString(),
      paymentReference: map['paymentReference']?.toString(),
    );
  }

  /// Refund lines sebagai JSON untuk kolom database.
  String get refundLinesJson =>
      jsonEncode(refundLines.map((line) => line.toMap()).toList());

  // Calculate subtotal, tax, and total
  static PosTransaction create({
    required String id,
    int? orderNumber,
    DateTime? transactionDate,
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
      orderNumber: orderNumber,
      // Simpan salinan agar perubahan pada list keranjang setelah transaksi
      // tidak mengosongkan item transaksi yang sudah tersimpan.
      items: List<PosTransactionItem>.from(items),
      subtotal: subtotal,
      tax: taxAmount,
      discount: discountAmount,
      total: total,
      paymentMethod: paymentMethod,
      transactionDate: transactionDate ?? DateTime.now(),
    );
  }
}
