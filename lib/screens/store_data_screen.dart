import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';

import '../providers/inventory_provider.dart';
import '../providers/pos_product_provider.dart';
import '../providers/settings_provider.dart';
import '../services/pos_export_service.dart';
import '../services/stock_adjustment_service.dart';
import '../services/store_handoff_service.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

/// Pemilik: bagikan katalog produk + stok ke perangkat kasir.
/// Kasir: terima dan simpan katalog tersebut di perangkatnya.
class StoreDataScreen extends ConsumerStatefulWidget {
  const StoreDataScreen({super.key});

  @override
  ConsumerState<StoreDataScreen> createState() => _StoreDataScreenState();
}

class _StoreDataScreenState extends ConsumerState<StoreDataScreen> {
  final StoreHandoffService _handoff = StoreHandoffService();
  final PosExportService _exportService = PosExportService();

  bool _isBusy = false;
  CatalogImportResult? _lastImport;

  Future<void> _shareCatalog() async {
    final settings = ref.read(settingsProvider);
    final inventoryProvider = context.read<InventoryProvider>();

    if (inventoryProvider.inventoryItems.isEmpty &&
        inventoryProvider.products.isEmpty) {
      ErrorHandler.showWarningToast(
        context,
        'Belum ada produk atau stok untuk dibagikan.',
      );
      return;
    }

    setState(() => _isBusy = true);
    try {
      // Perubahan stok (mis. restock) ikut dikirim supaya stok kasir ikut
      // bertambah, bukan hanya nama dan harga produknya.
      final pendingAdjustments = await StockAdjustmentService().getPending();
      final content = _handoff.buildCatalogJson(
        storeName: settings.storeName,
        inventoryItems: inventoryProvider.inventoryItems,
        products: inventoryProvider.products,
        stockAdjustments: pendingAdjustments,
      );
      final file = await _exportService.saveExportFile(
        content,
        'data_toko_${DateTime.now().millisecondsSinceEpoch}.json',
        isJson: true,
      );
      await _exportService.shareExportFile(file, text: 'Data toko untuk kasir');
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        'Data toko dibagikan. Minta kasir mengimpornya di menu Data Toko.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal membagikan data toko',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _receiveCatalog() async {
    setState(() => _isBusy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Pilih file data toko dari pemilik',
      );
      if (picked.isEmpty || picked.single.path == null) {
        return;
      }

      final content = await File(picked.single.path!).readAsString();
      final payload = _handoff.tryParseCatalog(content);
      if (payload == null) {
        throw const FormatException(
          'File bukan data toko. Minta pemilik membagikan file dari menu '
          'Data untuk Kasir.',
        );
      }

      final result = await _handoff.importCatalog(payload);

      // Catat waktu sinkron supaya layar kasir bisa memperingatkan data basi.
      final currentSettings = ref.read(settingsProvider);
      await ref
          .read(settingsProvider.notifier)
          .saveAllSettings(
            currentSettings.copyWith(
              lastDataSyncMillis: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      if (!mounted) return;
      final inventoryProvider = context.read<InventoryProvider>();
      final posProvider = context.read<PosProductProvider>();
      await inventoryProvider.loadInventoryItems(forceRefresh: true);
      await inventoryProvider.loadProducts(forceRefresh: true);
      await posProvider.loadImportedProducts(forceRefresh: true);

      if (!mounted) return;
      setState(() {
        _lastImport = result;
      });
      final adjustmentNote = result.stockAdjustmentsApplied > 0
          ? ', ${result.stockAdjustmentsApplied} perubahan stok'
          : '';
      ErrorHandler.showSuccessSnackBar(
        context,
        'Data toko diterima: ${result.totalInventory} bahan, '
        '${result.totalProducts} produk$adjustmentNote.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal menerima data toko',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final inventoryProvider = context.watch<InventoryProvider>();
    final storeLabel = settings.storeName.isEmpty
        ? 'Toko belum diberi nama'
        : settings.storeName;

    return Scaffold(
      appBar: PageHeader(
        title: settings.isCashier ? 'Data Toko' : 'Data untuk Kasir',
        subtitle: settings.isCashier
            ? 'Impor file data_toko dari pemilik agar produk muncul di POS.'
            : 'Bagikan produk dan stok ke perangkat kasir lewat file JSON.',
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
                        Icons.storefront,
                        color: context.appColors.accent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          storeLabel,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    settings.isCashier
                        ? 'Perangkat ini berjalan sebagai kasir. Impor file dari '
                              'pemilik supaya daftar produk dan stok tersedia di POS.'
                        : 'Bagikan stok dan produk di perangkat ini ke perangkat '
                              'kasir. Kasir hanya bisa menjual, tidak mengubah stok '
                              'atau melihat laporan pemilik.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!settings.isCashier)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _stat(
                            context,
                            '${inventoryProvider.inventoryItems.length}',
                            'Bahan / stok',
                            Icons.inventory_2_outlined,
                          ),
                        ),
                        Expanded(
                          child: _stat(
                            context,
                            '${inventoryProvider.products.length}',
                            'Produk jual',
                            Icons.local_cafe_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isBusy ? null : _shareCatalog,
                        icon: _isBusy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.ios_share),
                        label: const Text('Bagikan Data Toko'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'File berisi produk, bahan, dan jumlah stok. Kirim lewat '
                      'WhatsApp atau simpan ke drive, lalu buka di perangkat kasir.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_lastImport != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.appColors.successSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Terakhir diterima: ${_lastImport!.totalInventory} bahan '
                          '(${_lastImport!.inventoryInserted} baru, '
                          '${_lastImport!.inventoryUpdated} diperbarui) dan '
                          '${_lastImport!.totalProducts} produk.',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton.icon(
                      onPressed: _isBusy ? null : _receiveCatalog,
                      icon: _isBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.file_open_outlined),
                      label: const Text('Pilih File dari Pemilik'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Stok yang sudah ada tidak ditimpa, jadi menjual tidak '
                      'mengembalikan stok lama saat data diimpor ulang.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: context.appColors.accent),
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
}
