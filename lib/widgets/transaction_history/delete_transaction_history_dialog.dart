import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../themes/app_colors.dart';

/// Shows the destructive confirmation required before removing stock history.
/// Returns `true` only when the user explicitly confirms.
Future<bool> showDeleteTransactionHistoryDialog(
  BuildContext context,
  int entryCount,
) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) =>
        DeleteTransactionHistoryDialog(entryCount: entryCount),
  );
  return result ?? false;
}

class DeleteTransactionHistoryDialog extends StatelessWidget {
  final int entryCount;

  const DeleteTransactionHistoryDialog({super.key, required this.entryCount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final destructive = context.appColors.danger;
    final destructiveBorder = destructive.withValues(alpha: 0.4);

    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: destructive, size: 32),
      title: Text(l10n?.deleteHistoryTitle ?? 'Konfirmasi Hapus Riwayat'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(
          l10n?.deleteHistoryBody(entryCount.toString()) ??
              'Hapus $entryCount entri riwayat? Tindakan ini tidak dapat '
                  'dibatalkan dan tidak mengubah stok saat ini.',
          style: TextStyle(
            fontSize: 14,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-delete-history'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        OutlinedButton.icon(
          key: const Key('confirm-delete-history'),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.delete_outline, size: 16),
          label: Text(l10n?.delete ?? 'Hapus'),
          style: OutlinedButton.styleFrom(
            foregroundColor: destructive,
            side: BorderSide(color: destructiveBorder),
          ),
        ),
      ],
    );
  }
}
