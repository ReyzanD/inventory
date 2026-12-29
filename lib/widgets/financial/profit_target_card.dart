import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';

/// Progres laba bersih periode berjalan terhadap target dari Pengaturan.
///
/// [target] 0 berarti target belum diatur; kartu menampilkan petunjuk singkat
/// alih-alih progres kosong.
class ProfitTargetCard extends StatelessWidget {
  final double target;
  final double achieved;

  /// Unit yang sudah terjual pada periode target, dipakai menaksir sisa unit
  /// yang perlu dijual. 0 berarti belum ada penjualan pada periode ini.
  final int soldUnits;
  final String periodLabel;

  /// Membuka bagian Target Keuntungan di Pengaturan.
  final VoidCallback? onConfigureTarget;

  const ProfitTargetCard({
    super.key,
    required this.target,
    required this.achieved,
    required this.periodLabel,
    this.soldUnits = 0,
    this.onConfigureTarget,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final hasTarget = target > 0;
    final reached = hasTarget && achieved >= target;
    final ratio = hasTarget ? (achieved / target).clamp(0.0, 1.0) : 0.0;
    final accent = reached
        ? (isDark ? const Color(0xFF6EE7B7) : theme.colorScheme.primary)
        : (isDark ? const Color(0xFF34D399) : theme.colorScheme.primary);
    final percentLabel = hasTarget
        ? '${(achieved / target * 100).clamp(0, 999).toStringAsFixed(0)}%'
        : '';

    if (!hasTarget) {
      // Keadaan kosong dibuat satu baris ramping agar tidak memakan tinggi
      // kartu saat target belum diatur.
      return Container(
        key: const Key('profit-target-card'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          key: const Key('profit-target-empty-state'),
          children: [
            Icon(Icons.flag_outlined, size: 18, color: accent),
            const SizedBox(width: 8),
            Text(
              l10n?.profitTarget ?? 'Target Keuntungan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n?.noProfitTarget ?? 'Belum ada target keuntungan.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ),
            if (periodLabel.isNotEmpty) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  periodLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ),
            ],
            if (onConfigureTarget != null) ...[
              const SizedBox(width: 4),
              TextButton(
                key: const Key('profit-target-configure'),
                onPressed: onConfigureTarget,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Text(l10n?.setTarget ?? 'Atur Target →'),
              ),
            ],
          ],
        ),
      );
    }

    // Rata-rata laba bersih per unit yang terjual pada periode ini. Dipakai
    // untuk menjawab "berapa produk lagi yang harus dijual?".
    final avgProfitPerUnit = soldUnits > 0 && achieved > 0
        ? achieved / soldUnits
        : 0.0;
    final remaining = target - achieved;
    final unitsNeeded = !reached && remaining > 0 && avgProfitPerUnit > 0
        ? (remaining / avgProfitPerUnit).ceil()
        : null;

    return Container(
      key: const Key('profit-target-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_outlined, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(
                l10n?.profitTarget ?? 'Target Keuntungan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                periodLabel,
                style: TextStyle(
                  fontSize: 13,
                  color: muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    CurrencyUtils.formatRupiah(achieved),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: accent,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(
                  ' / ${CurrencyUtils.formatRupiah(target)}',
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const Spacer(),
                Text(
                  percentLabel,
                  key: const Key('profit-target-percent'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                key: const Key('profit-target-progress'),
                value: ratio,
                minHeight: 10,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: accent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reached
                  ? (l10n?.targetReached ??
                        'Target tercapai — laba periode ini sudah melewati target.')
                  : (l10n?.targetRemaining(
                          CurrencyUtils.formatRupiah(remaining),
                        ) ??
                        'Kurang ${CurrencyUtils.formatRupiah(remaining)} lagi '
                            'untuk mencapai target.'),
              style: TextStyle(fontSize: 13, color: muted),
            ),
            if (unitsNeeded != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n?.targetEstimatedUnits(
                      CurrencyUtils.formatRupiah(avgProfitPerUnit),
                      unitsNeeded.toString(),
                    ) ??
                    'Perkiraan ≈ $unitsNeeded unit lagi perlu terjual '
                        '(rata-rata laba '
                        '${CurrencyUtils.formatRupiah(avgProfitPerUnit)}/unit periode ini).',
                key: const Key('profit-target-units'),
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
