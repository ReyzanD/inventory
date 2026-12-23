import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_theme.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import 'inventory_status_badge.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Desktop-optimized virtualized table view for inventory items.
///
/// The header is a pinned sliver so rows scroll underneath an opaque surface
/// instead of disappearing behind a floating header or clipping mid-glyph.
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
  static const double _actionsWidth = 164.0;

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
    final borderColor = context.appColors.border;
    final surfaceColor = isDark ? InventoryTheme.darkSurface : Colors.white;
    final headerBg = isDark ? InventoryTheme.darkRail : const Color(0xFFF8FAFC);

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
              child: CustomScrollView(
                key: const Key('inventory-table-scroll'),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _InventoryTableHeaderDelegate(
                      height: 44,
                      child: _buildHeaderRow(
                        context,
                        headerBg,
                        borderColor,
                        isDark,
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildDataRow(
                        context,
                        items[index],
                        isDark,
                        borderColor,
                        isLast: index == items.length - 1,
                      ),
                      childCount: items.length,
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
      color: isDark ? context.appColors.muted : const Color(0xFF55635E),
    );

    return Container(
      key: const Key('inventory-table-header'),
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Text(
              l10n?.materialNameColumn ?? 'Nama Bahan',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 11,
            child: Text(l10n?.categoryLabel ?? 'Kategori', style: headerStyle),
          ),
          Expanded(
            flex: 21,
            child: Text(
              l10n?.remainingStockColumn ?? 'Stok Tersisa',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 15,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  l10n?.costPriceColumn ?? 'Harga Modal',
                  key: const Key('inventory-cost-header'),
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 18,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, right: 8),
              child: Text(
                l10n?.sellPriceMarginColumn ?? 'Harga Jual & Margin',
                style: headerStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(l10n?.addedColumn ?? 'Ditambahkan', style: headerStyle),
          ),
          SizedBox(
            width: _actionsWidth,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(l10n?.actionsColumn ?? 'Aksi', style: headerStyle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(
    BuildContext context,
    InventoryItem item,
    bool isDark,
    Color borderColor, {
    required bool isLast,
  }) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final primaryText = colors.onSurface;
    final secondaryText = isDark ? colors.muted : const Color(0xFF55635E);
    final sellPrice = item.sellingPricePerUnit;
    final margin = sellPrice != null ? sellPrice - item.costPerUnit : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onRowTap(item),
        hoverColor: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.grey.withValues(alpha: 0.05),
        child: Container(
          decoration: BoxDecoration(
            border: isLast
                ? null
                : Border(bottom: BorderSide(color: borderColor)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Nama Bahan
              Expanded(
                flex: 22,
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
                          style: TextStyle(fontSize: 12, color: secondaryText),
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
                            fontSize: 12,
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
                flex: 11,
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
                            ? Colors.white.withValues(alpha: 0.07)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        inventoryCategoryLabel(item.category, l10n),
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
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
                flex: 21,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InventoryStatusBadge(
                      quantity: item.quantity,
                      unit: item.unit,
                      lowStockThreshold: item.lowStockThreshold,
                      fontSize: 12,
                      statusFontSize: 12,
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
                flex: 15,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${CurrencyUtils.formatRupiah(item.costPerUnit)}/${item.unit}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: primaryText,
                          fontFeatures: _tabularFigures,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total: ${CurrencyUtils.formatRupiah(item.quantity * item.costPerUnit)}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                          fontFeatures: _tabularFigures,
                        ),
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
                  padding: const EdgeInsets.only(left: 4, right: 8),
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
                                color: colors.success,
                                fontFeatures: _tabularFigures,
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
                                  color: colors.successSurface,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${margin >= 0 ? '+' : ''}${CurrencyUtils.formatRupiah(margin)}/${item.unit}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.success,
                                    fontFeatures: _tabularFigures,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        )
                      : Text(
                          l10n?.viaRecipe ?? 'Via resep',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: secondaryText,
                          ),
                        ),
                ),
              ),
              // Ditambahkan
              Expanded(
                flex: 10,
                child: Text(
                  formatInventoryDate(item.dateAdded),
                  style: TextStyle(
                    fontSize: 12,
                    color: secondaryText,
                    fontFeatures: _tabularFigures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Aksi
              SizedBox(
                width: _actionsWidth,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StockStepper(
                      item: item,
                      l10n: l10n,
                      isDark: isDark,
                      onAddStock: onAddStock,
                      onDeductStock: onDeductStock,
                    ),
                    const SizedBox(width: 6),
                    TextButton(
                      key: Key('inventory-edit-${item.id}'),
                      onPressed: () => onEdit(item),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        foregroundColor: colors.info,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        l10n?.edit ?? 'Edit',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    PopupMenuButton<String>(
                      key: Key('inventory-row-menu-${item.id}'),
                      tooltip: l10n?.moreActionsTooltip ?? 'Aksi lainnya',
                      color: isDark ? InventoryTheme.darkSurface : Colors.white,
                      padding: EdgeInsets.zero,
                      position: PopupMenuPosition.under,
                      onSelected: (value) {
                        if (value == 'delete') onDelete(item);
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.delete,
                                size: 16,
                                color: colors.danger,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n?.deleteMaterialAction ?? 'Hapus bahan',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: colors.danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: Icon(
                          Icons.more_vert,
                          size: 18,
                          color: secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockStepper extends StatelessWidget {
  final InventoryItem item;
  final AppLocalizations? l10n;
  final bool isDark;
  final ValueChanged<InventoryItem> onAddStock;
  final ValueChanged<InventoryItem>? onDeductStock;

  const _StockStepper({
    required this.item,
    required this.l10n,
    required this.isDark,
    required this.onAddStock,
    required this.onDeductStock,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderColor = colors.border;

    return Container(
      key: Key('inventory-stepper-${item.id}'),
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.grey.withValues(alpha: 0.04),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onDeductStock != null)
            _StepperIconButton(
              key: Key('inventory-deduct-${item.id}'),
              icon: AppIcons.removeStock,
              tooltip: l10n?.deductStockTooltip ?? 'Kurangi Stok',
              color: colors.warning,
              onPressed: () => onDeductStock!(item),
            ),
          _StepperIconButton(
            key: Key('inventory-add-stock-${item.id}'),
            icon: AppIcons.addStock,
            tooltip: l10n?.addStockTooltip ?? 'Tambah Stok',
            color: colors.success,
            onPressed: () => onAddStock(item),
          ),
        ],
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _StepperIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 16, color: color),
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 30),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _InventoryTableHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  const _InventoryTableHeaderDelegate({
    required this.height,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(covariant _InventoryTableHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}
