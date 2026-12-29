import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../themes/app_theme.dart';

/// Destination shown inside the desktop sidebar.
class ShellDestination {
  final IconData icon;
  final String label;
  final String? description;
  final Widget screen;

  const ShellDestination({
    required this.icon,
    required this.label,
    required this.screen,
    this.description,
  });
}

/// A labelled group of destinations ("Operasional", "Keuangan", ...).
class ShellNavGroup {
  final String label;
  final List<ShellDestination> items;

  const ShellNavGroup({required this.label, required this.items});
}

/// Consistent page header used by every screen that lives inside the shell.
///
/// It replaces the per-screen [AppBar], so all screens share one title style,
/// one description line and one action row. Implemented as a
/// [PreferredSizeWidget] so it can simply be passed as `Scaffold.appBar`,
/// which keeps it fixed while the body scrolls.
class PageHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  /// Tampilkan tombol kembali walau layar dibuka tanpa riwayat navigasi
  /// (mis. dijepret sebagai layar utama). Dipakai layar detail agar tombol
  /// kembali selalu tersedia di posisi yang sama.
  final bool forceBackButton;

  /// Jumlah baris untuk subtitle. Default satu baris; layar dengan toolbar
  /// padat dapat memakai dua baris agar subtitle tidak terpotong.
  final int subtitleMaxLines;

  static const double _paddingTop = 16;
  static const double _paddingBottom = 12;
  static const double _titleHeight = 30;
  static const double _subtitleHeight = 18;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.forceBackButton = false,
    this.subtitleMaxLines = 1,
  });

  bool get _hasSubtitle => subtitle != null && subtitle!.trim().isNotEmpty;

  @override
  Size get preferredSize => Size.fromHeight(
    _paddingTop +
        _paddingBottom +
        _titleHeight +
        (_hasSubtitle ? _subtitleHeight * subtitleMaxLines : 0),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? InventoryTheme.darkBackground : Colors.white;

    final showBack = Navigator.of(context).canPop() || forceBackButton;

    return Material(
      color: surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          showBack ? 12 : 24,
          _paddingTop,
          24,
          _paddingBottom,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showBack) ...[
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 20),
                tooltip:
                    AppLocalizations.of(context)?.backButtonTooltip ??
                    'Kembali',
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (_hasSubtitle) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      maxLines: subtitleMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final action in actions) ...[
                    action,
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
