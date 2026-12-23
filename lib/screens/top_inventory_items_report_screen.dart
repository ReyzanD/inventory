import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';
import '../utils/currency_utils.dart';
import '../widgets/common/read_only_badge.dart';
import '../widgets/inventory/inventory_status_badge.dart';
import '../widgets/shell/shell_models.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Laporan bahan baku diurutkan dari stok terbanyak, hanya untuk dibaca.
///
/// Tidak ada aksi tambah, ubah, kurangi, atau hapus di halaman ini.
class TopInventoryItemsReportScreen extends StatelessWidget {
  const TopInventoryItemsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: const Key('top-inventory-report-screen'),
      appBar: PageHeader(
        title: l10n?.topInventoryItems ?? 'Item Inventori Teratas',
        subtitle:
            l10n?.topInventoryReportSubtitle ??
            'Diurutkan dari stok bahan terbanyak.',
        actions: const [ReadOnlyBadge()],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, _) {
          final items = [...provider.inventoryItems]
            ..sort((a, b) {
              final byQuantity = b.quantity.compareTo(a.quantity);
              if (byQuantity != 0) return byQuantity;
              final byValue = b.totalCost.compareTo(a.totalCost);
              if (byValue != 0) return byValue;
              return a.name.toLowerCase().compareTo(b.name.toLowerCase());
            });
          final totalValue = items.fold<double>(
            0,
            (sum, item) => sum + item.totalCost,
          );
          final topItem = items.isEmpty ? null : items.first;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isDark ? InventoryTheme.darkSurface : colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _SummaryStat(
                        key: const Key('top-inventory-top-item'),
                        label: l10n?.stock ?? 'Stok',
                        value: topItem == null
                            ? '-'
                            : '${topItem.name} · '
                                  '${CurrencyUtils.formatQuantity(topItem.quantity)} '
                                  '${topItem.unit}',
                        accent: colors.accent,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 42,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      color: colors.border,
                    ),
                    Expanded(
                      child: _SummaryStat(
                        key: const Key('top-inventory-total-items'),
                        label: l10n?.inventoryItems ?? 'Item Inventori',
                        value: '${items.length}',
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 42,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      color: colors.border,
                    ),
                    Expanded(
                      child: _SummaryStat(
                        key: const Key('top-inventory-total-value'),
                        label: l10n?.totalValue ?? 'Total Nilai',
                        value: CurrencyUtils.formatRupiah(totalValue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? InventoryTheme.darkSurface : colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? InventoryTheme.darkRail
                            : const Color(0xFFF8FAFC),
                        border: Border(
                          bottom: BorderSide(color: colors.border),
                        ),
                      ),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          color: colors.muted,
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 44, child: Text('#')),
                            Expanded(
                              flex: 5,
                              child: Text(
                                l10n?.materialNameColumn ?? 'Nama Bahan',
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(l10n?.categoryLabel ?? 'Kategori'),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                l10n?.stock ?? 'Stok',
                                textAlign: TextAlign.right,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                l10n?.totalValue ?? 'Total Nilai',
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          l10n?.noInventoryItemsAvailable ??
                              'Tidak ada bahan inventori.',
                          style: TextStyle(fontSize: 13, color: colors.muted),
                        ),
                      )
                    else
                      for (var index = 0; index < items.length; index++)
                        _InventoryReportRow(
                          key: Key('top-inventory-row-${items[index].id}'),
                          index: index,
                          item: items[index],
                          isLast: index == items.length - 1,
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n?.readOnlyReportNote ??
                    'Halaman ini hanya untuk melihat data.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _SummaryStat({
    super.key,
    required this.label,
    required this.value,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: accent ?? colors.onSurface,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _InventoryReportRow extends StatelessWidget {
  final int index;
  final InventoryItem item;
  final bool isLast;

  const _InventoryReportRow({
    super.key,
    required this.index,
    required this.item,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: index == 0 ? colors.accent : colors.muted,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  if (item.description.trim().isNotEmpty)
                    Text(
                      item.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              inventoryCategoryLabel(item.category, l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: colors.muted),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              CurrencyUtils.formatRupiah(item.totalCost),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
