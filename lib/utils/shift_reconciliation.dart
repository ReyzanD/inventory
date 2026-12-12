import '../models/pos_transaction.dart';

/// Selisih satu metode pembayaran antara laporan shift kasir dan transaksi
/// yang benar-benar masuk ke database pemilik.
class PaymentMethodReconciliation {
  final PaymentMethod method;

  /// Total menurut file shift yang dikirim kasir.
  final double reported;

  /// Total transaksi yang cocok (baru diimpor atau sudah ada sebelumnya).
  final double imported;

  /// Jumlah transaksi yang cocok untuk metode ini.
  final int importedCount;

  const PaymentMethodReconciliation({
    required this.method,
    required this.reported,
    required this.imported,
    required this.importedCount,
  });

  double get variance => imported - reported;

  bool get isMatched => variance.abs() < 0.5;

  bool get hasReport => reported.abs() >= 0.5;

  bool get hasImport => imported.abs() >= 0.5;

  /// Metode ini muncul di laporan atau di transaksi yang masuk.
  bool get isVisible => hasReport || hasImport;
}

/// Hasil rekonsiliasi satu file shift terhadap transaksi yang tersimpan.
///
/// Dipakai untuk memastikan angka laporan kasir sama dengan yang masuk ke
/// laporan pemilik, bukan hanya jumlah transaksi yang berhasil disimpan.
class ShiftReconciliation {
  final double reportedTotal;
  final double importedTotal;
  final List<PaymentMethodReconciliation> paymentMethods;

  /// ID transaksi yang ada di file shift tetapi tidak masuk (gagal stok).
  final Set<String> missingTransactionIds;

  const ShiftReconciliation({
    required this.reportedTotal,
    required this.importedTotal,
    required this.paymentMethods,
    required this.missingTransactionIds,
  });

  double get totalVariance => importedTotal - reportedTotal;

  bool get totalMatched => totalVariance.abs() < 0.5;

  bool get hasMismatch =>
      !totalMatched ||
      missingTransactionIds.isNotEmpty ||
      paymentMethods.any((method) => !method.isMatched);

  /// [imported] harus berisi transaksi yang dianggap cocok — baik yang baru
  /// disimpan maupun yang sudah ada sebelumnya — supaya transaksi duplikat
  /// tidak dilaporkan sebagai selisih.
  factory ShiftReconciliation.build({
    required List<PosTransaction> reported,
    required List<PosTransaction> imported,
  }) {
    final reportedByMethod = <PaymentMethod, double>{};
    final importedByMethod = <PaymentMethod, double>{};
    final importedCountByMethod = <PaymentMethod, int>{};

    var reportedTotal = 0.0;
    var importedTotal = 0.0;

    for (final transaction in reported) {
      reportedByMethod.update(
        transaction.paymentMethod,
        (value) => value + transaction.total,
        ifAbsent: () => transaction.total,
      );
      reportedTotal += transaction.total;
    }

    for (final transaction in imported) {
      importedByMethod.update(
        transaction.paymentMethod,
        (value) => value + transaction.total,
        ifAbsent: () => transaction.total,
      );
      importedCountByMethod.update(
        transaction.paymentMethod,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      importedTotal += transaction.total;
    }

    final methods = <PaymentMethod>{
      ...reportedByMethod.keys,
      ...importedByMethod.keys,
    }.toList()..sort((a, b) => a.index.compareTo(b.index));

    final importedIds = imported.map((transaction) => transaction.id).toSet();
    final missing = {
      for (final transaction in reported)
        if (!importedIds.contains(transaction.id)) transaction.id,
    };

    return ShiftReconciliation(
      reportedTotal: reportedTotal,
      importedTotal: importedTotal,
      paymentMethods: [
        for (final method in methods)
          PaymentMethodReconciliation(
            method: method,
            reported: reportedByMethod[method] ?? 0,
            imported: importedByMethod[method] ?? 0,
            importedCount: importedCountByMethod[method] ?? 0,
          ),
      ],
      missingTransactionIds: missing,
    );
  }
}
