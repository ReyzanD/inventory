import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../themes/app_colors.dart';

/// Penanda bahwa sebuah halaman laporan hanya bisa dilihat, tanpa aksi ubah.
class ReadOnlyBadge extends StatelessWidget {
  const ReadOnlyBadge({Key? key})
    : super(key: key ?? const Key('read-only-badge'));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.accentSurface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 14, color: colors.accent),
          const SizedBox(width: 6),
          Text(
            l10n?.readOnlyBadge ?? 'Hanya baca',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
