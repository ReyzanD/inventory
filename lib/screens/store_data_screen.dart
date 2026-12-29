import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/generated/app_localizations.dart';
import '../providers/inventory_provider.dart';
import '../providers/pos_product_provider.dart';
import '../providers/settings_provider.dart';
import '../services/pos_export_service.dart';
import '../services/stock_adjustment_service.dart';
import '../services/store_handoff_service.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];
const String _lastSharedKey = 'lastStoreDataSharedMillis';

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
  DateTime? _lastSharedAt;

  @override
  void initState() {
    super.initState();
    _loadLastShared();
  }

  Future<void> _loadLastShared() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final millis = prefs.getInt(_lastSharedKey);
      if (!mounted || millis == null) return;
      setState(() => _lastSharedAt = DateTime.fromMillisecondsSinceEpoch(millis));
    } catch (_) {
      // Waktu berbagi terakhir hanya pelengkap; abaikan bila gagal dibaca.
    }
  }

  Future<void> _markShared() async {
    final now = DateTime.now();
    if (mounted) setState(() => _lastSharedAt = now);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastSharedKey, now.millisecondsSinceEpoch);
    } catch (_) {
      // Tetap tampilkan waktu di layar walau gagal disimpan.
    }
  }

  Future<void> _shareCatalog() async {
    final l10n = AppLocalizations.of(context);
    final settings = ref.read(settingsProvider);
    final inventoryProvider = context.read<InventoryProvider>();

    if (inventoryProvider.inventoryItems.isEmpty &&
        inventoryProvider.products.isEmpty) {
      ErrorHandler.showWarningToast(
        context,
        l10n?.storeDataShareEmpty ??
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
      await _exportService.shareExportFile(
        file,
        text: l10n?.storeDataShareText ?? 'Data toko untuk kasir',
      );
      await _markShared();
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        l10n?.storeDataSharedSuccess ??
            'Data toko dibagikan. Minta kasir mengimpornya di menu Data Toko.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            l10n?.storeDataShareFailed ?? 'Gagal membagikan data toko',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _receiveCatalog() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isBusy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle:
            l10n?.storeDataPickDialogTitle ??
            'Pilih file data toko dari pemilik',
      );
      if (picked.isEmpty || picked.single.path == null) {
        return;
      }

      final content = await File(picked.single.path!).readAsString();
      final payload = _handoff.tryParseCatalog(content);
      if (payload == null) {
        throw FormatException(
          l10n?.storeDataWrongFile ??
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
          ? (l10n?.storeDataAdjustmentNote(
                  '${result.stockAdjustmentsApplied}',
                ) ??
                ', ${result.stockAdjustmentsApplied} perubahan stok')
          : '';
      ErrorHandler.showSuccessSnackBar(
        context,
        l10n?.storeDataReceiveSuccess(
              '${result.totalInventory}',
              '${result.totalProducts}',
              adjustmentNote,
            ) ??
            'Data toko diterima: ${result.totalInventory} bahan, '
                '${result.totalProducts} produk$adjustmentNote.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            l10n?.storeDataReceiveFailed ?? 'Gagal menerima data toko',
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final inventoryProvider = context.watch<InventoryProvider>();
    final storeLabel = settings.storeName.isEmpty
        ? (l10n?.storeUnnamedLabel ?? 'Toko belum diberi nama')
        : settings.storeName;

    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final shareMeta = _lastSharedAt == null
        ? (l10n?.storeNeverShared ?? 'Belum pernah dibagikan')
        : (l10n?.storeLastShared(
                DateFormat('dd/MM/yyyy HH:mm').format(_lastSharedAt!),
              ) ??
              'Terakhir dibagikan: '
                  '${DateFormat('dd/MM/yyyy HH:mm').format(_lastSharedAt!)}');

    return Scaffold(
      appBar: PageHeader(
        title: settings.isCashier
            ? (l10n?.storeDataCashierTitle ?? 'Data Toko')
            : (l10n?.storeDataLabel ?? 'Data untuk Kasir'),
        subtitle: settings.isCashier
            ? (l10n?.storeDataCashierSubtitle ??
                  'Impor file data_toko dari pemilik agar produk muncul di POS.')
            : (l10n?.storeDataOwnerSubtitle ??
                  'Bagikan produk dan stok ke perangkat kasir lewat file JSON.'),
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
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: context.appColors.accentSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.storefront,
                                  color: InventoryTheme.brandEmerald,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  storeLabel,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            settings.isCashier
                                ? (l10n?.storeDataCashierRoleBody ??
                                      'Perangkat ini berjalan sebagai kasir. Impor file dari '
                                          'pemilik supaya daftar produk dan stok tersedia di POS.')
                                : (l10n?.storeDataOwnerRoleBody ??
                                      'Bagikan stok dan produk di perangkat ini ke perangkat '
                                          'kasir. Kasir hanya bisa menjual, tidak mengubah stok '
                                          'atau melihat laporan pemilik.'),
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!settings.isCashier)
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _stat(
                                    context,
                                    '${inventoryProvider.inventoryItems.length}',
                                    l10n?.storeDataStockStat ??
                                        'Bahan / stok',
                                    Icons.inventory_2_outlined,
                                  ),
                                ),
                                Expanded(
                                  child: _stat(
                                    context,
                                    '${inventoryProvider.products.length}',
                                    l10n?.storeDataProductsStat ??
                                        'Produk jual',
                                    Icons.local_cafe_outlined,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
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
                              label: Text(
                                l10n?.storeDataShareButton ??
                                    'Bagikan Data Toko',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n?.storeDataShareHint ??
                                  'File berisi produk, bahan, dan jumlah stok. Kirim lewat '
                                      'WhatsApp atau simpan ke drive, lalu buka di perangkat kasir.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: muted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              key: const Key('store-data-share-meta'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 14,
                                  color: muted,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    l10n?.storeDataShareMeta(
                                          shareMeta,
                                          '${StoreHandoffService.version}',
                                        ) ??
                                        '$shareMeta · JSON · format v${StoreHandoffService.version}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: muted,
                                      fontFeatures: _tabularFigures,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_lastImport != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: context.appColors.successSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l10n?.storeDataLastReceived(
                                        '${_lastImport!.totalInventory}',
                                        '${_lastImport!.inventoryInserted}',
                                        '${_lastImport!.inventoryUpdated}',
                                        '${_lastImport!.totalProducts}',
                                      ) ??
                                      'Terakhir diterima: ${_lastImport!.totalInventory} bahan '
                                          '(${_lastImport!.inventoryInserted} baru, '
                                          '${_lastImport!.inventoryUpdated} diperbarui) dan '
                                          '${_lastImport!.totalProducts} produk.',
                                  style: const TextStyle(fontSize: 13),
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
                              label: Text(
                                l10n?.storeDataPickFromOwnerButton ??
                                    'Pilih File dari Pemilik',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n?.storeDataNoOverwriteHint ??
                                  'Stok yang sudah ada tidak ditimpa, jadi menjual tidak '
                                      'mengembalikan stok lama saat data diimpor ulang.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.35,
                                color: muted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n?.storeDataFileFormat(
                                    '${StoreHandoffService.version}',
                                  ) ??
                                  'Format file: JSON · versi ${StoreHandoffService.version}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: muted,
                                fontFeatures: _tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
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
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: InventoryTheme.brandEmerald, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            fontFeatures: _tabularFigures,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
