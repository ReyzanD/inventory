import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../utils/app_icons.dart';

/// Ringkasan bahan yang perlu ditindak lanjuti: stok menipis dan mendekati
/// kedaluwarsa. Tindakan membuka daftar inventori yang sudah difilter.
class OperationalActionQueue extends StatelessWidget {
  final List<InventoryItem> items;
  final VoidCallback onLowStockTap;
  final VoidCallback onExpiryTap;
  final VoidCallback onRestockTap;

  const OperationalActionQueue({
    super.key,
    required this.items,
    required this.onLowStockTap,
    required this.onExpiryTap,
    required this.onRestockTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);

    final lowStock =
        items
            .where(
              (item) =>
                  item.lowStockThreshold > 0 &&
                  item.quantity <= item.lowStockThreshold,
            )
            .toList()
          ..sort((a, b) {
            final ratioA = a.lowStockThreshold == 0
                ? 0.0
                : a.quantity / a.lowStockThreshold;
            final ratioB = b.lowStockThreshold == 0
                ? 0.0
                : b.quantity / b.lowStockThreshold;
            return ratioA.compareTo(ratioB);
          });

    final expiring =
        items.where((item) {
          final expiry = item.expiryDate;
          if (expiry == null) return false;
          final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
          final daysLeft = expiryDay.difference(startOfToday).inDays;
          return daysLeft <= 7;
        }).toList()..sort((a, b) {
          final aDate = a.expiryDate ?? DateTime(9999);
          final bDate = b.expiryDate ?? DateTime(9999);
          return aDate.compareTo(bDate);
        });

    final warning = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    final rose = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final emerald = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      key: const Key('financial-action-queue'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.warning, size: 18, color: warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.actionQueueTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onRestockTap,
                  icon: const Icon(Icons.shopping_cart_outlined, size: 16),
                  label: Text(l10n.actionQueueRestock),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.actionQueueSubtitle,
              style: TextStyle(fontSize: 13, color: muted),
            ),
            const SizedBox(height: 12),
            if (lowStock.isEmpty && expiring.isEmpty)
              Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 18, color: emerald),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.actionQueueEmpty,
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ),
                ],
              )
            else ...[
              if (lowStock.isNotEmpty)
                _ActionRow(
                  icon: Icons.inventory_2_outlined,
                  color: warning,
                  title: l10n.actionQueueLowStock(lowStock.length),
                  detail: _names(lowStock, l10n: l10n),
                  actionLabel: l10n.actionQueueView,
                  onTap: onLowStockTap,
                ),
              if (lowStock.isNotEmpty && expiring.isNotEmpty)
                const Divider(height: 18),
              if (expiring.isNotEmpty)
                _ActionRow(
                  icon: Icons.event_busy_outlined,
                  color: rose,
                  title: l10n.actionQueueExpiry(expiring.length),
                  detail: _names(
                    expiring,
                    showDays: true,
                    today: startOfToday,
                    l10n: l10n,
                  ),
                  actionLabel: l10n.actionQueueView,
                  onTap: onExpiryTap,
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _names(
    List<InventoryItem> items, {
    bool showDays = false,
    DateTime? today,
    AppLocalizations? l10n,
  }) {
    final visible = items
        .take(3)
        .map((item) {
          if (!showDays || item.expiryDate == null || today == null) {
            return item.name;
          }
          final expiry = DateTime(
            item.expiryDate!.year,
            item.expiryDate!.month,
            item.expiryDate!.day,
          );
          final days = expiry.difference(today).inDays;
          final label = days < 0
              ? (l10n?.expiredShort ?? 'kedaluwarsa')
              : days == 0
              ? (l10n?.todayShort ?? 'hari ini')
              : (l10n?.daysShort('$days') ?? '$days hari');
          return '${item.name} ($label)';
        })
        .join(', ');
    final remaining = items.length - 3;
    return remaining > 0
        ? '$visible, ${l10n?.moreItemsCount('$remaining') ?? '+$remaining lainnya'}'
        : visible;
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final String actionLabel;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: muted),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onTap,
          child: Text(actionLabel, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }
}
