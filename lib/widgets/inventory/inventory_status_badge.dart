import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';
import '../../utils/unit_format.dart';

/// Unified stock status levels for inventory items.
enum InventoryStockStatus {
  /// Stock is healthy (`quantity >= lowStockThreshold` and `> 0`).
  normal,

  /// Stock is low (`0 < quantity < lowStockThreshold`).
  low,

  /// Stock is depleted (`quantity <= 0`).
  outOfStock,
}

/// Resolves the [InventoryStockStatus] from [quantity] and [lowStockThreshold].
InventoryStockStatus resolveInventoryStockStatus(
  double quantity,
  double lowStockThreshold,
) {
  if (quantity <= 0) return InventoryStockStatus.outOfStock;
  if (quantity < lowStockThreshold) return InventoryStockStatus.low;
  return InventoryStockStatus.normal;
}

/// Returns the Bahasa Indonesia display label for a stock [status].
String inventoryStockStatusLabel(
  InventoryStockStatus status, [
  AppLocalizations? l10n,
]) {
  switch (status) {
    case InventoryStockStatus.normal:
      return l10n?.statusSafe ?? 'Aman';
    case InventoryStockStatus.low:
      return l10n?.statusLowStock ?? 'Stok Menipis';
    case InventoryStockStatus.outOfStock:
      return l10n?.statusOutOfStock ?? 'Habis';
  }
}

/// Maps common English/Indonesian category names to display labels.
String inventoryCategoryLabel(String value, [AppLocalizations? l10n]) {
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
  final trimmed = value.trim();
  final normalized = trimmed.toLowerCase();
  if (l10n != null) {
    switch (normalized) {
      case 'food':
        return l10n.categoryFood;
      case 'beverage':
      case 'beverages':
      case 'drink':
      case 'drinks':
        return l10n.categoryBeverage;
      case 'general':
        return l10n.categoryGeneral;
      case 'electronics':
        return l10n.categoryElectronics;
      case 'clothing':
        return l10n.categoryClothing;
      case 'other':
        return l10n.categoryOther;
      case 'raw material':
      case 'bahan baku':
        return l10n.categoryRawMaterial;
    }
  }
  if (trimmed.isEmpty) return l10n?.categoryGeneral ?? 'Umum';
  return labels[normalized] ?? trimmed;
}

/// Formats a [DateTime] as a readable Indonesian date, e.g. `23 Nov 2026`.
String formatInventoryDate(DateTime date) {
  const monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final month = monthNames[date.month - 1];
  return '${date.day} $month ${date.year}';
}

/// Color tokens for [InventoryStatusBadge], tuned for WCAG AA contrast.
class InventoryStatusColors {
  final Color background;
  final Color border;
  final Color foreground;

  const InventoryStatusColors({
    required this.background,
    required this.border,
    required this.foreground,
  });

  static InventoryStatusColors of(
    InventoryStockStatus status, {
    required bool isDark,
  }) {
    switch (status) {
      case InventoryStockStatus.normal:
        return isDark
            ? const InventoryStatusColors(
                background: Color(0x2E10B981),
                border: Color(0xFF059669),
                foreground: Color(0xFFA7F3D0),
              )
            : const InventoryStatusColors(
                background: Color(0xFFD1FAE5),
                border: Color(0xFF6EE7B7),
                foreground: Color(0xFF065F46),
              );
      case InventoryStockStatus.low:
        return isDark
            ? const InventoryStatusColors(
                background: Color(0x33F59E0B),
                border: Color(0xFFD97706),
                foreground: Color(0xFFFDE68A),
              )
            : const InventoryStatusColors(
                background: Color(0xFFFEF3C7),
                border: Color(0xFFF59E0B),
                foreground: Color(0xFF92400E),
              );
      case InventoryStockStatus.outOfStock:
        return isDark
            ? const InventoryStatusColors(
                background: Color(0xFF374151),
                border: Color(0xFF4B5563),
                foreground: Color(0xFFD1D5DB),
              )
            : const InventoryStatusColors(
                background: Color(0xFFE5E7EB),
                border: Color(0xFFD1D5DB),
                foreground: Color(0xFF374151),
              );
    }
  }
}

/// Unified stock quantity + status pill shared by Table View and Grid View.
class InventoryStatusBadge extends StatelessWidget {
  final double quantity;
  final String unit;
  final double lowStockThreshold;
  final double fontSize;
  final double statusFontSize;
  final EdgeInsetsGeometry padding;

  const InventoryStatusBadge({
    super.key,
    required this.quantity,
    required this.unit,
    this.lowStockThreshold = 5.0,
    this.fontSize = 12,
    this.statusFontSize = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = resolveInventoryStockStatus(quantity, lowStockThreshold);
    final colors = InventoryStatusColors.of(status, isDark: isDark);
    final label = inventoryStockStatusLabel(
      status,
      AppLocalizations.of(context),
    );

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${CurrencyUtils.formatQuantity(quantity)} ${formatUnitLabel(unit)}',
            style: TextStyle(
              color: colors.foreground,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
              height: 1.15,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            softWrap: false,
          ),
          const SizedBox(width: 5),
          Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              color: colors.foreground.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: colors.foreground,
                fontSize: statusFontSize,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
