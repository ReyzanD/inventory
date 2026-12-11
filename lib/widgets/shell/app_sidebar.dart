import 'package:flutter/material.dart';

import '../../themes/app_theme.dart';
import 'shell_models.dart';

/// Grouped, collapsible left rail for the desktop shell.
///
/// Compared to the previous flat menu, items are grouped into labelled
/// sections, the rail scrolls (so nothing falls off a 768px-tall laptop
/// screen), collapses to icons with tooltips, and ends with a persistent
/// footer holding the collapse toggle.
class AppSidebar extends StatelessWidget {
  final List<ShellNavGroup> groups;

  /// Flat index of the selected destination across all groups.
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final VoidCallback onToggleCollapsed;

  /// Build version shown in the footer (e.g. `1.2.0`), empty while unknown.
  final String appVersion;

  static const double expandedWidth = 248;
  static const double collapsedWidth = 76;

  const AppSidebar({
    super.key,
    required this.groups,
    required this.selectedIndex,
    required this.onSelect,
    required this.collapsed,
    required this.onToggleCollapsed,
    this.appVersion = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark
        ? const Color(0xFF14201E)
        : InventoryTheme.sidebarLight;

    var index = 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: collapsed ? collapsedWidth : expandedWidth,
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          right: BorderSide(
            color: theme.colorScheme.primary.withValues(
              alpha: isDark ? 0.22 : 0.14,
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildBrand(context),
          Expanded(
            child: _SidebarScrollView(
              children: [
                for (final group in groups) ...[
                  _buildGroupLabel(context, group.label),
                  for (final destination in group.items)
                    _buildItem(
                      context: context,
                      destination: destination,
                      index: index++,
                      selected: index - 1 == selectedIndex,
                    ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        collapsed ? 16 : 20,
        14,
        collapsed ? 16 : 12,
        8,
      ),
      child: Row(
        mainAxisAlignment: collapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/branding/boninv_icon.png',
              width: 30,
              height: 30,
            ),
          ),
          if (!collapsed) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'BonInv',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                  color: isDark ? Colors.white : InventoryTheme.primaryGreen,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Divider(
          height: 1,
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: theme.colorScheme.primary.withValues(
            alpha: isDark ? 0.9 : 0.72,
          ),
        ),
      ),
    );
  }

  Widget _buildItem({
    required BuildContext context,
    required ShellDestination destination,
    required int index,
    required bool selected,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // A filled deep-green pill makes the current destination obvious without
    // tinting the whole rail. White content keeps the label readable.
    final selectedFill = isDark
        ? const Color(0xFF0E7A4F)
        : theme.colorScheme.primary;
    final labelColor = selected
        ? Colors.white
        : theme.colorScheme.onSurface.withValues(alpha: 0.82);

    final item = Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onSelect(index),
          borderRadius: BorderRadius.circular(10),
          hoverColor: selected
              ? Colors.white.withValues(alpha: 0.10)
              : theme.colorScheme.primary.withValues(alpha: 0.07),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 12),
            decoration: BoxDecoration(
              color: selected ? selectedFill : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: selectedFill.withValues(
                          alpha: isDark ? 0.30 : 0.20,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  destination.icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: labelColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (!collapsed) return item;
    return Tooltip(
      message: destination.label,
      waitDuration: const Duration(milliseconds: 400),
      child: item,
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        collapsed ? 8 : 12,
        8,
        collapsed ? 8 : 12,
        10,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: collapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.spaceBetween,
        children: [
          // Keep the collapse toggle pinned to the right when there is no
          // version to show yet.
          if (!collapsed && appVersion.isEmpty) const Spacer(),
          if (!collapsed && appVersion.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                'v$appVersion',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary.withValues(alpha: 0.72),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Tooltip(
            message: collapsed ? 'Perluas menu' : 'Sembunyikan menu',
            child: IconButton(
              onPressed: onToggleCollapsed,
              icon: Icon(
                collapsed
                    ? Icons.keyboard_double_arrow_right
                    : Icons.keyboard_double_arrow_left,
                size: 18,
              ),
              color: theme.colorScheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
              iconSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrollbar dan ListView berbagi satu [ScrollController] agar Scrollbar tidak
/// jatuh ke PrimaryScrollController yang tidak terpasang pada daftar ini.
class _SidebarScrollView extends StatefulWidget {
  final List<Widget> children;

  const _SidebarScrollView({required this.children});

  @override
  State<_SidebarScrollView> createState() => _SidebarScrollViewState();
}

class _SidebarScrollViewState extends State<_SidebarScrollView> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      thickness: 6,
      radius: const Radius.circular(8),
      child: ListView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        children: widget.children,
      ),
    );
  }
}
