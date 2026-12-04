import 'package:flutter/material.dart';

/// Satu entri menu samping. Daftar entri ditentukan oleh pemanggil supaya
/// menu bisa berbeda untuk pemilik dan kasir.
class SideMenuItem {
  final IconData icon;
  final String title;
  final int index;

  const SideMenuItem({
    required this.icon,
    required this.title,
    required this.index,
  });
}

class SideMenuBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final bool isCollapsed;
  final List<SideMenuItem> items;

  /// Keeps the labels visible even on narrow screens. Use this when the menu
  /// is shown inside a drawer, where the screen width no longer reflects the
  /// space available to the menu itself.
  final bool forceExpanded;

  const SideMenuBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.isCollapsed = false,
    this.forceExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final collapsed = forceExpanded
        ? false
        : (isCollapsed || screenWidth < 720);

    return Container(
      width: collapsed ? 60 : 240,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: collapsed ? 12 : 16,
              vertical: 16,
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/branding/boninv_icon.png',
                    width: 28,
                    height: 28,
                  ),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'BonInv',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: items
                  .map(
                    (item) => _buildSideMenuTile(
                      context: context,
                      icon: item.icon,
                      title: item.title,
                      index: item.index,
                      currentIndex: currentIndex,
                      onTap: onTap,
                      isCollapsed: collapsed,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideMenuTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required int index,
    required int currentIndex,
    required Function(int) onTap,
    required bool isCollapsed,
  }) {
    final bool isSelected = index == currentIndex;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Use lighter green for selected state in dark theme
    final selectedColor = isDark
        ? const Color(0xFF34D399) // Emerald-400 - lighter green for dark theme
        : Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: isDark
                    ? [
                        selectedColor.withValues(alpha: 0.3),
                        selectedColor.withValues(alpha: 0.15),
                      ]
                    : [
                        selectedColor.withValues(alpha: 0.2),
                        selectedColor.withValues(alpha: 0.1),
                      ],
              )
            : null,
        color: isSelected ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(
                color: isDark
                    ? selectedColor.withValues(alpha: 0.6)
                    : selectedColor.withValues(alpha: 0.3),
                width: 1.5,
              )
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? selectedColor.withValues(alpha: isDark ? 0.3 : 0.2)
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.1)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? selectedColor
                        : Theme.of(context).textTheme.bodyMedium?.color,
                    size: 20,
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 14,
                        color: isSelected
                            ? selectedColor
                            : Theme.of(context).textTheme.bodyMedium?.color,
                        letterSpacing: 0.2,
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
  }
}
