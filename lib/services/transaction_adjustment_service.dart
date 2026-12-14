import '../models/pos_transaction.dart';
import 'pos_transaction_database_service.dart';

/// Hasil satu aksi void atau refund.
class TransactionAdjustmentResult {
  final PosTransaction transaction;
  final int restoredLines;

  const TransactionAdjustmentResult({
    required this.transaction,
    required this.restoredLines,
  });
}

/// Membatalkan (void) penjualan atau mengembalikan sebagian barang (refund).
///
/// Transaksi asli tidak dihapus. Status, alasan, waktu, dan pelakunya disimpan.
/// Stok dikembalikan lewat callback [restoreStock] supaya layanan ini tidak
/// bergantung pada UI, dan bisa diuji dengan callback palsu.
class TransactionAdjustmentService {
  final PosTransactionDatabaseService _posService;
  final Future<void> Function(PosTransactionItem item, int quantity)
  restoreStock;

  TransactionAdjustmentService({
    required PosTransactionDatabaseService posService,
    required this.restoreStock,
  }) : _posService = posService;

  /// Void seluruh penjualan.
  Future<TransactionAdjustmentResult> voidSale(
    PosTransaction transaction, {
    required String reason,
    required String performedBy,
    DateTime? now,
  }) async {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Alasan void wajib diisi');
    }
    if (transaction.isVoided) {
      throw StateError('Transaksi ini sudah di-void');
    }

    final at = now ?? DateTime.now();
    var restored = 0;
    for (final item in transaction.effectiveItems) {
      await restoreStock(item, item.quantity);
      restored++;
    }

    final updated = transaction.copyWith(
      status: TransactionStatus.voided,
      voidReason: trimmed,
      voidAt: at,
      voidBy: performedBy,
    );
    await _posService.updateTransactionStatus(updated);
    return TransactionAdjustmentResult(
      transaction: updated,
      restoredLines: restored,
    );
  }

  /// Refund sebagian barang. Hanya sisa yang belum direfund yang boleh
  /// dikembalikan, sehingga refund ganda tidak mungkin.
  Future<TransactionAdjustmentResult> refundItems(
    PosTransaction transaction,
    List<RefundLine> lines, {
    required String reason,
    required String performedBy,
    DateTime? now,
  }) async {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Alasan refund wajib diisi');
    }
    if (transaction.isVoided) {
      throw StateError('Transaksi yang sudah di-void tidak bisa direfund');
    }
    if (lines.isEmpty) {
      throw ArgumentError('Pilih minimal satu barang untuk refund');
    }

    final remaining = remainingQuantities(transaction);
    final normalized = <RefundLine>[];
    for (final line in lines) {
      if (line.quantity <= 0) continue;
      final key = '${line.productId}|${line.variantId ?? ''}';
      final available = remaining[key] ?? 0;
      if (line.quantity > available) {
        throw ArgumentError(
          'Jumlah refund melebihi sisa barang untuk ${line.productName}',
        );
      }
      remaining[key] = available - line.quantity;
      normalized.add(
        RefundLine(
          productId: line.productId,
          productName: line.productName,
          quantity: line.quantity,
          amount: line.amount,
          variantId: line.variantId,
          variantName: line.variantName,
        ),
      );
    }
    if (normalized.isEmpty) {
      throw ArgumentError('Pilih minimal satu barang untuk refund');
    }

    final at = now ?? DateTime.now();
    var restored = 0;
    for (final line in normalized) {
      await _restoreRefundLine(transaction, line);
      restored++;
    }

    final merged = _mergeLines([...transaction.refundLines, ...normalized]);
    final totalRemaining = remaining.values.fold<int>(
      0,
      (sum, quantity) => sum + quantity,
    );
    final refundedAll = totalRemaining <= 0;

    final updated = transaction.copyWith(
      status: refundedAll
          ? TransactionStatus.voided
          : TransactionStatus.refunded,
      refundLines: merged,
      refundReason: trimmed,
      refundAt: at,
      refundBy: performedBy,
      // Refund penuh mengakhiri transaksi, jadi catat sebagai void.
      voidReason: refundedAll ? trimmed : transaction.voidReason,
      voidAt: refundedAll ? at : transaction.voidAt,
      voidBy: refundedAll ? performedBy : transaction.voidBy,
    );
    await _posService.updateTransactionStatus(updated);
    return TransactionAdjustmentResult(
      transaction: updated,
      restoredLines: restored,
    );
  }

  Future<void> _restoreRefundLine(
    PosTransaction transaction,
    RefundLine line,
  ) async {
    var left = line.quantity;
    for (final item in transaction.effectiveItems) {
      if (left <= 0) break;
      if (item.productId != line.productId) continue;
      if ((item.variantId ?? '') != (line.variantId ?? '')) continue;
      final take = item.quantity < left ? item.quantity : left;
      await restoreStock(item, take);
      left -= take;
    }
  }

  static List<RefundLine> _mergeLines(List<RefundLine> lines) {
    final merged = <String, RefundLine>{};
    for (final line in lines) {
      final key = '${line.productId}|${line.variantId ?? ''}';
      final existing = merged[key];
      if (existing == null) {
        merged[key] = line;
      } else {
        merged[key] = RefundLine(
          productId: existing.productId,
          productName: existing.productName,
          quantity: existing.quantity + line.quantity,
          amount: existing.amount + line.amount,
          variantId: existing.variantId,
          variantName: existing.variantName,
        );
      }
    }
    return merged.values.toList();
  }

  /// Sisa jumlah per baris yang masih bisa direfund.
  ///
  /// Kunci memakai productId + variantId. Baris yang seluruhnya sudah direfund
  /// tidak muncul lagi.
  static Map<String, int> remainingQuantities(PosTransaction transaction) {
    if (transaction.isVoided) return const {};
    final result = <String, int>{};
    for (final item in transaction.effectiveItems) {
      final key = '${item.productId}|${item.variantId ?? ''}';
      result.update(
        key,
        (value) => value + item.quantity,
        ifAbsent: () => item.quantity,
      );
    }
    return result;
  }
}
