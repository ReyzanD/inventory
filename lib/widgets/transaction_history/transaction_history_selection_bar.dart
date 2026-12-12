import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

/// Contextual bulk-action bar that only appears while rows are selected.
class TransactionHistorySelectionBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  const TransactionHistorySelectionBar({
    super.key,
    required this.selectedCount,
    required this.onDelete,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFECACA);
    final background = isDark
        ? const Color(0xFF2A1717)
        : const Color(0xFFFFF1F2);
    final foreground = isDark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFB91C1C);

    return Container(
      key: const Key('transaction-selection-bar'),
      height: 48,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 18, color: foreground),
          const SizedBox(width: 8),
          Text(
            l10n?.selectedCount(selectedCount.toString()) ??
                '$selectedCount dipilih',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            key: const Key('transaction-bulk-delete-button'),
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 16),
            label: Text(l10n?.deleteSelected ?? 'Hapus terpilih'),
            style: OutlinedButton.styleFrom(
              foregroundColor: foreground,
              side: BorderSide(color: border),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(width: 4),
          TextButton(
            key: const Key('transaction-clear-selection'),
            onPressed: onClear,
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
        ],
      ),
    );
  }
}
