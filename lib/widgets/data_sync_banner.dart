import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';

/// Menampilkan kapan data toko terakhir diimpor, dan peringatan bila data
/// sudah lebih tua dari batas jam di pengaturan.
///
/// Hanya tampil di perangkat kasir; perangkat pemilik adalah sumber data.
class DataSyncBanner extends ConsumerWidget {
  const DataSyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    if (!settings.isCashier) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final last = settings.lastDataSyncMillis;
    final lastDate = last > 0
        ? DateTime.fromMillisecondsSinceEpoch(last)
        : null;
    final age = lastDate == null ? null : DateTime.now().difference(lastDate);
    final stale =
        age == null || age.inHours >= settings.dataSyncWarningHours;

    final theme = Theme.of(context);
    final color = stale ? const Color(0xFFB45309) : const Color(0xFF047857);
    final label = lastDate == null
        ? l10n.dataNeverSynced
        : '${l10n.dataLastSynced}: '
              '${DateFormat('dd/MM/yyyy HH:mm').format(lastDate)}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            stale ? Icons.cloud_off_outlined : Icons.sync,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (stale)
                  Text(
                    l10n.dataStaleWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
