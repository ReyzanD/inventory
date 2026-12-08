import 'package:flutter/material.dart';
import '../../models/inventory_transaction.dart';

/// WCAG-conscious color tokens for a transaction type badge.
class TransactionTypeColors {
  final Color background;
  final Color border;
  final Color foreground;

  const TransactionTypeColors({
    required this.background,
    required this.border,
    required this.foreground,
  });

  static TransactionTypeColors of(
    TransactionType type, {
    required bool isDark,
  }) {
    switch (type) {
      case TransactionType.addition:
        return isDark
            ? const TransactionTypeColors(
                background: Color(0x2E10B981),
                border: Color(0xFF059669),
                foreground: Color(0xFFA7F3D0),
              )
            : const TransactionTypeColors(
                background: Color(0xFFD1FAE5),
                border: Color(0xFF6EE7B7),
                foreground: Color(0xFF065F46),
              );
      case TransactionType.deduction:
        return isDark
            ? const TransactionTypeColors(
                background: Color(0x2EF87171),
                border: Color(0xFFDC2626),
                foreground: Color(0xFFFECACA),
              )
            : const TransactionTypeColors(
                background: Color(0xFFFEE2E2),
                border: Color(0xFFFCA5A5),
                foreground: Color(0xFF991B1B),
              );
      case TransactionType.transfer:
        return isDark
            ? const TransactionTypeColors(
                background: Color(0x2E3B82F6),
                border: Color(0xFF2563EB),
                foreground: Color(0xFFBFDBFE),
              )
            : const TransactionTypeColors(
                background: Color(0xFFDBEAFE),
                border: Color(0xFF93C5FD),
                foreground: Color(0xFF1E40AF),
              );
    }
  }
}

/// Color-coded badge for a stock movement type.
class TransactionTypeBadge extends StatelessWidget {
  final TransactionType type;
  final String label;

  const TransactionTypeBadge({
    super.key,
    required this.type,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = TransactionTypeColors.of(type, isDark: isDark);

    return Container(
      key: Key('transaction-type-badge-${type.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: colors.foreground,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
