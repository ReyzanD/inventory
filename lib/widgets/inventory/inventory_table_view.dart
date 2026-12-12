import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import 'inventory_status_badge.dart';

/// Desktop-optimized virtualized table view for inventory items.
class InventoryTableView extends StatelessWidget {
  final List<InventoryItem> items;

  /// Nama supplier per ID, untuk ditampilkan di bawah nama bahan.
  final Map<String, String> supplierNames;
  final ValueChanged<InventoryItem> onRowTap;
  final ValueChanged<InventoryItem> onAddStock;
  final ValueChanged<InventoryItem>? onDeductStock;
  final ValueChanged<InventoryItem> onEdit;
  final ValueChanged<InventoryItem> onDelete;

  static const double _minTableWidth = 960.0;

  const InventoryTableView({
    super.key,
    required this.items,
    this.supplierNames = const {},
    required this.onRowTap,
    required this.onAddStock,
    this.onDeductStock,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.grey.shade200;
    final surfaceColor = isDark ? const Color(0xFF152725) : Colors.white;
    final headerBg = isDark ? const Color(0xFF1D3330) : const Color(0xFFF8FAFC);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Container(
        key: const Key('inventory-table-view'),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth < _minTableWidth
                ? _minTableWidth
                : constraints.maxWidth;
            final tableContent = SizedBox(
              width: tableWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  _buildHeaderRow(context, headerBg, borderColor, isDark),
                  Expanded(
                    child: ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, thickness: 1, color: borderColor),
                      itemBuilder: (context, index) =>
                          _buildDataRow(context, items[index], isDark),
                    ),
                  ),
                ],
              ),
            );

            if (constraints.maxWidth < _minTableWidth) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: tableContent,
              );
            }
            return tableContent;
          },
        ),
      ),
    );
  }

  Widget _buildHeaderRow(
    BuildContext context,
    Color headerBg,
    Color borderColor,
    bool isDark,
  ) {
    final l10n = AppLocalizations.of(context);
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: isDark ? Colors.white70 : Colors.grey[700],
    );

    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 24,
            child: Text(
              l10n?.materialNameColumn ?? 'Nama Bahan',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(l10n?.categoryLabel ?? 'Kategori', style: headerStyle),
          ),
          Expanded(
            flex: 18,
            child: Text(
              l10n?.remainingStockColumn ?? 'Stok Tersisa',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 14,
            child: Text(
              l10n?.costPriceColumn ?? 'Harga Modal',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 18,
            child: Text(
              l10n?.sellPriceMarginColumn ?? 'Harga Jual & Margin',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 11,
            child: Text(l10n?.addedColumn ?? 'Ditambahkan', style: headerStyle),
          ),
          SizedBox(
            width: 164,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                l10n?.actionsColumn ?? 'Aksi',
                style: headerStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(BuildContext context, InventoryItem item, bool isDark) {
    final l10n = AppLocalizations.of(context);
    final primaryText = isDark ? Colors.white : Colors.grey[900]!;
    final secondaryText = isDark ? Colors.white70 : Colors.grey[600]!;
    final sellPrice = item.sellingPricePerUnit;
    final margin = sellPrice != null ? sellPrice - item.costPerUnit : null;

    return InkWell(
      onTap: () => onRowTap(item),
      hoverColor: isDark
          ? Colors.white.withValues(alpha: 0.04)
          : Colors.grey.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Nama Bahan
            Expanded(
              flex: 24,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.description,
                        style: TextStyle(fontSize: 11.5, color: secondaryText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (item.supplierId != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n?.supplierLabel(
                              supplierNames[item.supplierId] ??
                                  (l10n.unknownSupplier),
                            ) ??
                            'Supplier: ${supplierNames[item.supplierId] ?? 'tidak dikenal'}',
                        key: Key('inventory-supplier-${item.id}'),
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: secondaryText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Kategori
            Expanded(
              flex: 12,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.09)
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      inventoryCategoryLabel(item.category, l10n),
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            // Stok Tersisa
            Expanded(
              flex: 18,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: InventoryStatusBadge(
                    quantity: item.quantity,
                    unit: item.unit,
                    lowStockThreshold: item.lowStockThreshold,
                    fontSize: 11.5,
                    statusFontSize: 10.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                  ),
                ),
              ),
            ),
            // Harga Modal
            Expanded(
              flex: 14,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${CurrencyUtils.formatRupiah(item.costPerUnit)}/${item.unit}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total: ${CurrencyUtils.formatRupiah(item.quantity * item.costPerUnit)}',
                      style: TextStyle(fontSize: 11, color: secondaryText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            // Harga Jual & Margin
            Expanded(
              flex: 18,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: sellPrice != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n?.sellLabel(
                                  CurrencyUtils.formatRupiah(sellPrice),
                                  item.unit,
                                ) ??
                                'Jual: ${CurrencyUtils.formatRupiah(sellPrice)}/${item.unit}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : Colors.green[700],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (margin != null) ...[
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0x2E10B981)
                                    : Colors.green[50],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${margin >= 0 ? '+' : ''}${CurrencyUtils.formatRupiah(margin)}/${item.unit}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFFA7F3D0)
                                      : Colors.green[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      )
                    : Text(
                        '-',
                        style: TextStyle(fontSize: 12.5, color: secondaryText),
                      ),
              ),
            ),
            // Ditambahkan
            Expanded(
              flex: 11,
              child: Text(
                formatInventoryDate(item.dateAdded),
                style: TextStyle(fontSize: 12, color: secondaryText),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Aksi
            SizedBox(
              width: 164,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionIconButton(
                    icon: AppIcons.addStock,
                    tooltip: l10n?.addStockTooltip ?? 'Tambah Stok',
                    color: isDark
                        ? const Color(0xFF6EE7B7)
                        : Colors.green[700]!,
                    onPressed: () => onAddStock(item),
                  ),
                  if (onDeductStock != null) ...[
                    const SizedBox(width: 2),
                    _ActionIconButton(
                      icon: AppIcons.removeStock,
                      tooltip:
                          l10n?.deductStockTooltip ?? 'Kurangi Stok',
                      color: isDark ? Colors.orange[300]! : Colors.orange[700]!,
                      onPressed: () => onDeductStock!(item),
                    ),
                  ],
                  const SizedBox(width: 2),
                  _ActionIconButton(
                    icon: AppIcons.edit,
                    tooltip: l10n?.edit ?? 'Edit',
                    color: isDark ? Colors.lightBlue[300]! : Colors.blue[700]!,
                    onPressed: () => onEdit(item),
                  ),
                  const SizedBox(width: 2),
                  _ActionIconButton(
                    icon: AppIcons.delete,
                    tooltip: l10n?.delete ?? 'Hapus',
                    color: isDark ? Colors.red[300]! : Colors.red[600]!,
                    onPressed: () => onDelete(item),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 18, color: color),
      tooltip: tooltip,
      onPressed: onPressed,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
