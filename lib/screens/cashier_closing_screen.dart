import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pos_transaction.dart';
import '../providers/settings_provider.dart';
import '../services/local_database_service.dart';
import '../services/pos_export_service.dart';
import '../services/store_handoff_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';

/// Layar kasir untuk melihat ringkasan shift dan membagikan transaksinya ke
/// pemilik sebelum menutup shift.
class CashierClosingScreen extends ConsumerStatefulWidget {
  const CashierClosingScreen({super.key});

  @override
  ConsumerState<CashierClosingScreen> createState() =>
      _CashierClosingScreenState();
}

class _CashierClosingScreenState extends ConsumerState<CashierClosingScreen> {
  final StoreHandoffService _handoff = StoreHandoffService();
  final PosExportService _exportService = PosExportService();

  bool _isLoading = true;
  bool _isSharing = false;
  List<PosTransaction> _transactions = const [];

  DateTime _shiftStart() {
    final settings = ref.read(settingsProvider);
    if (settings.shiftStartedAtMillis > 0) {
      return DateTime.fromMillisecondsSinceEpoch(settings.shiftStartedAtMillis);
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final service = await LocalDatabaseService().posTransactionService;
      final all = await service.getAllPosTransactions();
      final start = _shiftStart();
      final current =
          all.where((t) => !t.transactionDate.isBefore(start)).toList()
            ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

      if (!mounted) return;
      setState(() {
        _transactions = current;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal memuat transaksi shift',
      );
    }
  }

  double get _total =>
      _transactions.fold(0.0, (sum, transaction) => sum + transaction.total);

  int get _itemCount => _transactions.fold(
    0,
    (sum, transaction) =>
        sum + transaction.items.fold(0, (s, item) => s + item.quantity),
  );

  Future<void> _shareShift() async {
    if (_transactions.isEmpty) {
      ErrorHandler.showWarningToast(
        context,
        'Belum ada transaksi pada shift ini.',
      );
      return;
    }

    final settings = ref.read(settingsProvider);
    setState(() => _isSharing = true);
    try {
      final content = _handoff.buildShiftJson(
        storeName: settings.storeName,
        cashierName: settings.cashierName,
        shiftStartedAt: _shiftStart(),
        transactions: _transactions,
      );
      final stamp = DateTime.now();
      final filename =
          'shift_${stamp.year}${stamp.month.toString().padLeft(2, '0')}'
          '${stamp.day.toString().padLeft(2, '0')}_'
          '${stamp.hour.toString().padLeft(2, '0')}'
          '${stamp.minute.toString().padLeft(2, '0')}.json';
      final file = await _exportService.saveExportFile(
        content,
        filename,
        isJson: true,
      );
      await _exportService.shareExportFile(
        file,
        text: 'Laporan shift kasir untuk pemilik',
      );

      if (!mounted) return;
      final closeShift = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Shift sudah dibagikan'),
          content: const Text(
            'Tandai shift ini selesai? Transaksi berikutnya akan dihitung '
            'sebagai shift baru.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tutup Shift'),
            ),
          ],
        ),
      );

      if (closeShift == true) {
        await ref
            .read(settingsProvider.notifier)
            .updateShiftStart(DateTime.now());
        if (!mounted) return;
        await _loadTransactions();
        if (!mounted) return;
        ErrorHandler.showSuccessSnackBar(
          context,
          'Shift ditutup. Transaksi baru akan masuk ke shift berikutnya.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal membagikan laporan shift',
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _backToOwner() async {
    final settings = ref.read(settingsProvider);
    if (settings.ownerPin.isNotEmpty) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Masuk sebagai Pemilik'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'PIN Pemilik',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, controller.text == settings.ownerPin),
              child: const Text('Masuk'),
            ),
          ],
        ),
      );
      controller.dispose();
      if (ok != true) {
        if (ok == false && mounted) {
          ErrorHandler.showErrorSnackBar(
            context,
            Exception('PIN salah'),
            customMessage: 'PIN pemilik salah',
          );
        }
        return;
      }
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Kembali ke Mode Pemilik'),
          content: const Text(
            'Perangkat ini akan membuka akses penuh pemilik. Lanjutkan?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Lanjutkan'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await ref.read(settingsProvider.notifier).updateStoreRole('owner');
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final start = _shiftStart();
    final store = settings.storeName.isEmpty ? 'Toko' : settings.storeName;

    return Scaffold(
      appBar: PageHeader(
        title: 'Tutup Kasir',
        subtitle: 'Ringkasan shift hari ini dan laporan untuk pemilik.',
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _loadTransactions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTransactions,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kasir: ${settings.cashierName.isEmpty ? '-' : settings.cashierName}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'Shift mulai: ${_formatDateTime(start)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Divider(height: 24),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: _summaryTile(
                              context,
                              '${_transactions.length}',
                              'Transaksi',
                              Icons.receipt_long_outlined,
                            ),
                          ),
                          Expanded(
                            child: _summaryTile(
                              context,
                              '$_itemCount',
                              'Item terjual',
                              Icons.local_mall_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total penjualan shift',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              CurrencyUtils.formatRupiah(_total),
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isLoading || _isSharing ? null : _shareShift,
              icon: _isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.ios_share),
              label: const Text('Bagikan Laporan Shift'),
            ),
            const SizedBox(height: 8),
            Text(
              'Kirim file ke pemilik (WhatsApp, email, atau drive). Pemilik '
              'mengimpornya di menu Impor Transaksi Kasir; stok pemilik ikut '
              'berkurang sesuai penjualan.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _backToOwner,
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Kembali ke Mode Pemilik'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  String _formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}
