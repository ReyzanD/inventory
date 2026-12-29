import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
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

  /// Minimum animated rail width before contents switch from the icon-only
  /// layout to the expanded layout. The built-in width animation starts at
  /// [collapsedWidth], so switching contents immediately on expand would
  /// briefly squeeze labels/footer actions into the collapsed rail and
  /// overflow. Waiting until this width keeps every frame safe.
  static const double _minExpandedContentWidth = 180;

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

    return AnimatedContainer(
      key: const Key('app-sidebar'),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: collapsed ? collapsedWidth : expandedWidth,
      decoration: BoxDecoration(
        color: surface,
        border: Border(right: BorderSide(color: context.appColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // While the rail is still animating open, keep the compact layout
          // until there is room for the expanded one.
          final railCollapsed =
              collapsed || constraints.maxWidth < _minExpandedContentWidth;
          final entries = <Widget>[];
          int? selectedEntryIndex;
          var index = 0;
          for (final group in groups) {
            entries.add(_buildGroupLabel(context, group.label, railCollapsed));
            for (final destination in group.items) {
              final itemIndex = index++;
              if (itemIndex == selectedIndex) {
                selectedEntryIndex = entries.length;
              }
              entries.add(
                _buildItem(
                  context: context,
                  destination: destination,
                  index: itemIndex,
                  selected: itemIndex == selectedIndex,
                  railCollapsed: railCollapsed,
                ),
              );
            }
            entries.add(const SizedBox(height: 6));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBrand(context, railCollapsed),
              // ClipRect keeps scrolling rows inside the list viewport so
              // nothing can bleed over the pinned brand header.
              Expanded(
                child: ClipRect(
                  child: _SidebarScrollView(
                    selectedEntryIndex: selectedEntryIndex,
                    children: entries,
                  ),
                ),
              ),
              _buildFooter(context, railCollapsed),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBrand(BuildContext context, bool railCollapsed) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        railCollapsed ? 16 : 20,
        14,
        railCollapsed ? 16 : 12,
        8,
      ),
      child: Row(
        mainAxisAlignment: railCollapsed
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
          if (!railCollapsed) ...[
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

  Widget _buildGroupLabel(
    BuildContext context,
    String label,
    bool railCollapsed,
  ) {
    final theme = Theme.of(context);
    if (railCollapsed) {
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
    required bool railCollapsed,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // A filled emerald pill makes the current destination obvious without
    // tinting the whole rail. Dark ink on emerald keeps the label legible.
    final selectedFill = InventoryTheme.brandEmerald;
    final selectedForeground = const Color(0xFF04231A);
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
            padding: EdgeInsets.symmetric(horizontal: railCollapsed ? 0 : 12),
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
              mainAxisAlignment: railCollapsed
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
                if (!railCollapsed) ...[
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

    if (!railCollapsed) return item;
    return Tooltip(
      message: destination.label,
      waitDuration: const Duration(milliseconds: 400),
      child: item,
    );
  }

  Widget _buildFooter(BuildContext context, bool railCollapsed) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        railCollapsed ? 8 : 12,
        8,
        railCollapsed ? 8 : 12,
        10,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: railCollapsed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Saat menu diciutkan menjadi ikon, versi tidak tampil. Tombol
                // periksa pembaruan tetap ada di footer supaya tidak hilang.
                if (onCheckUpdate != null) _buildUpdateButton(l10n, theme, 18),
                _buildCollapseToggle(l10n, theme, railCollapsed: true),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Keep the collapse toggle pinned to the right when there is no
                // version to show yet.
                if (appVersion.isEmpty && onCheckUpdate == null)
                  const Spacer(),
                if (appVersion.isEmpty && onCheckUpdate != null)
                  _buildUpdateButton(l10n, theme, 16),
                if (appVersion.isNotEmpty)
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              'v$appVersion',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: context.appColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (onCheckUpdate != null)
                          _buildUpdateButton(l10n, theme, 16),
                      ],
                    ),
                  ),
                _buildCollapseToggle(l10n, theme, railCollapsed: false),
              ],
            ),
    );
  }

  Widget _buildUpdateButton(
    AppLocalizations? l10n,
    ThemeData theme,
    double iconSize,
  ) {
    return IconButton(
      key: const Key('sidebar-check-update-button'),
      onPressed: onCheckUpdate,
      tooltip: l10n?.updateCheckTooltip ?? 'Periksa pembaruan',
      icon: const Icon(Icons.system_update_alt),
      iconSize: iconSize,
      color: theme.colorScheme.onSurfaceVariant,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
    );
  }

  Widget _buildCollapseToggle(
    AppLocalizations? l10n,
    ThemeData theme, {
    required bool railCollapsed,
  }) {
    return Tooltip(
      message: railCollapsed
          ? (l10n?.sidebarExpandMenu ?? 'Perluas menu')
          : (l10n?.sidebarCollapseMenu ?? 'Sembunyikan menu'),
      child: IconButton(
        onPressed: onToggleCollapsed,
        icon: Icon(
          railCollapsed
              ? Icons.keyboard_double_arrow_right
              : Icons.keyboard_double_arrow_left,
          size: 18,
        ),
        color: theme.colorScheme.onSurfaceVariant,
        visualDensity: VisualDensity.compact,
        iconSize: 18,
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
  /// Index in [children] of the row for the currently selected destination.
  /// Null when no destination is selected.
  final int? selectedEntryIndex;
  final List<Widget> children;

  const _SidebarScrollView({required this.children, this.selectedEntryIndex});

  @override
  State<_SidebarScrollView> createState() => _SidebarScrollViewState();
}

class _SidebarScrollViewState extends State<_SidebarScrollView> {
  static const double _listTopPadding = 2;

  final ScrollController _controller = ScrollController();
  final Map<int, GlobalKey> _entryKeys = {};
  bool _snapping = false;

  @override
  void initState() {
    super.initState();
    // Setelah kerangka pertama selesai, posisi maksimum sudah diketahui.
    // Bangun ulang sekali agar petunjuk gulir di bagian bawah muncul.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {});
      _revealSelected(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant _SidebarScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Navigasi dari luar sidebar (pencarian, top bar, deep link) bisa memilih
    // tujuan yang berada di luar viewport. Gulirkan agar tetap terlihat.
    if (oldWidget.selectedEntryIndex != widget.selectedEntryIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _revealSelected(animate: true);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Brings the selected row into view without moving the list when it is
  /// already visible.
  void _revealSelected({required bool animate}) {
    if (!mounted || !_controller.hasClients) return;
    final selectedIndex = widget.selectedEntryIndex;
    if (selectedIndex == null) return;
    final entryBox =
        _entryKeys[selectedIndex]?.currentContext?.findRenderObject()
            as RenderBox?;
    final viewport = context.findRenderObject() as RenderBox?;
    if (entryBox == null ||
        !entryBox.hasSize ||
        viewport == null ||
        !viewport.hasSize) {
      return;
    }

    final top = entryBox.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final bottom = top + entryBox.size.height;
    final viewportHeight = viewport.size.height;
    // Jangan bergeser kalau baris sudah terlihat penuh; margin hanya dipakai
    // saat perlu menggulir agar baris tidak menempel ke tepi viewport.
    if (top >= 0 && bottom <= viewportHeight) return;

    const margin = 8.0;
    final position = _controller.position;
    final rawTarget = top < 0
        ? position.pixels + top - margin
        : position.pixels + bottom - (viewportHeight - margin);
    final target = rawTarget.clamp(0.0, position.maxScrollExtent);
    if ((target - position.pixels).abs() < 0.5) return;

    if (!animate) {
      _controller.jumpTo(target);
      return;
    }
    _snapping = true;
    _controller
        .animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() => _snapping = false);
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark
        ? InventoryTheme.darkRail
        : InventoryTheme.sidebarLight;

    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        _snapTopEdge();
        return false;
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final atBottom =
              _controller.hasClients &&
              (_controller.position.maxScrollExtent <= 0 ||
                  _controller.position.pixels >=
                      _controller.position.maxScrollExtent - 0.5);
          return Stack(
            children: [
              child!,
              // Petunjuk bahwa daftar masih bisa digulir: baris terakhir yang
              // terpotong memudar ke warna latar alih-alih terpotong tajam.
              if (!atBottom)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Container(
                      key: const Key('sidebar-scroll-fade'),
                      height: 20,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [surface.withValues(alpha: 0), surface],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        child: ClipRect(
          child: Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            thickness: 6,
            radius: const Radius.circular(8),
            // Semua baris dibangun sekaligus agar baris terpilih yang jauh
            // tetap punya konteks render untuk digulirkan ke viewport.
            child: SingleChildScrollView(
              controller: _controller,
              padding: const EdgeInsets.fromLTRB(12, _listTopPadding, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: wrapped,
              ),
            ),
          ),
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
