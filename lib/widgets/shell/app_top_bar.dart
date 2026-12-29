import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/profit_target_service.dart';
import '../../themes/app_theme.dart';
import '../../utils/currency_utils.dart';
import '../../utils/profit_target.dart';
import '../notification_badge.dart';
import '../../themes/app_colors.dart';

/// Persistent top bar of the desktop shell: global search, notifications and
/// the current store/role context.
class AppTopBar extends StatelessWidget {
  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onRoleTap;
  final String storeName;
  final String roleLabel;
  final bool isCashier;
  final int notificationCount;

  /// Progres target keuntungan periode berjalan; null = belum terbaca/tidak
  /// ada target, sehingga chip disembunyikan.
  final ProfitTargetProgress? targetProgress;

  /// Membuka dashboard keuangan saat chip target ditekan.
  final VoidCallback? onTargetTap;

  const AppTopBar({
    super.key,
    required this.onSearch,
    required this.onNotifications,
    this.onToggleTheme,
    required this.storeName,
    required this.roleLabel,
    required this.isCashier,
    this.onRoleTap,
    this.notificationCount = 0,
    this.targetProgress,
    this.onTargetTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? InventoryTheme.darkRail : Colors.white;
    final muted = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context);

    return Container(
      key: const Key('app-top-bar'),
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(color: context.appColors.border)),
      ),
      child: Row(
        children: [
          // Expanded + Align: kotak cari tetap di kiri dan menyusut saat top
          // bar sempit, tanpa sisa ruang yang mendorong tombol kanan menjauh
          // dari tepi kanan.
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildSearch(context),
            ),
          ),
          if (targetProgress != null && targetProgress!.hasTarget) ...[
            _buildTargetChip(context),
            const SizedBox(width: 8),
          ],
          Tooltip(
            message: isDark
                ? (l10n?.toggleThemeToLight ?? 'Mode terang')
                : (l10n?.toggleThemeToDark ?? 'Mode gelap'),
            child: IconButton(
              key: const Key('top-bar-theme-toggle'),
              onPressed: onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 20,
              ),
              color: muted,
            ),
          ),
          // Notifikasi stok adalah fitur pemilik; di mode kasir tombol dan
          // badge-nya disembunyikan agar tidak menyesatkan.
          if (!isCashier)
            Tooltip(
              message: l10n?.notifications ?? 'Notifikasi',
              child: IconButton(
                onPressed: onNotifications,
                icon: NotificationBadge(
                  count: notificationCount,
                  child: const Icon(Icons.notifications_none, size: 21),
                ),
                color: muted,
              ),
            ),
          const SizedBox(width: 4),
          Container(
            width: 1,
            height: 24,
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 14),
          _buildStoreBlock(context),
        ],
      ),
    );
  }

  /// Ringkasan progres target keuntungan agar terlihat dari layar mana pun.
  Widget _buildTargetChip(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = targetProgress!;
    final ratio = (progress.profit / progress.target).clamp(0.0, 1.0);
    final reached = progress.profit >= progress.target;
    final accent = context.appColors.accent;

    final l10n = AppLocalizations.of(context);
    final periodLabel = profitTargetRangeLabel(progress.period);
    final profitText = CurrencyUtils.formatRupiah(progress.profit);
    final targetText = CurrencyUtils.formatRupiah(progress.target);
    final details = l10n != null
        ? l10n.topBarTargetTooltip(periodLabel, profitText, targetText)
        : 'Target keuntungan $periodLabel: $profitText dari $targetText';
    final actionHint = l10n?.topBarTargetTooltipAction ?? 'Klik untuk rincian';

    return Tooltip(
      message: onTargetTap == null ? details : '$details\n$actionHint',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTargetTap,
          mouseCursor: onTargetTap == null
              ? MouseCursor.defer
              : SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            key: const Key('top-bar-target-chip'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  reached ? Icons.emoji_events : Icons.flag_outlined,
                  size: 14,
                  color: accent,
                ),
                const SizedBox(width: 5),
                Text(
                  '${(ratio * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 44,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 4,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearch(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fill = isDark
        ? InventoryTheme.darkSurface
        : context.appColors.accent.withValues(alpha: 0.055);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onSearch,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n?.globalSearchHint ?? 'Cari menu, bahan, atau produk…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                  child: Text(
                    'Ctrl K',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoreBlock(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isCashier
        ? (isDark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB))
        : context.appColors.accent;

    final block = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                storeName.isEmpty
                    ? (l10n?.storeUnnamed ?? 'Toko belum diberi nama')
                    : storeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: storeName.isEmpty
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    roleLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accent,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            isCashier ? Icons.point_of_sale : Icons.storefront,
            size: 18,
            color: accent,
          ),
        ),
      ],
    );

    if (onRoleTap == null) return block;
    return Tooltip(
      message:
          l10n?.topBarOpenStoreSettingsTooltip ?? 'Buka pengaturan toko & peran',
      child: InkWell(
        onTap: onRoleTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: block,
        ),
      ),
    );
  }
}
