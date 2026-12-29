import 'dart:typed_data';

import 'pos_transaction.dart';

/// Jenis salinan struk: struk lengkap untuk pelanggan, atau tiket produksi
/// untuk pekerja (mis. barista) yang tidak memuat harga dan pembayaran.
enum ReceiptCopy { customer, barista }

/// Satu baris barang pada struk.
class ReceiptLine {
  final String name;
  final int quantity;
  final double unitPrice;
  final double total;

  /// Add-on yang dipilih, ditampilkan di bawah nama barang.
  final List<String> addOnNames;

  const ReceiptLine({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.addOnNames = const [],
  });
}

/// Data struk yang siap dicetak atau dibagikan.
///
/// Model ini tidak bergantung pada paket cetak, jadi bisa diuji tanpa printer.
class Receipt {
  final String storeName;
  final String header;
  final String footer;

  /// Gambar logo di bagian atas struk, bila ada.
  final Uint8List? logoBytes;

  /// Gambar QRIS di bagian bawah struk, bila ada.
  final Uint8List? qrisBytes;

  /// Pelanggan (lengkap) atau barista (tiket produksi tanpa harga).
  final ReceiptCopy copy;

  final String number;
  final DateTime date;
  final String cashierName;
  final List<ReceiptLine> lines;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String paymentMethod;
  final String? paymentReference;
  final double paid;
  final double change;

  /// 'VOID' atau 'REFUND' bila transaksi dibatalkan; null untuk penjualan biasa.
  final String? statusLabel;
  final String? statusReason;

  const Receipt({
    required this.storeName,
    this.header = '',
    this.footer = '',
    this.logoBytes,
    this.qrisBytes,
    required this.number,
    required this.date,
    this.cashierName = '',
    required this.lines,
    required this.subtotal,
    this.copy = ReceiptCopy.customer,
    this.discount = 0,
    this.tax = 0,
    required this.total,
    required this.paymentMethod,
    this.paymentReference,
    this.paid = 0,
    this.change = 0,
    this.statusLabel,
    this.statusReason,
  });

  /// Membuat struk dari transaksi tersimpan.
  factory Receipt.fromTransaction(
    PosTransaction transaction, {
    required String storeName,
    String header = '',
    String footer = '',
    Uint8List? logoBytes,
    Uint8List? qrisBytes,
    String cashierName = '',
    double paid = 0,
    ReceiptCopy copy = ReceiptCopy.customer,
  }) {
    final lines = transaction.effectiveItems
        .map(
          (item) => ReceiptLine(
            name:
                '${item.productName}'
                '${item.variantName == null ? '' : ' (${item.variantName})'}',
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            total: item.totalItemPrice,
            addOnNames: item.addOnNames,
          ),
        )
        .toList();

    String? statusLabel;
    if (transaction.isVoided) {
      statusLabel = 'VOID';
    } else if (transaction.isRefunded) {
      statusLabel = 'REFUND';
    }

    return Receipt(
      storeName: storeName,
      header: header,
      footer: footer,
      logoBytes: logoBytes,
      qrisBytes: qrisBytes,
      number: transaction.receiptNumber,
      copy: copy,
      date: transaction.transactionDate,
      cashierName: cashierName,
      lines: lines,
      subtotal: transaction.subtotal,
      discount: transaction.discount,
      tax: transaction.tax,
      total: transaction.netTotal,
      paymentMethod: transaction.paymentMethodName,
      paymentReference: transaction.paymentReference,
      paid: paid,
      change: paid > 0 ? paid - transaction.netTotal : 0,
      statusLabel: statusLabel,
      statusReason: transaction.isVoided
          ? transaction.voidReason
          : transaction.refundReason,
    );
  }
}
