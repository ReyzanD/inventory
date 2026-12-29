import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../models/extensions/inventory_item_extensions.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../utils/unit_format.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

/// Tampilan stok untuk kasir: hanya membaca jumlah bahan yang tersisa.
/// Tidak ada tambah, ubah, atau hapus, dan harga modal tidak ditampilkan.
class CashierStockScreen extends StatefulWidget {
  const CashierStockScreen({super.key});

  @override
  State<CashierStockScreen> createState() => _CashierStockScreenState();
}

class _CashierStockScreenState extends State<CashierStockScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final provider = context.read<InventoryProvider>();
      await provider.loadInventoryItems(forceRefresh: true);
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.failedLoadStock ??
            'Gagal memuat stok',
      );
    }
  }

  List<InventoryItem> _filtered(List<InventoryItem> items) {
    if (_query.trim().isEmpty) return items;
    final query = _query.toLowerCase();
    return items
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.category.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final l10n = AppLocalizations.of(context);
        if (provider.isLoadingInventory && provider.inventoryItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = _filtered(provider.inventoryItems);
        final lowStockCount = provider.inventoryItems
            .where((item) => item.isLowStock)
            .length;

        return Scaffold(
          appBar: PageHeader(
            title: l10n?.cashierStockTitle ?? 'Stok Tersisa',
            subtitle:
                l10n?.cashierStockSubtitle ??
                'Jumlah bahan yang masih bisa dijual (hanya lihat).',
            actions: [
              IconButton(
                tooltip: l10n?.reloadTooltip ?? 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Column(
            children: [
              // Header pencarian dan ringkasan tetap di atas; daftar di
              // bawahnya dipotong rapi oleh viewport sendiri.
              Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Column(
                  key: const Key('cashier-stock-header'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText:
                              l10n?.cashierStockSearchHint ?? 'Cari bahan...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          isDense: true,
                        ),
                        onChanged: (value) => setState(() => _query = value),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n?.cashierStockCount(
                                    '${provider.inventoryItems.length}',
                                  ) ??
                                  '${provider.inventoryItems.length} bahan',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontSize: 13,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                            ),
                          ),
                          if (lowStockCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: context.appColors.warningSurface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n?.cashierStockLowStockCount(
                                      '$lowStockCount',
                                    ) ??
                                    '$lowStockCount stok menipis',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.appColors.warning,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ClipRect(
                  child: items.isEmpty
                      ? _emptyState(
                          context,
                          hasItems: provider.inventoryItems.isNotEmpty,
                        )
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.separated(
                            key: const Key('cashier-stock-list'),
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final isLow = item.isLowStock;
                              final unit = formatUnitLabel(item.unit);
                              return Card(
                                margin: EdgeInsets.zero,
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: context.appColors.accentSurface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.inventory_2_outlined,
                                      color: context.appColors.accent,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  subtitle: Text(
                                    item.category.isEmpty
                                        ? unit
                                        : '${item.category} • $unit',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: context.appColors.muted,
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${CurrencyUtils.formatQuantity(item.quantity)} $unit',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isLow
                                              ? context.appColors.warning
                                              : context.appColors.accent,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      if (isLow)
                                        Text(
                                          l10n?.shiftSummaryLowStock ??
                                              'Stok menipis',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: context.appColors.warning,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context, {required bool hasItems}) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: context.appColors.muted,
            ),
            const SizedBox(height: 12),
            Text(
              hasItems
                  ? (l10n?.ingredientNotFound ?? 'Bahan tidak ditemukan')
                  : (l10n?.cashierStockEmptyTitle ?? 'Belum ada data stok'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              hasItems
                  ? (l10n?.cashierStockNoResults ?? 'Coba kata kunci lain.')
                  : (l10n?.cashierStockEmptyHint ??
                        'Impor data toko dari pemilik di menu Data Toko.'),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
