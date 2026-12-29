import 'dart:convert';

import '../models/pos_transaction.dart';
import 'local_database_service.dart';
import 'pos_transaction_database_service.dart';

class ProductSalesStat {
  final String productName;
  final int quantity;
  final double revenue;
  final double margin;

  const ProductSalesStat({
    required this.productName,
    required this.quantity,
    required this.revenue,
    required this.margin,
  });
}

class SalesAnalytics {
  final List<ProductSalesStat> bestSellers;
  final List<ProductSalesStat> worstSellers;
  final List<ProductSalesStat> lowestMargin;

  /// Jam 0-23 ke total penjualan.
  final Map<int, double> salesByHour;

  /// Hari 1 (Senin) - 7 (Minggu) ke total penjualan.
  final Map<int, double> salesByWeekday;
  final double totalRevenue;
  final int transactionCount;

  const SalesAnalytics({
    required this.bestSellers,
    required this.worstSellers,
    required this.lowestMargin,
    required this.salesByHour,
    required this.salesByWeekday,
    required this.totalRevenue,
    required this.transactionCount,
  });
}

/// Analisis penjualan untuk pemilik.
///
/// Agregasi dilakukan di SQLite (bukan dengan memuat semua baris), lalu hanya
/// transaksi yang punya refund dibaca ulang untuk mengoreksi angkanya. Void
/// tidak dihitung sama sekali.
class SalesAnalyticsService {
  final LocalDatabaseService _database;

  // Parameter layanan POS dipertahankan agar pemanggil lama tidak berubah;
  // agregasi sekarang dilakukan langsung lewat SQL.
  SalesAnalyticsService(PosTransactionDatabaseService _, {
    LocalDatabaseService? database,
  }) : _database = database ?? LocalDatabaseService.shared;

  Future<SalesAnalytics> load({
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await _database.database;
    final startMs = start.millisecondsSinceEpoch;
    final endMs = end.millisecondsSinceEpoch;

    final rows = await db.rawQuery(
      '''
      SELECT transactionDate, total
      FROM ${LocalDatabaseService.tablePosTransactions}
      WHERE transactionDate >= ? AND transactionDate <= ? AND status != ?
      ''',
      [startMs, endMs, TransactionStatus.voided.name],
    );

    final byHour = <int, double>{for (var hour = 0; hour < 24; hour++) hour: 0};
    final byWeekday = <int, double>{for (var day = 1; day <= 7; day++) day: 0};
    var revenue = 0.0;
    for (final row in rows) {
      final date = DateTime.fromMillisecondsSinceEpoch(
        row['transactionDate'] as int,
      );
      final total = (row['total'] as num).toDouble();
      revenue += total;
      byHour.update(
        date.hour,
        (value) => value + total,
        ifAbsent: () => total,
      );
      byWeekday.update(
        date.weekday,
        (value) => value + total,
        ifAbsent: () => total,
      );
    }

    final productRows = await db.rawQuery(
      '''
      SELECT i.productName AS name,
             SUM(i.quantity) AS quantity,
             SUM(i.totalItemPrice) AS revenue,
             SUM(COALESCE(i.unitCogs, 0) * i.quantity) AS cogs
      FROM ${LocalDatabaseService.tablePosTransactionItems} i
      INNER JOIN ${LocalDatabaseService.tablePosTransactions} t
        ON t.id = i.transactionId
      WHERE t.transactionDate >= ? AND t.transactionDate <= ?
        AND t.status != ?
      GROUP BY i.productName
      ''',
      [startMs, endMs, TransactionStatus.voided.name],
    );

    final stats = <String, ProductSalesStat>{};
    for (final row in productRows) {
      final name = row['name'] as String? ?? '';
      if (name.isEmpty) continue;
      stats[name] = ProductSalesStat(
        productName: name,
        quantity: (row['quantity'] as num?)?.toInt() ?? 0,
        revenue: (row['revenue'] as num?)?.toDouble() ?? 0,
        margin:
            ((row['revenue'] as num?)?.toDouble() ?? 0) -
            ((row['cogs'] as num?)?.toDouble() ?? 0),
      );
    }

    // Koreksi refund sebagian: barang yang dikembalikan tidak terjual.
    final refundRows = await db.query(
      LocalDatabaseService.tablePosTransactions,
      columns: ['id', 'refundLines', 'refundAmount'],
      where:
          'transactionDate >= ? AND transactionDate <= ? AND status = ? '
          'AND refundLines IS NOT NULL',
      whereArgs: [startMs, endMs, TransactionStatus.refunded.name],
    );
    if (refundRows.isNotEmpty) {
      final ids = refundRows.map((row) => row['id'] as String).toList();
      final placeholders = List.filled(ids.length, '?').join(',');
      final itemRows = await db.query(
        LocalDatabaseService.tablePosTransactionItems,
        where: 'transactionId IN ($placeholders)',
        whereArgs: ids,
      );
      final cogsByProduct = <String, double>{};
      for (final row in itemRows) {
        final name = row['productName'] as String? ?? '';
        cogsByProduct[name] =
            (row['unitCogs'] as num?)?.toDouble() ?? cogsByProduct[name] ?? 0;
      }

      for (final row in refundRows) {
        final raw = row['refundLines'] as String?;
        if (raw == null || raw.isEmpty) continue;
        try {
          final decoded = jsonDecode(raw);
          if (decoded is! List) continue;
          for (final entry in decoded.whereType<Map>()) {
            final line = RefundLine.fromMap(Map<String, dynamic>.from(entry));
            final stat = stats[line.productName];
            if (stat == null) continue;
            final refundedCogs =
                (cogsByProduct[line.productName] ?? 0) * line.quantity;
            stats[line.productName] = ProductSalesStat(
              productName: stat.productName,
              quantity: (stat.quantity - line.quantity).clamp(0, 1 << 30),
              revenue: stat.revenue - line.amount,
              margin: stat.margin - line.amount + refundedCogs,
            );
            revenue -= line.amount;
          }
        } catch (_) {
          continue;
        }
      }
    }

    final byQuantity = stats.values.toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
    final byMargin = stats.values.toList()
      ..sort((a, b) => a.margin.compareTo(b.margin));

    return SalesAnalytics(
      bestSellers: byQuantity.take(5).toList(),
      worstSellers: byQuantity.reversed.take(5).toList(),
      lowestMargin: byMargin.take(5).toList(),
      salesByHour: byHour,
      salesByWeekday: byWeekday,
      totalRevenue: revenue,
      transactionCount: rows.length,
    );
  }
}
