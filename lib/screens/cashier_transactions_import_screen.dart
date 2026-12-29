import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import '../services/pos_import_service.dart';
import '../services/store_handoff_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../utils/shift_reconciliation.dart';
import '../widgets/financial/revenue_payment_chart.dart';
import 'pos_transaction_import_preview_screen.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];
const String _lastImportMillisKey = 'lastCashierImportMillis';
const String _lastImportSummaryKey = 'lastCashierImportSummary';

class _PendingImport {
  final String fileName;
  final String format;
  final List<PosTransaction> transactions;
  final ShiftPayload? shift;

  const _PendingImport({
    required this.fileName,
    required this.format,
    required this.transactions,
    this.shift,
  });

  double get total => transactions.fold(0.0, (sum, t) => sum + t.total);
}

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
  String? _persistedLastResult;
  DateTime? _lastImportAt;
  _PendingImport? _pending;
  ShiftPayload? _lastShift;
  int _lastSaved = 0;
  int _lastSkipped = 0;
  int _lastFailed = 0;
  double _lastImportedTotal = 0;
  double _lastDuplicateTotal = 0;
  ShiftReconciliation? _lastReconciliation;

  @override
  void initState() {
    super.initState();
    _loadLastImport();
  }

  Future<void> _loadLastImport() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final millis = prefs.getInt(_lastImportMillisKey);
      final summary = prefs.getString(_lastImportSummaryKey);
      if (!mounted) return;
      setState(() {
        if (millis != null) {
          _lastImportAt = DateTime.fromMillisecondsSinceEpoch(millis);
        }
        _persistedLastResult = summary;
      });
    } catch (_) {
      // Status terakhir hanya pelengkap.
    }
  }

  Future<void> _persistLastImport(String summary) async {
    final now = DateTime.now();
    if (mounted) {
      setState(() {
        _lastImportAt = now;
        _persistedLastResult = summary;
      });
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastImportMillisKey, now.millisecondsSinceEpoch);
      await prefs.setString(_lastImportSummaryKey, summary);
    } catch (_) {
      // Waktu tetap tampil di layar walau gagal disimpan.
    }
  }

  Future<void> _pickAndImport() async {
    final pending = _pending;
    if (pending != null) {
      await _runPendingImport(pending);
      return;
    }
    await _pickAndValidate();
  }

  /// Memilih file lalu memvalidasinya. Ringkasan validasi ditampilkan sebagai
  /// kartu sebelum pengguna melanjutkan ke pratinjau dan impor.
  Future<void> _pickAndValidate() async {
    setState(() => _isBusy = true);
    try {
      final l10n = AppLocalizations.of(context);
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv'],
        dialogTitle:
            l10n?.pickShiftFile ?? 'Pilih file laporan shift dari kasir',
      );
      if (picked.isEmpty || picked.single.path == null) {
        return;
      }

      final file = File(picked.single.path!);
      final content = await file.readAsString();
      final name = picked.single.name.toLowerCase();

      ShiftPayload? shift;
      List<PosTransaction> transactions;
      String format;

      if (name.endsWith('.json')) {
        shift = _handoff.tryParseShift(content);
      }

      if (shift != null) {
        transactions = shift.transactions;
        format = l10n?.formatShiftJson ?? 'JSON laporan shift';
      } else if (name.endsWith('.json')) {
        // File transaksi lama (tanpa data shift) tetap bisa diimpor.
        if (!_importService.validateJson(content)) {
          throw FormatException(
            l10n?.invalidShiftFile ??
                'File bukan laporan shift kasir yang valid.',
          );
        }
        transactions = _importService.importTransactionsFromJson(content);
        format = l10n?.formatTransactionJson ?? 'JSON transaksi';
      } else if (name.endsWith('.csv')) {
        if (!_importService.validateCsv(content)) {
          throw FormatException(
            l10n?.invalidCsvFormat ?? 'Format CSV tidak valid.',
          );
        }
        transactions = _importService.importTransactionsFromCsv(content);
        format = l10n?.formatTransactionCsv ?? 'CSV transaksi';
      } else {
        throw FormatException(
          l10n?.useJsonOrCsv ?? 'Gunakan file JSON atau CSV.',
        );
      }

      if (transactions.isEmpty) {
        throw FormatException(
          l10n?.noTransactionsInFile ?? 'Tidak ada transaksi di dalam file.',
        );
      }

      if (!mounted) return;
      setState(() {
        _pending = _PendingImport(
          fileName: picked.single.name,
          format: format,
          transactions: transactions,
          shift: shift,
        );
      });
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.shiftImportFailed ??
            'Gagal mengimpor transaksi kasir',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _runPendingImport(_PendingImport pending) async {
    final l10n = AppLocalizations.of(context);
    final shift = pending.shift;
    final transactions = pending.transactions;
    setState(() => _isBusy = true);
    try {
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
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n?.confirmImport ?? 'Konfirmasi Impor'),
          content: Text(
            '${shift != null ? '${l10n?.shiftFromCashier(shift.cashierName.isEmpty ? (l10n.cashierFallback) : shift.cashierName) ?? 'Shift dari ${shift.cashierName.isEmpty ? 'kasir' : shift.cashierName}.'}\n\n' : ''}'
            '${edited.length} ${l10n?.transactions ?? 'transaksi'} • ${CurrencyUtils.formatRupiah(total)}\n\n'
            '${l10n?.duplicateNote ?? 'Transaksi yang sudah pernah diimpor akan dilewati.'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n?.cancel ?? 'Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n?.importAction ?? 'Impor'),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;

      final posService = await LocalDatabaseService.shared.posTransactionService;
      if (!mounted) return;
      final provider = context.read<InventoryProvider>();

      var saved = 0;
      var skipped = 0;
      var failed = 0;
      var importedTotal = 0.0;
      var duplicateTotal = 0.0;
      final matchedTransactions = <PosTransaction>[];
      for (final transaction in edited) {
        final existing = await posService.getPosTransactionById(transaction.id);
        if (existing != null) {
          // Transaksi yang sudah ada bisa berubah status (void/refund) di
          // perangkat kasir. Terapkan perubahan sekali; impor berikutnya
          // tidak mengubah apa pun.
          if (existing.status != transaction.status ||
              existing.refundAmount != transaction.refundAmount) {
            try {
              if (transaction.isVoided && !existing.isVoided) {
                for (final item in existing.effectiveItems) {
                  await provider.restoreInventoryForCancelledTransaction(
                    item.productId,
                    item.quantity,
                    variantId: item.variantId,
                    addOnIds: item.addOnIds,
                  );
                }
              } else if (transaction.refundAmount > existing.refundAmount) {
                final before = existing.effectiveItems;
                final after = transaction.effectiveItems;
                for (final item in before) {
                  var remaining = item.quantity;
                  for (final kept in after) {
                    if (kept.lineKey == item.lineKey) {
                      remaining -= kept.quantity;
                    }
                  }
                  if (remaining > 0) {
                    await provider.restoreInventoryForCancelledTransaction(
                      item.productId,
                      remaining,
                      variantId: item.variantId,
                      addOnIds: item.addOnIds,
                    );
                  }
                }
              }
              await posService.updateTransactionStatus(transaction);
              skipped++;
              duplicateTotal += transaction.netTotal;
              matchedTransactions.add(transaction);
            } catch (e) {
              failed++;
              LoggingService.warning(
                'Perubahan status ${transaction.id} gagal: $e',
              );
            }
            continue;
          }
          skipped++;
          duplicateTotal += transaction.netTotal;
          matchedTransactions.add(transaction);
          continue;
        }

        // Potong stok lebih dulu; transaksi yang stoknya gagal diproses tidak
        // disimpan supaya rekap kas dan stok tetap konsisten.
        final deductedItems = <PosTransactionItem>[];
        try {
          for (final item in transaction.effectiveItems) {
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
          importedTotal += transaction.netTotal;
          matchedTransactions.add(transaction);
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

      // Limbah dari kasir diterapkan satu kali per ID.
      if (shift != null && shift.wasteEvents.isNotEmpty) {
        try {
          await provider.applyWasteEventsFromHandoff(shift.wasteEvents);
        } catch (e) {
          LoggingService.warning('Gagal menerapkan limbah shift: $e');
        }
      }

      await provider.loadInventoryItems(forceRefresh: true);

      if (!mounted) return;
      final reconciliation = shift == null
          ? null
          : ShiftReconciliation.build(
              reported: shift.transactions,
              imported: matchedTransactions,
            );
      final resultText =
          '$saved transaksi diimpor'
          '${skipped > 0 ? ', $skipped dilewati (sudah ada)' : ''}'
          '${failed > 0 ? ', $failed gagal (stok tidak lengkap)' : ''}.';
      setState(() {
        _lastShift = shift;
        _lastSaved = saved;
        _lastSkipped = skipped;
        _lastFailed = failed;
        _lastImportedTotal = importedTotal;
        _lastDuplicateTotal = duplicateTotal;
        _lastReconciliation = reconciliation;
        _lastResult = resultText;
        _pending = null;
      });
      await _persistLastImport(resultText);
      if (!mounted) return;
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
        customMessage:
            AppLocalizations.of(context)?.shiftImportFailed ??
            'Gagal mengimpor transaksi kasir',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  /// Rekonsiliasi lebih dalam: total laporan kasir dibandingkan dengan total
  /// transaksi yang benar-benar cocok, dipecah per metode pembayaran.
  Widget _buildReconciliationCard(AppLocalizations? l10n) {
    final reconciliation = _lastReconciliation;
    if (reconciliation == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;
    final methods = reconciliation.paymentMethods
        .where((method) => method.isVisible)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Text(
          l10n?.paymentMethodBreakdown ?? 'Rincian per Metode Pembayaran',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l10n?.reportedVsImported ?? 'Laporan vs diimpor',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        for (final method in methods)
          _reconRow(
            paymentMethodLabel(method.method, l10n),
            '${CurrencyUtils.formatRupiah(method.imported)} / '
                '${CurrencyUtils.formatRupiah(method.reported)}',
            method.isMatched ? emerald : rose,
          ),
        if (methods.isEmpty)
          _reconRow(
            l10n?.paymentMethodBreakdown ?? 'Rincian per Metode Pembayaran',
            '-',
            null,
          ),
        if (reconciliation.missingTransactionIds.isNotEmpty)
          _reconRow(
            l10n?.missingTransactions ?? 'Belum masuk',
            '${reconciliation.missingTransactionIds.length}',
            rose,
          ),
      ],
    );
  }

  Widget _reconRow(String label, String value, Color? valueColor) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 12.5, color: muted)),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: valueColor,
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatHint(BuildContext context) {
    return Row(
      key: const Key('import-format-hint'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.description_outlined,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            AppLocalizations.of(context)?.importSupportedFormats(
                  '${StoreHandoffService.version}',
                ) ??
                'Format didukung: .json laporan shift (versi '
                    '${StoreHandoffService.version}) · .csv/.json transaksi lama',
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontFeatures: _tabularFigures,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLastImportStatus(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context);
    final status = _lastImportAt == null
        ? (l10n?.neverImported ?? 'Belum pernah impor')
        : '${l10n?.lastImportedAt(DateFormat('dd/MM/yyyy HH:mm').format(_lastImportAt!)) ?? 'Terakhir diimpor: ${DateFormat('dd/MM/yyyy HH:mm').format(_lastImportAt!)}'}'
              '${_persistedLastResult != null ? ' · $_persistedLastResult' : ''}';
    return Row(
      key: const Key('import-last-status'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.history, size: 14, color: muted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            status,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              color: muted,
              fontFeatures: _tabularFigures,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildValidationCard(BuildContext context, AppLocalizations? l10n) {
    final pending = _pending!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final isDark = theme.brightness == Brightness.dark;
    final emerald = context.appColors.success;
    final shift = pending.shift;

    return Card(
      key: const Key('import-validation-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: InventoryTheme.brandEmerald.withValues(
                      alpha: isDark ? 0.2 : 0.12,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 18, color: emerald),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n?.fileValidReady ?? 'File valid — siap diimpor',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    pending.format,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: muted,
                      fontFeatures: _tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              pending.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 6),
            Text(
              l10n?.importValidationSummary(
                    '${pending.transactions.length}',
                    CurrencyUtils.formatRupiah(pending.total),
                  ) ??
                  '${pending.transactions.length} transaksi · '
                      '${CurrencyUtils.formatRupiah(pending.total)}',
              key: const Key('import-validation-summary'),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
                fontFeatures: _tabularFigures,
              ),
            ),
            if (shift != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n?.shiftSummaryLine(
                      shift.cashierName.isEmpty ? '-' : shift.cashierName,
                      shift.storeName.isEmpty ? '-' : shift.storeName,
                      DateFormat(
                        'dd/MM/yyyy HH:mm',
                      ).format(shift.closedAt.toLocal()),
                    ) ??
                    'Shift ${shift.cashierName.isEmpty ? '-' : shift.cashierName} · '
                        '${shift.storeName.isEmpty ? '-' : shift.storeName} · '
                        '${DateFormat('dd/MM/yyyy HH:mm').format(shift.closedAt.toLocal())}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: muted,
                  fontFeatures: _tabularFigures,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('import-validation-repick'),
                  onPressed: _isBusy ? null : _pickAndValidate,
                  child: Text(l10n?.cancel ?? 'Batal'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const Key('import-validation-continue'),
                  onPressed: _isBusy ? null : _pickAndImport,
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(l10n?.continueImport ?? 'Lanjut Impor'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;

    return Scaffold(
      appBar: PageHeader(
        title: l10n?.importTransactionsTitle ?? 'Impor Transaksi Kasir',
        subtitle:
            l10n?.importTransactionsSubtitle ??
            'Terima file shift dari kasir agar penjualan masuk ke laporan.',
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: context.appColors.accentSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.file_download_outlined,
                                  color: InventoryTheme.brandEmerald,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n?.cashierReport ?? 'Laporan dari kasir',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n?.cashierReportHint ??
                                'Saat tutup toko, kasir membagikan file laporan shift. '
                                    'Buka file itu di sini; transaksi masuk ke riwayat POS '
                                    'dan stok bahan berkurang otomatis.',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: muted,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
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
                            label: Text(
                              l10n?.pickShiftFile ?? 'Pilih File Laporan Shift',
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildFormatHint(context),
                          const SizedBox(height: 4),
                          _buildLastImportStatus(context),
                        ],
                      ),
                    ),
                  ),
                  if (_pending != null) ...[
                    const SizedBox(height: 16),
                    _buildValidationCard(context, l10n),
                  ],
                  if (_lastResult != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      margin: EdgeInsets.zero,
                      color: context.appColors.successSurface,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.lastImport ?? 'Impor terakhir',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _lastResult!,
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurface,
                                fontFeatures: _tabularFigures,
                              ),
                            ),
                            if (_lastShift != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${l10n?.cashierLabel ?? 'Kasir'}: ${_lastShift!.cashierName.isEmpty ? '-' : _lastShift!.cashierName}\n'
                                '${l10n?.storeLabel ?? 'Toko'}: ${_lastShift!.storeName.isEmpty ? '-' : _lastShift!.storeName}\n'
                                '${l10n?.reportTotal ?? 'Total laporan'}: ${CurrencyUtils.formatRupiah(_lastShift!.total)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: muted,
                                  fontFeatures: _tabularFigures,
                                ),
                              ),
                            ],
                            Divider(
                              height: 24,
                              color: theme.colorScheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            Text(
                              l10n?.reconciliation ?? 'Rekonsiliasi',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _reconRow(
                              l10n?.newTransactions ?? 'Transaksi baru',
                              '$_lastSaved · ${CurrencyUtils.formatRupiah(_lastImportedTotal)}',
                              emerald,
                            ),
                            _reconRow(
                              l10n?.alreadyPresent ?? 'Sudah ada (cocok)',
                              '$_lastSkipped · ${CurrencyUtils.formatRupiah(_lastDuplicateTotal)}',
                              muted,
                            ),
                            if (_lastFailed > 0)
                              _reconRow(
                                l10n?.failedDueToStock ?? 'Gagal karena stok',
                                l10n?.transactionCount('$_lastFailed') ??
                                    '$_lastFailed transaksi',
                                rose,
                              ),
                            if (_lastShift != null &&
                                _lastShift!.hasCashReconciliation) ...[
                              const SizedBox(height: 6),
                              _reconRow(
                                l10n?.expectedCash ?? 'Kas seharusnya',
                                CurrencyUtils.formatRupiah(
                                  _lastShift!.expectedCash,
                                ),
                                null,
                              ),
                              if (_lastShift!.countedCash > 0)
                                _reconRow(
                                  l10n?.countedCash ?? 'Kas dihitung kasir',
                                  '${CurrencyUtils.formatRupiah(_lastShift!.countedCash)} '
                                      '(${_lastShift!.cashVariance >= 0 ? '+' : ''}'
                                      '${CurrencyUtils.formatRupiah(_lastShift!.cashVariance)})',
                                  _lastShift!.cashVariance.abs() < 0.5
                                      ? emerald
                                      : rose,
                                ),
                            ],
                            _buildReconciliationCard(l10n),
                            const SizedBox(height: 6),
                            Text(
                              l10n?.duplicateNote ??
                                  'Transaksi yang sudah pernah diimpor dianggap cocok '
                                      'dan tidak ditambahkan dua kali.',
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
