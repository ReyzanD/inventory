import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';

import '../models/inventory_item.dart';
import 'local_database_service.dart';
import 'waste_service.dart';

/// Ekspor satu bulan untuk akuntan: satu zip berisi beberapa CSV dengan nama
/// kolom yang tetap dan header Bahasa Indonesia.
class AccountantExportService {
  final LocalDatabaseService _database;

  AccountantExportService({LocalDatabaseService? database})
    : _database = database ?? LocalDatabaseService.shared;

  static const List<String> paymentMethods = [
    'cash',
    'card',
    'transfer',
    'eWallet',
    'other',
  ];

  Future<File> exportMonth(DateTime month, {Directory? outputDirectory}) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0, 23, 59, 59, 999);

    final posService = await _database.posTransactionService;
    final transactions = await posService.getPosTransactionsByDateRange(
      start,
      end,
    );
    final expenses = await (await _database.expenseService)
        .getExpensesByDateRange(start, end);
    final movements = await (await _database.transactionService)
        .getTransactionsByDateRange(start, end);
    final waste = await WasteService().getByDateRange(start, end);
    final items = await _database.getAllInventoryItems();

    final files = <String, String>{
      'penjualan.csv': _csv(
        ['ID', 'Tanggal', 'Status', 'Subtotal', 'Diskon', 'Pajak', 'Total',
          'Metode Bayar', 'Referensi', 'Alasan Void', 'Alasan Refund'],
        transactions.map(
          (t) => [
            t.id,
            _date(t.transactionDate),
            t.status.name,
            t.subtotal,
            t.discount,
            t.tax,
            t.netTotal,
            t.paymentMethod.name,
            t.paymentReference ?? '',
            t.voidReason ?? '',
            t.refundReason ?? '',
          ],
        ),
      ),
      'item_penjualan.csv': _csv(
        ['ID Transaksi', 'Tanggal', 'Produk', 'Varian', 'Jumlah', 'Harga Satuan',
          'Total', 'HPP Satuan', 'HPP Total'],
        [
          for (final t in transactions)
            for (final item in t.effectiveItems)
              [
                t.id,
                _date(t.transactionDate),
                item.productName,
                item.variantName ?? '',
                item.quantity,
                item.unitPrice,
                item.totalItemPrice,
                item.unitCogs ?? 0,
                (item.unitCogs ?? 0) * item.quantity,
              ],
        ],
      ),
      'pengeluaran.csv': _csv(
        ['ID', 'Tanggal', 'Keterangan', 'Kategori', 'Jumlah', 'Catatan',
          'Dari Kasir', 'ID Bahan', 'ID Supplier'],
        expenses.map(
          (e) => [
            e.id,
            _date(e.expenseDate),
            e.description,
            e.category.name,
            e.amount,
            e.notes ?? '',
            e.paidFromDrawer ? 'Ya' : 'Tidak',
            e.inventoryItemId ?? '',
            e.supplierId ?? '',
          ],
        ),
      ),
      'limbah.csv': _csv(
        ['ID', 'Tanggal', 'Bahan', 'Jumlah', 'Satuan', 'Alasan', 'HPP Satuan',
          'Total HPP', 'Catatan', 'Dicatat Oleh'],
        waste.map(
          (w) => [
            w.id,
            _date(w.createdAt),
            w.itemName,
            w.quantity,
            w.unit,
            w.reason.name,
            w.unitCost,
            w.totalCost,
            w.note ?? '',
            w.recordedBy,
          ],
        ),
      ),
      'pergerakan_stok.csv': _csv(
        ['ID', 'Tanggal', 'Bahan', 'Tipe', 'Jumlah', 'Satuan', 'Alasan'],
        movements.map(
          (m) => [
            m.id,
            _date(m.timestamp),
            m.itemName,
            m.type.name,
            m.quantity,
            m.unit,
            m.reason,
          ],
        ),
      ),
      'total_pembayaran.csv': _csv(
        ['Metode', 'Total', 'Jumlah Transaksi'],
        paymentMethods.map((method) {
          final matching = transactions.where(
            (t) => t.paymentMethod.name == method,
          );
          return [
            method,
            matching.fold<double>(0, (sum, t) => sum + t.netTotal),
            matching.where((t) => !t.isVoided).length,
          ];
        }),
      ),
      'nilai_stok.csv': _csv(
        ['ID', 'Bahan', 'Jumlah', 'Satuan', 'HPP Satuan', 'Nilai'],
        items.map(
          (InventoryItem item) => [
            item.id,
            item.name,
            item.quantity,
            item.unit,
            item.costPerUnit,
            item.quantity * item.costPerUnit,
          ],
        ),
      ),
    };
    final archive = Archive();
    for (final entry in files.entries) {
      final bytes = utf8.encode(entry.value);
      archive.addFile(ArchiveFile(entry.key, bytes.length, bytes));
    }
    final zipped = ZipEncoder().encode(archive);

    final directory =
        outputDirectory ?? await getApplicationDocumentsDirectory();
    String two(int value) => value.toString().padLeft(2, '0');
    final file = File(
      '${directory.path}/boninv_${month.year}${two(month.month)}.zip',
    );
    await file.writeAsBytes(zipped, flush: true);
    return file;
  }

  String _csv(List<String> header, Iterable<List<Object?>> rows) {
    return const ListToCsvConverter().convert([
      header,
      ...rows,
    ]);
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
