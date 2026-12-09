import 'package:flutter/material.dart';
import '../../models/inventory_item.dart';
import '../../models/product.dart';
import '../../themes/app_theme.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../utils/unit_converter.dart';
import '../inventory/inventory_status_badge.dart';

/// Structured, expandable desktop table for products with recipe breakdown,
/// missing-recipe action cues, and sanitized margin formatting.
class ProductTableView extends StatefulWidget {
  final List<Product> products;
  final Map<String, InventoryItem> inventoryById;
  final double Function(Product product) calculateCogs;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onArchive;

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
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.grey.shade200;
    final surfaceColor = isDark ? const Color(0xFF152725) : Colors.white;
    final headerBg = isDark ? const Color(0xFF1D3330) : const Color(0xFFF8FAFC);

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
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth < ProductTableView._minTableWidth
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
          Expanded(flex: 22, child: Text('Nama Produk', style: headerStyle)),
          Expanded(flex: 11, child: Text('Kategori', style: headerStyle)),
          Expanded(
            flex: 15,
            child: Text('Harga Modal (HPP)', style: headerStyle),
          ),
          Expanded(flex: 12, child: Text('Harga Jual', style: headerStyle)),
          Expanded(
            flex: 18,
            child: Text('Margin Keuntungan', style: headerStyle),
          ),
          Expanded(
            flex: 12,
            child: Text('Unit ke Target', style: headerStyle),
          ),
          Expanded(flex: 13, child: Text('Komponen', style: headerStyle)),
          SizedBox(
            width: 124,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('Aksi', style: headerStyle),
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
    final isExpanded = _expandedProductIds.contains(product.id);
    final hasRecipe = product.components.isNotEmpty;
    final cogs = hasRecipe ? widget.calculateCogs(product) : 0.0;
    final profit = product.sellingPrice - cogs;
    final primaryText = isDark ? Colors.white : Colors.grey[900]!;
    final secondaryText = isDark ? Colors.white70 : Colors.grey[600]!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          key: Key('product-row-${product.id}'),
          onTap: () => _toggleExpanded(product.id),
          hoverColor: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.grey.withValues(alpha: 0.05),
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
                              fontSize: 11.5,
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
                              ? Colors.white.withValues(alpha: 0.09)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          inventoryCategoryLabel(product.category),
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
                        color: isDark
                            ? const Color(0xFF6EE7B7)
                            : InventoryTheme.primaryGreenDark,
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
                                  '+ Atur Resep',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? const Color(0xFF6EE7B7)
                                        : InventoryTheme.primaryGreenDark,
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
                        tooltip: isExpanded ? 'Tutup rincian' : 'Lihat resep',
                        color: secondaryText,
                        onPressed: () => _toggleExpanded(product.id),
                      ),
                      const SizedBox(width: 2),
                      _RowActionIcon(
                        icon: AppIcons.edit,
                        tooltip: 'Edit',
                        color: isDark
                            ? Colors.lightBlue[300]!
                            : Colors.blue[700]!,
                        onPressed: () => widget.onEdit(product),
                      ),
                      const SizedBox(width: 2),
                      _RowActionIcon(
                        icon: Icons.archive_outlined,
                        tooltip: 'Arsipkan',
                        color: isDark ? Colors.amber[300]! : Colors.orange[700]!,
                        onPressed: () => widget.onArchive(product),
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

    return Tooltip(
      message:
          'Perkiraan unit untuk menutup sisa target keuntungan bulan ini '
          '(laba ${CurrencyUtils.formatRupiah(unitProfit)}/unit)',
      child: Text(
        '≈ $units unit',
        key: const Key('product-target-units'),
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: primaryText,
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
    required bool isDark,
    required Color secondaryText,
  }) {
    if (!hasRecipe || cogs <= 0) {
      return Text(
        '-',
        style: TextStyle(fontSize: 13, color: secondaryText),
      );
    }

    final rawPct = (profit / cogs) * 100;
    final isLowCogsWarning = cogs <= 10 || rawPct > 999;
    final String pctLabel;
    if (isLowCogsWarning) {
      pctLabel = '>999%';
    } else if (rawPct < -999) {
      pctLabel = '<-999%';
    } else {
      pctLabel = '${rawPct >= 0 ? '+' : ''}${rawPct.toStringAsFixed(1)}%';
    }

    final isPositive = profit >= 0;
    final pillBg = isLowCogsWarning
        ? (isDark ? const Color(0x33F59E0B) : const Color(0xFFFEF3C7))
        : isPositive
        ? (isDark ? const Color(0x2E10B981) : Colors.green[50]!)
        : (isDark ? const Color(0x33EF4444) : Colors.red[50]!);
    final pillFg = isLowCogsWarning
        ? (isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E))
        : isPositive
        ? (isDark ? const Color(0xFFA7F3D0) : Colors.green[700]!)
        : (isDark ? const Color(0xFFFCA5A5) : Colors.red[700]!);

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
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: pillFg,
            ),
          ),
        ],
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            '${isPositive ? '+' : ''}${CurrencyUtils.formatRupiah(profit)}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isPositive
                  ? (isDark ? const Color(0xFF6EE7B7) : Colors.green[700]!)
                  : (isDark ? const Color(0xFFFCA5A5) : Colors.red[700]!),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        isLowCogsWarning
            ? Tooltip(message: 'HPP terlalu rendah', child: pill)
            : pill,
      ],
    );
  }

  Widget _buildExpandedBreakdown({
    required Product product,
    required double cogs,
    required bool isDark,
    required Color borderColor,
  }) {
    final bgColor = isDark
        ? Colors.white.withValues(alpha: 0.03)
        : const Color(0xFFF8FAFC);
    final secondaryText = isDark ? Colors.white70 : Colors.grey[600]!;
    final unitProfit = product.sellingPrice - cogs;
    final hasMargin = cogs > 0;
    final marginPercent = hasMargin ? (unitProfit / cogs) * 100 : 0.0;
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
                  color: isDark ? const Color(0xFFFDE68A) : Colors.amber[800],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Produk ini belum memiliki komponen resep.',
                    style: TextStyle(fontSize: 12.5, color: secondaryText),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => widget.onEdit(product),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('+ Atur Resep'),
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
                      'Komponen Resep (${product.components.length})',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.grey[800],
                      ),
                    ),
                    Text(
                      'Total HPP: ${CurrencyUtils.formatRupiah(cogs)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.grey[700],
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
                      'Laba/unit: ${unitProfit >= 0 ? '+' : ''}'
                      '${CurrencyUtils.formatRupiah(unitProfit)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: unitProfit >= 0
                            ? (isDark
                                  ? const Color(0xFF6EE7B7)
                                  : Colors.green[700]!)
                            : (isDark
                                  ? const Color(0xFFFCA5A5)
                                  : Colors.red[700]!),
                      ),
                    ),
                    if (hasMargin)
                      Text(
                        'Margin: ${marginPercent >= 0 ? '+' : ''}'
                        '${marginPercent.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 12, color: secondaryText),
                      ),
                    if (unitsForTarget != null)
                      Text(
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
                            invItem?.name ?? 'Bahan tidak ditemukan',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isDark ? Colors.white : Colors.grey[850],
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
                              color: isDark ? Colors.white : Colors.grey[850],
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
    final bg = isDark ? const Color(0x33F59E0B) : const Color(0xFFFEF3C7);
    final fg = isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);

    return Tooltip(
      message:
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
                'Tak capai target',
                style: TextStyle(
                  fontSize: 11,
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
    final bg = isDark ? const Color(0x33F59E0B) : const Color(0xFFFEF3C7);
    final border = isDark ? const Color(0xFFD97706) : const Color(0xFFF59E0B);
    final fg = isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        'Belum ada resep',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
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
