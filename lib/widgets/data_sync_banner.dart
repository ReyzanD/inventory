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
    final isDark = theme.brightness == Brightness.dark;
    final warningColor = isDark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFB45309);
    final okColor = isDark ? const Color(0xFF34D399) : const Color(0xFF047857);
    final neverSynced = lastDate == null;
    final color = stale ? warningColor : okColor;
    // Satu pesan yang ditentukan oleh keadaan data, bukan dua baris yang
    // bisa saling bertentangan.
    final timestamp = lastDate == null
        ? null
        : DateFormat('dd/MM/yyyy HH:mm').format(lastDate);
    final message = neverSynced
        ? l10n.dataNeverSynced
        : stale
        ? '${l10n.dataLastSynced}: $timestamp — ${l10n.dataStaleWarning}'
        : '${l10n.dataLastSynced}: $timestamp';

    return Container(
      key: const Key('data-sync-banner'),
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              neverSynced
                  ? Icons.cloud_off_outlined
                  : (stale ? Icons.cloud_off_outlined : Icons.sync),
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              key: const Key('data-sync-banner-title'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
