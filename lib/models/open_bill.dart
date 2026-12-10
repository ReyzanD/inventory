import 'dart:convert';

import 'pos_transaction.dart';

/// Bill yang ditahan (open bill) di POS: keranjang yang belum dibayar dan bisa
/// dilanjutkan lagi nanti, mis. pelanggan yang masih menambah pesanan.
class OpenBill {
  final String id;

  /// Nama bill yang ditampilkan ke kasir, mis. `Meja 3` atau `Bill #2`.
  final String label;
  final List<PosTransactionItem> items;

  /// Tarif pajak dalam persen, mengikuti field di keranjang.
  final double taxRate;

  /// Diskon dalam rupiah.
  final double discount;
  final DateTime createdAt;
  final DateTime updatedAt;

  OpenBill({
    required this.id,
    required this.label,
    required this.items,
    this.taxRate = 0,
    this.discount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.totalItemPrice);

  double get taxAmount => subtotal * (taxRate / 100);

  double get total => subtotal + taxAmount - discount;

  /// Jumlah unit (bukan jenis item), untuk ringkasan di daftar bill.
  int get unitCount => items.fold(0, (sum, item) => sum + item.quantity);

  OpenBill copyWith({
    String? label,
    List<PosTransactionItem>? items,
    double? taxRate,
    double? discount,
    DateTime? updatedAt,
  }) {
    return OpenBill(
      id: id,
      label: label ?? this.label,
      items: items ?? this.items,
      taxRate: taxRate ?? this.taxRate,
      discount: discount ?? this.discount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'items': jsonEncode(items.map(_itemToMap).toList()),
      'taxRate': taxRate,
      'discount': discount,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory OpenBill.fromMap(Map<String, dynamic> map) {
    final rawItems = map['items'] as String?;
    final decoded = rawItems != null && rawItems.isNotEmpty
        ? jsonDecode(rawItems) as List<dynamic>
        : const <dynamic>[];

    return OpenBill(
      id: map['id'] as String,
      label: map['label'] as String? ?? '',
      items: decoded
          .map((item) => _itemFromMap(Map<String, dynamic>.from(item as Map)))
          .toList(),
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num).toInt(),
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['updatedAt'] as num).toInt(),
      ),
    );
  }

  static Map<String, dynamic> _itemToMap(PosTransactionItem item) {
    return {
      'productId': item.productId,
      'productName': item.productName,
      'quantity': item.quantity,
      'unitPrice': item.unitPrice,
      'totalItemPrice': item.totalItemPrice,
      'variantId': item.variantId,
      'variantName': item.variantName,
      'addOnIds': item.addOnIds,
      'addOnNames': item.addOnNames,
    };
  }

  static PosTransactionItem _itemFromMap(Map<String, dynamic> map) {
    return PosTransactionItem(
      productId: map['productId'] as String,
      productName: map['productName'] as String,
      quantity: (map['quantity'] as num).toInt(),
      unitPrice: (map['unitPrice'] as num).toDouble(),
      totalItemPrice: (map['totalItemPrice'] as num).toDouble(),
      variantId: map['variantId'] as String?,
      variantName: map['variantName'] as String?,
      addOnIds:
          (map['addOnIds'] as List<dynamic>?)
              ?.map((value) => value as String)
              .toList() ??
          const [],
      addOnNames:
          (map['addOnNames'] as List<dynamic>?)
              ?.map((value) => value as String)
              .toList() ??
          const [],
    );
  }
}
