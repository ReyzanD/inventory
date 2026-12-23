import 'dart:convert';

import '../utils/type_converter.dart';
import 'pos_transaction.dart';

/// Rekap satu shift kasir yang sudah ditutup.
///
/// Disimpan di database agar rekap tidak hilang saat pengaturan shift di
/// perangkat direset, dan supaya pemilik bisa menelusuri selisih kas antar
/// shift.
class ShiftReport {
  final String id;
  final DateTime startedAt;
  final DateTime closedAt;
  final String cashierName;
  final String storeName;
  final int transactionCount;
  final double totalSales;
  final double cashSales;
  final double drawerExpenses;
  final double openingCash;
  final double expectedCash;

  /// Uang fisik yang dihitung kasir saat menutup shift.
  final double countedCash;
  final double cogs;
  final double grossProfit;

  /// Harga pokok limbah shift ini, dipisahkan dari HPP penjualan.
  final double wasteTotal;

  /// Total penjualan per metode pembayaran, dengan nama enum sebagai kunci.
  final Map<String, double> paymentBreakdown;

  /// Barang terjual per metode pembayaran: nama metode -> (nama produk ->
  /// jumlah). Dipakai laporan agar kasir dan pemilik tahu barang apa dibayar
  /// dengan metode apa.
  final Map<String, Map<String, int>> itemsByPayment;

  const ShiftReport({
    required this.id,
    required this.startedAt,
    required this.closedAt,
    required this.cashierName,
    required this.storeName,
    required this.transactionCount,
    required this.totalSales,
    required this.cashSales,
    required this.drawerExpenses,
    required this.openingCash,
    required this.expectedCash,
    required this.countedCash,
    required this.cogs,
    required this.grossProfit,
    this.wasteTotal = 0,
    this.paymentBreakdown = const {},
    this.itemsByPayment = const {},
  });

  /// Positif berarti kas lebih, negatif berarti kas kurang.
  double get variance => countedCash - expectedCash;

  bool get hasVariance => variance.abs() >= 0.5;

  bool get hasPaymentBreakdown =>
      paymentBreakdown.values.any((total) => total != 0);

  bool get hasItemsByPayment =>
      itemsByPayment.values.any((items) => items.isNotEmpty);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startedAt': startedAt.millisecondsSinceEpoch,
      'closedAt': closedAt.millisecondsSinceEpoch,
      'cashierName': cashierName,
      'storeName': storeName,
      'transactionCount': transactionCount,
      'totalSales': totalSales,
      'cashSales': cashSales,
      'drawerExpenses': drawerExpenses,
      'openingCash': openingCash,
      'expectedCash': expectedCash,
      'countedCash': countedCash,
      'cogs': cogs,
      'grossProfit': grossProfit,
      'wasteTotal': wasteTotal,
      'paymentBreakdown': paymentBreakdown.isEmpty
          ? null
          : jsonEncode(paymentBreakdown),
      'itemsByPayment': itemsByPayment.isEmpty
          ? null
          : jsonEncode(itemsByPayment),
    };
  }

  factory ShiftReport.fromMap(Map<String, dynamic> map) {
    return ShiftReport(
      id: TypeConverter.toStringValue(map['id']),
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        TypeConverter.toInt(map['startedAt']),
      ),
      closedAt: DateTime.fromMillisecondsSinceEpoch(
        TypeConverter.toInt(map['closedAt']),
      ),
      cashierName: TypeConverter.toStringValue(map['cashierName']),
      storeName: TypeConverter.toStringValue(map['storeName']),
      transactionCount: TypeConverter.toInt(map['transactionCount']),
      totalSales: TypeConverter.toDouble(map['totalSales']),
      cashSales: TypeConverter.toDouble(map['cashSales']),
      drawerExpenses: TypeConverter.toDouble(map['drawerExpenses']),
      openingCash: TypeConverter.toDouble(map['openingCash']),
      expectedCash: TypeConverter.toDouble(map['expectedCash']),
      countedCash: TypeConverter.toDouble(map['countedCash']),
      cogs: TypeConverter.toDouble(map['cogs']),
      grossProfit: TypeConverter.toDouble(map['grossProfit']),
      wasteTotal: TypeConverter.toDouble(map['wasteTotal']),
      paymentBreakdown: _decodeBreakdown(map['paymentBreakdown']),
      itemsByPayment: _decodeItemsByPayment(map['itemsByPayment']),
    );
  }

  /// Barang yang masih terjual pada tiap metode pembayaran, dihitung dari
  /// transaksi (tanpa void, dan jumlah refund sudah dikurangi).
  static Map<String, Map<String, int>> itemsByPaymentFromTransactions(
    Iterable<PosTransaction> transactions,
  ) {
    final result = <String, Map<String, int>>{};
    for (final transaction in transactions) {
      if (transaction.isVoided) continue;
      for (final item in transaction.effectiveItems) {
        final bucket = result.putIfAbsent(
          transaction.paymentMethod.name,
          () => <String, int>{},
        );
        bucket.update(
          item.productName,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    return result;
  }

  /// Urutan metode pembayaran sesuai urutan enum; kunci yang tidak dikenal
  /// diletakkan di akhir.
  static List<String> sortedPaymentKeys(Iterable<String> keys) {
    final order = PaymentMethod.values
        .map((method) => method.name)
        .toList();
    return keys.toList()
      ..sort((a, b) {
        final indexA = order.indexOf(a);
        final indexB = order.indexOf(b);
        if (indexA == -1 && indexB == -1) return a.compareTo(b);
        if (indexA == -1) return 1;
        if (indexB == -1) return -1;
        return indexA.compareTo(indexB);
      });
  }

  /// Barang terlaris lebih dulu, lalu urut nama.
  static List<MapEntry<String, int>> sortedItems(Map<String, int> items) {
    return items.entries.toList()
      ..sort((a, b) {
        final byQty = b.value.compareTo(a.value);
        return byQty != 0 ? byQty : a.key.compareTo(b.key);
      });
  }

  static Map<String, double> _decodeBreakdown(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final entry in decoded.entries)
          entry.key.toString(): TypeConverter.toDouble(entry.value),
      };
    } catch (_) {
      return const {};
    }
  }

  static Map<String, Map<String, int>> _decodeItemsByPayment(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final result = <String, Map<String, int>>{};
      for (final entry in decoded.entries) {
        final items = entry.value;
        if (items is! Map) continue;
        final parsed = <String, int>{};
        for (final item in items.entries) {
          final qty = TypeConverter.toInt(item.value);
          if (qty != 0) parsed[item.key.toString()] = qty;
        }
        if (parsed.isNotEmpty) result[entry.key.toString()] = parsed;
      }
      return result;
    } catch (_) {
      return const {};
    }
  }
}
