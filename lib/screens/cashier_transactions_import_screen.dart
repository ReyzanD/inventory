import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pos_transaction.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import '../services/pos_import_service.dart';
import '../services/store_handoff_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import 'pos_transaction_import_preview_screen.dart';
import '../widgets/shell/shell_models.dart';

/// Pemilik: impor file shift yang dikirim kasir saat tutup toko.
class CashierTransactionsImportScreen extends StatefulWidget {
  const CashierTransactionsImportScreen({super.key});

  @override
  State<CashierTransactionsImportScreen> createState() =>
      _CashierTransactionsImportScreenState();
}

class _CashierTransactionsImportScreenState
    extends State<CashierTransactionsImportScreen> {
  final StoreHandoffService _handoff = StoreHandoffService();
  final PosImportService _importService = PosImportService();

  bool _isBusy = false;
  String? _lastResult;
  ShiftPayload? _lastShift;

  Future<void> _pickAndImport() async {
    setState(() => _isBusy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
        dialogTitle: 'Pilih file laporan shift dari kasir',
      );
      if (picked.isEmpty || picked.single.path == null) {
        return;
      }

      final file = File(picked.single.path!);
      final content = await file.readAsString();
      final name = picked.single.name.toLowerCase();

      ShiftPayload? shift;
      List<PosTransaction> transactions;

      if (name.endsWith('.json')) {
        shift = _handoff.tryParseShift(content);
      }

      if (shift != null) {
        transactions = shift.transactions;
      } else if (name.endsWith('.json')) {
        // File transaksi lama (tanpa data shift) tetap bisa diimpor.
        if (!_importService.validateJson(content)) {
          throw const FormatException(
            'File bukan laporan shift kasir yang valid.',
          );
        }
        transactions = _importService.importTransactionsFromJson(content);
      } else if (name.endsWith('.csv')) {
        if (!_importService.validateCsv(content)) {
          throw const FormatException('Format CSV tidak valid.');
        }
        transactions = _importService.importTransactionsFromCsv(content);
      } else {
        throw const FormatException('Gunakan file JSON atau CSV.');
      }

      if (transactions.isEmpty) {
        throw const FormatException('Tidak ada transaksi di dalam file.');
      }

      if (!mounted) return;
      final edited = await Navigator.push<List<PosTransaction>>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PosTransactionImportPreviewScreen(transactions: transactions),
        ),
      );

      if (edited == null || edited.isEmpty || !mounted) return;

      final total = edited.fold(0.0, (sum, t) => sum + t.total);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Konfirmasi Impor'),
          content: Text(
            '${shift != null ? 'Shift dari ${shift.cashierName.isEmpty ? 'kasir' : shift.cashierName}.\n\n' : ''}'
            '${edited.length} transaksi • ${CurrencyUtils.formatRupiah(total)}\n\n'
            'Transaksi disimpan dan stok bahan dikurangi sesuai penjualan. '
            'Transaksi yang sudah pernah diimpor akan dilewati.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Impor'),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;

      final posService = await LocalDatabaseService().posTransactionService;
      if (!mounted) return;
      final provider = context.read<InventoryProvider>();

      var saved = 0;
      var skipped = 0;
      var failed = 0;
      for (final transaction in edited) {
        final exists = await posService.transactionExists(transaction.id);
        if (exists) {
          skipped++;
          continue;
        }

        // Potong stok lebih dulu; transaksi yang stoknya gagal diproses tidak
        // disimpan supaya rekap kas dan stok tetap konsisten.
        final deductedItems = <PosTransactionItem>[];
        try {
          for (final item in transaction.items) {
            await provider.reduceInventoryForSale(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
            deductedItems.add(item);
          }

          await posService.insertPosTransaction(transaction);
          saved++;
        } catch (e) {
          for (final item in deductedItems) {
            try {
              await provider.restoreInventoryForCancelledTransaction(
                item.productId,
                item.quantity,
                variantId: item.variantId,
                addOnIds: item.addOnIds,
              );
            } catch (_) {
              // Stok yang tidak bisa dipulihkan tetap tercatat di log di bawah.
            }
          }
          failed++;
          LoggingService.warning(
            'Impor transaksi ${transaction.id} dilewati: $e',
          );
        }
      }

      await provider.loadInventoryItems(forceRefresh: true);

      if (!mounted) return;
      setState(() {
        _lastShift = shift;
        _lastResult =
            '$saved transaksi diimpor'
            '${skipped > 0 ? ', $skipped dilewati (sudah ada)' : ''}'
            '${failed > 0 ? ', $failed gagal (stok tidak lengkap)' : ''}.';
      });
      final summary =
          '$saved transaksi diimpor'
          '${skipped > 0 ? ', $skipped sudah ada' : ''}'
          '${failed > 0 ? ', $failed gagal karena stok' : ''}.';
      if (failed > 0) {
        ErrorHandler.showWarningToast(context, summary);
      } else {
        ErrorHandler.showSuccessSnackBar(context, summary);
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal mengimpor transaksi kasir',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageHeader(
        title: 'Impor Transaksi Kasir',
        subtitle:
            'Terima file shift dari kasir agar penjualan masuk ke laporan.',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.file_download_outlined,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Laporan dari kasir',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saat tutup toko, kasir membagikan file laporan shift. Buka '
                    'file itu di sini; transaksi masuk ke riwayat POS dan stok '
                    'bahan berkurang otomatis.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isBusy ? null : _pickAndImport,
                      icon: _isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.folder_open_outlined),
                      label: const Text('Pilih File Laporan Shift'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_lastResult != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.green.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Impor terakhir',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(_lastResult!),
                    if (_lastShift != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Kasir: ${_lastShift!.cashierName.isEmpty ? '-' : _lastShift!.cashierName}\n'
                        'Toko: ${_lastShift!.storeName.isEmpty ? '-' : _lastShift!.storeName}\n'
                        'Total laporan: ${CurrencyUtils.formatRupiah(_lastShift!.total)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
