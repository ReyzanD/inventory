import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../models/product.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../utils/unit_converter.dart';
import '../inventory/inventory_status_badge.dart';
import '../../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Structured, expandable desktop table for products with recipe breakdown,
/// missing-recipe action cues, and sanitized margin formatting.
class ProductTableView extends StatefulWidget {
  final List<Product> products;
  final Map<String, InventoryItem> inventoryById;
  final double Function(Product product) calculateCogs;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onArchive;

  /// Menghapus produk secara permanen setelah konfirmasi. Null menyembunyikan
  /// aksi Hapus di menu baris (mis. untuk tampilan baca-saja).
  final ValueChanged<Product>? onDelete;

  /// Sisa laba yang masih perlu dicapai bulan ini. Dipakai kolom "Unit ke
  /// Target": perkiraan unit produk ini yang harus terjual untuk menutupnya.
  /// 0 berarti target tidak diatur/tercapai dan kolom berisi "-".
  final double targetRemaining;

  /// Apakah target keuntungan sedang diatur. Dipakai menandai produk yang
  /// marginnya tidak akan pernah bisa menutup target (harga jual ≤ HPP).
  final bool hasProfitTarget;

  static const double _minTableWidth = 1020.0;

  const ProductTableView({
    super.key,
    required this.products,
    required this.inventoryById,
    required this.calculateCogs,
    required this.onEdit,
    required this.onArchive,
    this.onDelete,
    this.targetRemaining = 0,
    this.hasProfitTarget = false,
  });

  @override
  State<ProductTableView> createState() => _ProductTableViewState();
}

class _ProductTableViewState extends State<ProductTableView> {
  final Set<String> _expandedProductIds = {};

