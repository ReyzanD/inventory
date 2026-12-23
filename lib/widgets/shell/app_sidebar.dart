import 'package:flutter/material.dart';

import '../../themes/app_theme.dart';
import 'shell_models.dart';
import '../../themes/app_colors.dart';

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

  /// Opens the update checker. Null hides the check button (platforms
  /// without the in-app updater).
  final VoidCallback? onCheckUpdate;

  static const double expandedWidth = 240;
  static const double collapsedWidth = 76;

  const AppSidebar({
    super.key,
    required this.groups,
    required this.selectedIndex,
    required this.onSelect,
    required this.collapsed,
    required this.onToggleCollapsed,
    this.appVersion = '',
    this.onCheckUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark
        ? InventoryTheme.darkRail
        : InventoryTheme.sidebarLight;

    var index = 0;

    return AnimatedContainer(
      key: const Key('app-sidebar'),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: collapsed ? collapsedWidth : expandedWidth,
      decoration: BoxDecoration(
        color: surface,
        border: Border(right: BorderSide(color: context.appColors.border)),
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
                  color: isDark
                      ? InventoryTheme.brandEmerald
                      : InventoryTheme.primaryGreen,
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
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: theme.brightness == Brightness.dark
              ? InventoryTheme.brandEmerald
              : const Color(0xFF047857),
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
    // A filled emerald pill makes the current destination obvious without
    // tinting the whole rail. Dark ink on emerald keeps the label legible.
    final selectedFill = isDark
        ? InventoryTheme.brandEmerald
        : const Color(0xFF047857);
    final selectedForeground = isDark ? const Color(0xFF04231A) : Colors.white;
    final labelColor = selected
        ? selectedForeground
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
              : context.appColors.accent.withValues(alpha: 0.07),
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
                      ? selectedForeground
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    'v$appVersion',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: context.appColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (onCheckUpdate != null)
                  IconButton(
                    onPressed: onCheckUpdate,
                    tooltip: 'Periksa pembaruan',
                    icon: const Icon(Icons.system_update_alt),
                    iconSize: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
              ],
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
///
/// Saat gulungan berhenti, daftar dirapikan ke batas baris supaya tidak ada
/// baris menu yang terpotong di bawah header logo.
class _SidebarScrollView extends StatefulWidget {
  final List<Widget> children;

  const _SidebarScrollView({required this.children});

  @override
  State<_SidebarScrollView> createState() => _SidebarScrollViewState();
}

class _SidebarScrollViewState extends State<_SidebarScrollView> {
  static const double _listTopPadding = 2;

  final ScrollController _controller = ScrollController();
  final Map<int, GlobalKey> _entryKeys = {};
  bool _snapping = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wrapped = <Widget>[];
    for (var i = 0; i < widget.children.length; i++) {
      wrapped.add(
        KeyedSubtree(
          key: _entryKeys.putIfAbsent(i, GlobalKey.new),
          child: widget.children[i],
        ),
      );
    }

    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        _snapTopEdge();
        return false;
      },
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        thickness: 6,
        radius: const Radius.circular(8),
        child: ListView(
          controller: _controller,
          padding: const EdgeInsets.fromLTRB(12, _listTopPadding, 12, 8),
          children: wrapped,
        ),
      ),
    );
  }

  /// After a scroll stops, line the list up on a row edge so no menu row is
  /// left cut off right under the brand header.
  void _snapTopEdge() {
    if (_snapping || !mounted || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.pixels <= 0.5) return;
    final viewport = context.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.hasSize) return;

    for (var i = 0; i < widget.children.length; i++) {
      final entry = _entryKeys[i]?.currentContext?.findRenderObject();
      if (entry is! RenderBox || !entry.hasSize) continue;
      final top = entry.localToGlobal(Offset.zero, ancestor: viewport).dy;
      final bottom = top + entry.size.height;
      if (bottom <= 0.5) continue; // fully above the viewport
      if (entry.size.height < 10) continue; // spacer between groups
      if (top < _listTopPadding - 0.5) {
        final target = (position.pixels + top - _listTopPadding).clamp(
          0.0,
          position.maxScrollExtent,
        );
        if ((target - position.pixels).abs() < 0.5) return;
        _snapping = true;
        _controller
            .animateTo(
              target,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
            )
            .whenComplete(() => _snapping = false);
      }
      return;
    }
  }
}
