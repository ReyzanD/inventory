import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';
import '../utils/app_icons.dart';

class InventoryItemCard extends StatelessWidget {
  final String name;
  final String description;
  final double quantity;
  final String unit;
  final double costPerUnit;
  final double? sellingPricePerUnit;
  final String category;
  final DateTime dateAdded;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onAddStock;
  final VoidCallback? onCardTap;
  final VoidCallback? onLowStockTap;
  final double lowStockThreshold;

  const InventoryItemCard({
    super.key,
    required this.name,
    required this.description,
    required this.quantity,
    required this.unit,
    required this.costPerUnit,
    required this.sellingPricePerUnit,
    required this.category,
    required this.dateAdded,
    required this.onEdit,
    required this.onDelete,
    this.onAddStock,
    this.onCardTap,
    this.onLowStockTap,
    this.lowStockThreshold = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isVerySmallScreen = constraints.maxWidth < 280;
        final isSmallScreen = constraints.maxWidth < 320;
        final isWideScreen = constraints.maxWidth > 320;
        final canShowDescription = constraints.maxHeight > 200;
        final canShowSellingPrice = constraints.maxWidth > 320;
        // Kartu pendek hanya memberi ruang satu baris deskripsi; tanpa ini
        // harga jual yang kini ikut tampil membuat kolom meluap.
        final descriptionMaxLines = constraints.maxHeight < 240 ? 1 : 3;

        // Determine if we're in a very wide screen (tablet/desktop)
        final isVeryWideScreen = constraints.maxWidth > 600;
        // Set maximum width for card to prevent excessive white space
        final maxCardWidth = isVeryWideScreen ? 500.0 : double.infinity;

        // Calculate content-based padding
        final contentPadding = _calculateOptimalPadding(
          hasDescription: description.isNotEmpty && canShowDescription,
          hasSellingPrice: sellingPricePerUnit != null && canShowSellingPrice,
          isWideScreen: isWideScreen,
          isVerySmallScreen: isVerySmallScreen,
          isSmallScreen: isSmallScreen,
        );

        Widget card = isVeryWideScreen
            ? LayoutBuilder(
                builder: (context, cardConstraints) {
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    constraints: BoxConstraints(
                      maxWidth: maxCardWidth,
                      minHeight: cardConstraints.maxHeight > 0
                          ? cardConstraints.maxHeight
                          : 0,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.grey.shade200.withValues(alpha: 0.6),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.25 : 0.04,
                          ),
                          blurRadius: 12,
                          offset: Offset(0, 3),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onCardTap,
                        child: SizedBox(
                          width: double.infinity,
                          height: cardConstraints.maxHeight > 0
                              ? cardConstraints.maxHeight
                              : null,
                          child: Padding(
                            padding: contentPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                // Top section: Name and quantity badge with low stock indicator
                                _buildTopSection(
                                  context,
                                  isWideScreen,
                                  isVerySmallScreen,
                                  isSmallScreen,
                                ),

                                // Description (only when available)
                                if (description.isNotEmpty &&
                                    canShowDescription)
                                  _buildDescriptionSection(
                                    isWideScreen,
                                    isVerySmallScreen,
                                    isSmallScreen,
                                    descriptionMaxLines,
                                  ),

                                // Category
                                _buildCategorySection(
                                  isWideScreen,
                                  isVerySmallScreen,
                                  isSmallScreen,
                                ),

                                // Price information section
                                _buildPriceSection(
                                  context,
                                  isWideScreen,
                                  canShowSellingPrice,
                                  isVerySmallScreen,
                                  isSmallScreen,
                                ),

                                // Bottom section: Date and menu
                                _buildBottomSection(
                                  context,
                                  localizations,
                                  isWideScreen,
                                  isVerySmallScreen,
                                  isSmallScreen,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              )
            : Container(
                margin: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                constraints: BoxConstraints(
                  minHeight: _calculateMinHeight(
                    hasDescription:
                        description.isNotEmpty && canShowDescription,
                    hasSellingPrice:
                        sellingPricePerUnit != null && canShowSellingPrice,
                    isWideScreen: isWideScreen,
                  ),
                  maxWidth: maxCardWidth,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.shade200.withValues(alpha: 0.6),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.25 : 0.04,
                      ),
                      blurRadius: 12,
                      offset: Offset(0, 3),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onCardTap,
                    child: Padding(
                      padding: contentPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Top section: Name and quantity badge with low stock indicator
                          _buildTopSection(
                            context,
                            isWideScreen,
                            isVerySmallScreen,
                            isSmallScreen,
                          ),

                          // Description (only when available)
                          if (description.isNotEmpty && canShowDescription)
                            _buildDescriptionSection(
                              isWideScreen,
                              isVerySmallScreen,
                              isSmallScreen,
                              descriptionMaxLines,
                            ),

                          // Category
                          _buildCategorySection(
                            isWideScreen,
                            isVerySmallScreen,
                            isSmallScreen,
                          ),

                          // Price information section
                          _buildPriceSection(
                            context,
                            isWideScreen,
                            canShowSellingPrice,
                            isVerySmallScreen,
                            isSmallScreen,
                          ),

                          // Bottom section: Date and menu
                          _buildBottomSection(
                            context,
                            localizations,
                            isWideScreen,
                            isVerySmallScreen,
                            isSmallScreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

        // Center the card horizontally on very wide screens to prevent excessive white space
        if (isVeryWideScreen) {
          return Align(alignment: Alignment.topCenter, child: card);
        }

        return card;
      },
    );
  }

  // Helper methods for content-efficient sizing
  /// Status stok singkat dalam bahasa Indonesia.
  String _stockStatus() {
    if (quantity <= 0) return 'Habis';
    if (quantity < lowStockThreshold) return 'Stok Menipis';
    return 'Aman';
  }

  /// Label kategori dalam bahasa Indonesia; nilai lain ditampilkan apa adanya.
  String _categoryLabel(String value) {
    const labels = {
      'food': 'Makanan',
      'beverage': 'Minuman',
      'beverages': 'Minuman',
      'drink': 'Minuman',
      'drinks': 'Minuman',
      'general': 'Umum',
      'electronics': 'Elektronik',
      'clothing': 'Pakaian',
      'other': 'Lainnya',
      'raw material': 'Bahan Baku',
      'bahan baku': 'Bahan Baku',
    };
    return labels[value.trim().toLowerCase()] ?? value;
  }

  EdgeInsets _calculateOptimalPadding({
    required bool hasDescription,
    required bool hasSellingPrice,
    required bool isWideScreen,
    required bool isVerySmallScreen,
    required bool isSmallScreen,
  }) {
    double paddingValue = 8.0;

    // Adjust padding based on content density and screen size
    if (isVerySmallScreen) {
      // Very small screens: minimal padding
      paddingValue = 4.0;
    } else if (isSmallScreen) {
      // Small screens: reduced padding
      if (hasDescription && hasSellingPrice) {
        paddingValue = 5.0;
      } else if (hasDescription || hasSellingPrice) {
        paddingValue = 5.0;
      } else {
        paddingValue = 4.0;
      }
    } else if (hasDescription && hasSellingPrice) {
      paddingValue = isWideScreen ? 12.0 : 6.0;
    } else if (hasDescription || hasSellingPrice) {
      paddingValue = isWideScreen ? 10.0 : 6.0;
    } else {
      paddingValue = isWideScreen ? 8.0 : 5.0;
    }

    return EdgeInsets.all(paddingValue);
  }

  double _calculateMinHeight({
    required bool hasDescription,
    required bool hasSellingPrice,
    required bool isWideScreen,
  }) {
    double baseHeight = isWideScreen ? 110.0 : 90.0;

    if (hasDescription) {
      baseHeight += isWideScreen ? 25.0 : 12.0;
    }

    if (hasSellingPrice) {
      baseHeight += isWideScreen ? 20.0 : 12.0;
    }

    return baseHeight;
  }

  Widget _buildTopSection(
    BuildContext context,
    bool isWideScreen,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: isWideScreen
                          ? 16
                          : isVerySmallScreen
                          ? 12
                          : 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.grey[850],
                      letterSpacing: -0.2,
                      height: isWideScreen ? null : 1.2,
                    ),
                    maxLines: isWideScreen
                        ? 3
                        : isVerySmallScreen
                        ? 1
                        : 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Status stok ditampilkan di chip jumlah di bawah nama.
                if (onLowStockTap != null && quantity < lowStockThreshold)
                  GestureDetector(
                    onTap: onLowStockTap,
                    child: Icon(
                      Icons.notifications_active_outlined,
                      size: isWideScreen ? 14 : 12,
                      color: Colors.orange.shade700,
                    ),
                  ),
              ],
            ),
            SizedBox(
              height: isWideScreen
                  ? 6
                  : isVerySmallScreen
                  ? 2
                  : 3,
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isWideScreen
                    ? 10
                    : isVerySmallScreen
                    ? 6
                    : 8,
                vertical: isWideScreen
                    ? 3
                    : isVerySmallScreen
                    ? 1
                    : 2,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${CurrencyUtils.formatQuantity(quantity)} $unit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isWideScreen
                          ? 12
                          : isVerySmallScreen
                          ? 9
                          : 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                      height: isWideScreen ? null : 1.1,
                    ),
                  ),
                  SizedBox(width: isWideScreen ? 6 : 4),
                  Text(
                    _stockStatus(),
                    style: TextStyle(
                      color: _stockStatus() == 'Aman'
                          ? Colors.white70
                          : const Color(0xFFFFE08A),
                      fontSize: isWideScreen
                          ? 11
                          : isVerySmallScreen
                          ? 8
                          : 9,
                      fontWeight: FontWeight.w600,
                      height: isWideScreen ? null : 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(
    bool isWideScreen,
    bool isVerySmallScreen,
    bool isSmallScreen,
    int maxLines,
  ) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: EdgeInsets.only(
            top: isWideScreen
                ? 6
                : isVerySmallScreen
                ? 2
                : 3,
            bottom: 1,
          ),
          child: Text(
            description,
            style: TextStyle(
              fontSize: isWideScreen
                  ? 11
                  : isVerySmallScreen
                  ? 8
                  : 9,
              color: isDark ? Colors.white70 : Colors.grey[600],
              height: isWideScreen ? 1.2 : 1.1,
            ),
            maxLines: isVerySmallScreen ? 1 : maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  Widget _buildCategorySection(
    bool isWideScreen,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: EdgeInsets.only(
            top: isWideScreen
                ? 4
                : isVerySmallScreen
                ? 1
                : 2,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isVerySmallScreen ? 4 : 6,
            vertical: isWideScreen
                ? 2
                : isVerySmallScreen
                ? 1
                : 1,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _categoryLabel(category),
            style: TextStyle(
              fontSize: isWideScreen
                  ? 11
                  : isVerySmallScreen
                  ? 8
                  : 9,
              color: isDark ? Colors.white70 : Colors.grey[700],
              height: isWideScreen ? null : 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }

  Widget _buildPriceSection(
    BuildContext context,
    bool isWideScreen,
    bool canShowSellingPrice,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: EdgeInsets.only(
            top: isWideScreen
                ? 6
                : isVerySmallScreen
                ? 2
                : 3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Total value (always shown)
              Text(
                CurrencyUtils.formatRupiah(quantity * costPerUnit),
                style: TextStyle(
                  fontSize: isWideScreen
                      ? 14
                      : isVerySmallScreen
                      ? 10
                      : 11,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.grey[800],
                  height: isWideScreen ? null : 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Cost per unit
              Text(
                '${CurrencyUtils.formatRupiah(costPerUnit)}/$unit',
                style: TextStyle(
                  fontSize: isWideScreen
                      ? 10
                      : isVerySmallScreen
                      ? 7
                      : 8,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                  height: isWideScreen ? null : 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Selling price and profit (only when space allows)
              if (canShowSellingPrice && sellingPricePerUnit != null) ...[
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Jual: ${CurrencyUtils.formatRupiah(sellingPricePerUnit!)}/$unit',
                      style: TextStyle(
                        fontSize: isWideScreen ? 10 : 9,
                        color: isDark
                            ? const Color(0xFF6EE7B7)
                            : Colors.green[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isWideScreen) ...[
                      SizedBox(width: 8),
                      Container(
                        key: const Key('inventory-margin-badge'),
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0x2E10B981)
                              : Colors.green[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '+${CurrencyUtils.formatRupiah(sellingPricePerUnit! - costPerUnit)}/$unit',
                          style: TextStyle(
                            fontSize: 9,
                            color: isDark
                                ? const Color(0xFFA7F3D0)
                                : Colors.green[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSection(
    BuildContext context,
    AppLocalizations? localizations,
    bool isWideScreen,
    bool isVerySmallScreen,
    bool isSmallScreen,
  ) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          margin: EdgeInsets.only(
            top: isWideScreen
                ? 6
                : isVerySmallScreen
                ? 2
                : 3,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'Ditambahkan: ${dateAdded.day}/${dateAdded.month}/${dateAdded.year}',
                  style: TextStyle(
                    fontSize: isWideScreen
                        ? 9
                        : isVerySmallScreen
                        ? 6
                        : 7,
                    color: isDark ? Colors.white60 : Colors.grey[500],
                    height: isWideScreen ? null : 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton(
                color: isDark ? Color(0xFF1A2E2B) : null,
                padding: EdgeInsets.zero,
                // `child` dipakai (bukan `icon`) supaya tombol tidak mewarisi
                // ukuran minimum 48px IconButton yang membuat kartu meluap.
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: Icon(
                    Icons.more_vert,
                    size: isWideScreen
                        ? 18
                        : isVerySmallScreen
                        ? 14
                        : 16,
                    color: isDark ? Colors.white70 : Colors.grey[600],
                  ),
                ),
                onSelected: (value) {
                  if (value == 'add_stock' && onAddStock != null) {
                    onAddStock!();
                  } else if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  if (onAddStock != null)
                    PopupMenuItem(
                      value: 'add_stock',
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.addStock,
                            size: 18,
                            color: Colors.green,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Tambah Stok',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(AppIcons.edit, size: 18, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          localizations?.edit ?? 'Edit',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(AppIcons.delete, size: 18, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          localizations?.delete ?? 'Delete',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