  void _toggleExpanded(String productId) {
    setState(() {
      if (_expandedProductIds.contains(productId)) {
        _expandedProductIds.remove(productId);
      } else {
        _expandedProductIds.add(productId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final borderColor = colors.border;
    final surfaceColor = colors.surface;
    final headerBg = scheme.surfaceContainerLow;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Container(
        key: const Key('product-table-view'),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth =
                constraints.maxWidth < ProductTableView._minTableWidth
                ? ProductTableView._minTableWidth
                : constraints.maxWidth;
            final tableContent = SizedBox(
              width: tableWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  _buildHeaderRow(headerBg, borderColor, isDark),
                  Expanded(
                    child: ListView.separated(
                      itemCount: widget.products.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, thickness: 1, color: borderColor),
                      itemBuilder: (context, index) => _buildExpandableRow(
                        context,
                        widget.products[index],
                        isDark,
                        borderColor,
                      ),
                    ),
                  ),
                ],
              ),
            );

            if (constraints.maxWidth < ProductTableView._minTableWidth) {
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

  Widget _buildHeaderRow(Color headerBg, Color borderColor, bool isDark) {
    final l10n = AppLocalizations.of(context);
    final headerStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: context.appColors.muted,
    );

    return Container(
      key: const Key('product-table-header'),
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Text(l10n?.productName ?? 'Nama Produk', style: headerStyle),
          ),
          Expanded(
            flex: 11,
            child: Text(l10n?.categoryLabel ?? 'Kategori', style: headerStyle),
          ),
          Expanded(
            flex: 15,
            child: Text(
              l10n?.productCostColumn ?? 'Harga Modal (HPP)',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(l10n?.sellingPrice ?? 'Harga Jual', style: headerStyle),
          ),
          Expanded(
            flex: 18,
            child: Text(
              l10n?.profitAndMarginColumn ?? 'Laba & Margin',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(
              l10n?.unitsToTargetColumn ?? 'Unit ke Target',
              style: headerStyle,
            ),
          ),
          Expanded(
            flex: 13,
            child: Text(
              l10n?.componentsCount ?? 'Komponen',
              style: headerStyle,
            ),
          ),
          SizedBox(
            width: 124,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(l10n?.actionsColumn ?? 'Aksi', style: headerStyle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableRow(
    BuildContext context,
    Product product,
    bool isDark,
    Color borderColor,
  ) {
    final l10n = AppLocalizations.of(context);
    final isExpanded = _expandedProductIds.contains(product.id);
    final hasRecipe = product.components.isNotEmpty;
    final cogs = hasRecipe ? widget.calculateCogs(product) : 0.0;
    final profit = product.sellingPrice - cogs;
    final primaryText = context.appColors.onSurface;
    final secondaryText = context.appColors.muted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          key: Key('product-row-${product.id}'),
          onTap: () => _toggleExpanded(product.id),
          hoverColor: context.appColors.onSurface.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                // Nama Produk
                Expanded(
                  flex: 22,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (product.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            product.description,
                            style: TextStyle(
                              fontSize: 12,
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
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          inventoryCategoryLabel(product.category),
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
                // Harga Modal (HPP)
                Expanded(
                  flex: 15,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: hasRecipe
                        ? Text(
                            CurrencyUtils.formatRupiah(cogs),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                              fontFeatures: _tabularFigures,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: _MissingRecipeBadge(isDark: isDark),
                          ),
                  ),
                ),
                // Harga Jual
                Expanded(
                  flex: 12,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      CurrencyUtils.formatRupiah(product.sellingPrice),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.accent,
                        fontFeatures: _tabularFigures,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                // Margin Keuntungan
                Expanded(
                  flex: 18,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildMarginCell(
                      hasRecipe: hasRecipe,
                      cogs: cogs,
                      profit: profit,
                      sellingPrice: product.sellingPrice,
                      isDark: isDark,
                      secondaryText: secondaryText,
                    ),
                  ),
                ),
                // Unit ke Target
                Expanded(
                  flex: 12,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildTargetUnitsCell(
                      hasRecipe: hasRecipe,
                      cogs: cogs,
                      sellingPrice: product.sellingPrice,
                      isDark: isDark,
                      secondaryText: secondaryText,
                      primaryText: primaryText,
                    ),
                  ),
                ),
                // Komponen
                Expanded(
                  flex: 13,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: hasRecipe
                        ? Text(
                            l10n?.recipeIngredientsCount(
                                  '${product.components.length}',
                                ) ??
                                '${product.components.length} komponen',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              key: Key('product-set-recipe-${product.id}'),
                              onTap: () => widget.onEdit(product),
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Text(
                                  l10n?.setRecipeAction ?? '+ Atur Resep',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: context.appColors.accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                // Aksi
                SizedBox(
                  width: 124,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _RowActionIcon(
                        key: Key('product-expand-${product.id}'),
                        icon: isExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        tooltip: isExpanded
                            ? (l10n?.collapseDetailsTooltip ?? 'Tutup rincian')
                            : (l10n?.expandDetailsTooltip ?? 'Lihat resep'),
                        color: secondaryText,
                        onPressed: () => _toggleExpanded(product.id),
                      ),
                      const SizedBox(width: 2),
                      _RowActionIcon(
                        key: Key('product-edit-${product.id}'),
                        icon: AppIcons.edit,
                        tooltip: l10n?.edit ?? 'Edit',
                        color: context.appColors.info,
                        onPressed: () => widget.onEdit(product),
                      ),
                      const SizedBox(width: 2),
                      PopupMenuButton<String>(
                        key: Key('product-row-menu-${product.id}'),
                        tooltip: l10n?.moreActionsTooltip ?? 'Aksi lainnya',
                        color: context.appColors.surface,
                        padding: EdgeInsets.zero,
                        position: PopupMenuPosition.under,
                        onSelected: (value) {
                          if (value == 'archive') widget.onArchive(product);
                          if (value == 'delete') widget.onDelete?.call(product);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem<String>(
                            value: 'archive',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.archive_outlined,
                                  size: 16,
                                  color: context.appColors.warning,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n?.archiveAction ?? 'Arsipkan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: context.appColors.warning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.onDelete != null)
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    AppIcons.delete,
                                    size: 16,
                                    color: context.appColors.danger,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n?.delete ?? 'Hapus',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: context.appColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        child: SizedBox(
                          width: 32,
                          height: 32,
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
        if (isExpanded)
          _buildExpandedBreakdown(
            product: product,
            cogs: cogs,
            isDark: isDark,
            borderColor: borderColor,
          ),
      ],
    );
  }

  /// Perkiraan unit produk ini untuk menutup sisa target keuntungan bulan ini.
  Widget _buildTargetUnitsCell({
    required bool hasRecipe,
    required double cogs,
    required double sellingPrice,
    required bool isDark,
    required Color secondaryText,
    required Color primaryText,
  }) {
    final l10n = AppLocalizations.of(context);
    final unitProfit = sellingPrice - cogs;
    final remaining = widget.targetRemaining;

    // Harga jual ≤ HPP: berapa pun unit terjual, produk ini tidak menambah laba
    // sehingga target tidak akan pernah tertutup olehnya.
    if (widget.hasProfitTarget && hasRecipe && cogs > 0 && unitProfit <= 0) {
      return _TargetWarningBadge(isDark: isDark);
    }

    final units = hasRecipe && cogs > 0 && unitProfit > 0 && remaining > 0
        ? (remaining / unitProfit).ceil()
        : null;

    if (units == null) {
      return Text('-', style: TextStyle(fontSize: 13, color: secondaryText));
    }

    final profitText = CurrencyUtils.formatRupiah(unitProfit);
    return Tooltip(
      message:
          l10n?.targetUnitsTooltip(profitText) ??
          'Perkiraan unit untuk menutup sisa target keuntungan bulan ini '
              '(laba $profitText/unit)',
      child: Text(
        l10n?.approxUnits('$units') ?? '≈ $units unit',
        key: const Key('product-target-units'),
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: primaryText,
          fontFeatures: _tabularFigures,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildMarginCell({
    required bool hasRecipe,
    required double cogs,
    required double profit,
    required double sellingPrice,
    required bool isDark,
    required Color secondaryText,
  }) {
    final l10n = AppLocalizations.of(context);
    if (!hasRecipe || cogs <= 0 || sellingPrice <= 0) {
      return Text('-', style: TextStyle(fontSize: 13, color: secondaryText));
    }

    // Gross margin: share of the selling price that stays as profit.
    final grossMarginPct = (profit / sellingPrice) * 100;
    final isLowCogsWarning = cogs <= 10;
    final pctLabel = '${grossMarginPct.toStringAsFixed(1)}%';

    final isPositive = profit >= 0;
    final colors = context.appColors;
    final pillBg = isLowCogsWarning
        ? colors.warningSurface
        : isPositive
        ? colors.successSurface
        : colors.dangerSurface;
    final pillFg = isLowCogsWarning
        ? colors.warning
        : isPositive
        ? colors.success
        : colors.danger;

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLowCogsWarning) ...[
            Icon(Icons.warning_amber_rounded, size: 12, color: pillFg),
            const SizedBox(width: 3),
          ],
          Text(
            pctLabel,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: pillFg,
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );

    final labelStyle = TextStyle(fontSize: 12, color: secondaryText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n?.profitShort ?? 'Laba', style: labelStyle),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                '${isPositive ? '+' : ''}${CurrencyUtils.formatRupiah(profit)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isPositive
                      ? context.appColors.success
                      : context.appColors.danger,
                  fontFeatures: _tabularFigures,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n?.margin ?? 'Margin', style: labelStyle),
            const SizedBox(width: 4),
            isLowCogsWarning
                ? Tooltip(
                    message: l10n?.cogsTooLowTooltip ?? 'HPP terlalu rendah',
                    child: pill,
                  )
                : pill,
          ],
        ),
      ],
    );
  }

  Widget _buildExpandedBreakdown({
    required Product product,
    required double cogs,
    required bool isDark,
    required Color borderColor,
  }) {
    final l10n = AppLocalizations.of(context);
    final bgColor = Theme.of(context).colorScheme.surfaceContainerLow;
    final secondaryText = context.appColors.muted;
    final unitProfit = product.sellingPrice - cogs;
    final hasMargin = cogs > 0 && product.sellingPrice > 0;
    final marginPercent = hasMargin
        ? (unitProfit / product.sellingPrice) * 100
        : 0.0;
    final unitsForTarget =
        hasMargin && unitProfit > 0 && widget.targetRemaining > 0
        ? (widget.targetRemaining / unitProfit).ceil()
        : null;

    return Container(
      key: Key('product-expanded-${product.id}'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: product.components.isEmpty
          ? Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: context.appColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n?.productNoRecipeBody ??
                        'Produk ini belum memiliki komponen resep.',
                    style: TextStyle(fontSize: 12.5, color: secondaryText),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => widget.onEdit(product),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n?.setRecipeAction ?? '+ Atur Resep'),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.recipeComponentsTitle(
                            '${product.components.length}',
                          ) ??
                          'Komponen Resep (${product.components.length})',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.onSurface,
                      ),
                    ),
                    Text(
                      l10n?.totalCogsAmount(CurrencyUtils.formatRupiah(cogs)) ??
                          'Total HPP: ${CurrencyUtils.formatRupiah(cogs)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.appColors.muted,
                        fontFeatures: _tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Ringkasan kontribusi produk ini terhadap keuntungan.
                Wrap(
                  key: const Key('product-contribution-summary'),
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text(
                      l10n?.profitPerUnit(
                            '${unitProfit >= 0 ? '+' : ''}'
                            '${CurrencyUtils.formatRupiah(unitProfit)}',
                          ) ??
                          'Laba/unit: ${unitProfit >= 0 ? '+' : ''}'
                              '${CurrencyUtils.formatRupiah(unitProfit)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: unitProfit >= 0
                            ? context.appColors.success
                            : context.appColors.danger,
                        fontFeatures: _tabularFigures,
                      ),
                    ),
                    if (hasMargin)
                      Text(
                        l10n?.marginPercentLabel(
                              marginPercent.toStringAsFixed(1),
                            ) ??
                            'Margin: ${marginPercent.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                    if (unitsForTarget != null)
                      Text(
                        l10n?.approxUnitsForTarget('$unitsForTarget') ??
                            '≈ $unitsForTarget unit untuk target',
                        style: TextStyle(fontSize: 12, color: secondaryText),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ...product.components.map((component) {
                  final invItem =
                      widget.inventoryById[component.inventoryItemId];
                  final double componentCost;
                  if (invItem != null) {
                    final factor = UnitConverter.getConversionFactor(
                      invItem.unit,
                      component.unit,
                    );
                    componentCost =
                        (component.quantityNeeded / factor) *
                        invItem.costPerUnit;
                  } else {
                    componentCost = 0.0;
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            invItem?.name ??
                                (l10n?.ingredientNotFound ??
                                    'Bahan tidak ditemukan'),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: context.appColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            '${CurrencyUtils.formatQuantity(component.quantityNeeded)} ${component.unit}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            invItem != null
                                ? CurrencyUtils.formatRupiah(componentCost)
                                : '-',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: context.appColors.onSurface,
                              fontFeatures: _tabularFigures,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

/// Penanda produk yang marginnya tidak bisa menyumbang ke target keuntungan.
class _TargetWarningBadge extends StatelessWidget {
  final bool isDark;

  const _TargetWarningBadge({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final bg = colors.warningSurface;
    final fg = colors.warning;

    return Tooltip(
      message:
          l10n?.targetNotReachableTooltip ??
          'Harga jual sama atau lebih rendah dari HPP, jadi produk ini tidak '
              'menambah laba untuk target keuntungan.',
      child: Container(
        key: const Key('product-target-warning'),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 12, color: fg),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                l10n?.targetNotReachableBadge ?? 'Tak capai target',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingRecipeBadge extends StatelessWidget {
  final bool isDark;

  const _MissingRecipeBadge({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final bg = colors.warningSurface;
    final border = colors.warning;
    final fg = colors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        l10n?.noRecipeBadge ?? 'Belum ada resep',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _RowActionIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _RowActionIcon({
    super.key,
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
