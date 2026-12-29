import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/inventory_notification.dart';
import '../utils/currency_utils.dart';
import '../utils/unit_format.dart';

class NotificationItem extends StatelessWidget {
  final InventoryNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  /// Aksi cepat untuk notifikasi stok menipis: buka daftar bahan berstok
  /// rendah. Null untuk jenis notifikasi lain.
  final VoidCallback? onViewItem;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDismiss,
    this.onViewItem,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final titleColor = notification.isRead
        ? colorScheme.onSurfaceVariant
        : colorScheme.onSurface;
    final showViewItem =
        notification.type == NotificationType.lowStock && onViewItem != null;
    final title = _localizedTitle(l10n);
    final message = _localizedMessage(l10n);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(width: 4, color: notification.getColor(context)),
          ),
        ),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: notification.getColor(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              notification.getIcon(),
              color: notification.getColor(context),
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: notification.isRead
                  ? FontWeight.normal
                  : FontWeight.bold,
              color: titleColor,
            ),
          ),
          subtitle: Padding(
            padding: EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                SizedBox(height: 4),
                Text(
                  _formatDateTime(notification.timestamp, l10n),
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (showViewItem)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: TextButton.icon(
                      key: Key('notification-view-stock-${notification.id}'),
                      onPressed: onViewItem,
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.inventory_2_outlined, size: 16),
                      label: Text(
                        l10n?.notificationViewStock ?? 'Lihat Bahan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: onDismiss,
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  String _localizedTitle(AppLocalizations? l10n) {
    if (l10n == null) return notification.title;
    switch (notification.type) {
      case NotificationType.lowStock:
        return l10n.notificationLowStockTitle;
      case NotificationType.margin:
        return l10n.notificationLowMarginTitle;
      case NotificationType.expiry:
        return l10n.notificationExpiryTitle;
      case NotificationType.general:
        return notification.title;
    }
  }

  String _localizedMessage(AppLocalizations? l10n) {
    final n = notification;
    if (l10n == null) return n.message;
    switch (n.type) {
      case NotificationType.lowStock:
        final itemName = n.itemName;
        final quantity = n.quantity;
        final unit = n.unit;
        final threshold = n.threshold;
        if (itemName == null ||
            quantity == null ||
            unit == null ||
            threshold == null) {
          return n.message;
        }
        final unitLabel = formatUnitLabel(unit);
        return l10n.notificationLowStockMessage(
          itemName,
          CurrencyUtils.formatQuantity(quantity),
          unitLabel,
          CurrencyUtils.formatQuantity(threshold),
        );
      case NotificationType.margin:
        final itemName = n.itemName;
        final sellingPrice = n.sellingPrice;
        final cogs = n.cogs;
        if (itemName == null || sellingPrice == null || cogs == null) {
          return n.message;
        }
        final difference = sellingPrice - cogs;
        final differenceText = difference == 0
            ? l10n.notificationLowMarginZeroDifference
            : l10n.notificationLowMarginLossDiff(
                CurrencyUtils.formatRupiah(difference.abs()),
              );
        return l10n.notificationLowMarginMessage(
          itemName,
          CurrencyUtils.formatRupiah(sellingPrice),
          CurrencyUtils.formatRupiah(cogs),
          differenceText,
        );
      case NotificationType.expiry:
        final itemName = n.itemName;
        final expiryDate = n.expiryDate;
        if (itemName == null || expiryDate == null) return n.message;
        String two(int value) => value.toString().padLeft(2, '0');
        final date =
            '${two(expiryDate.day)}/${two(expiryDate.month)}/${expiryDate.year}';
        return l10n.notificationExpiryMessage(itemName, date);
      case NotificationType.general:
        return n.message;
    }
  }

  String _formatDateTime(DateTime dateTime, AppLocalizations? l10n) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return l10n?.notificationDaysAgo(difference.inDays) ??
          '${difference.inDays} hari lalu';
    } else if (difference.inHours > 0) {
      return l10n?.notificationHoursAgo(difference.inHours) ??
          '${difference.inHours} jam lalu';
    } else if (difference.inMinutes > 0) {
      return l10n?.notificationMinutesAgo(difference.inMinutes) ??
          '${difference.inMinutes} menit lalu';
    } else {
      return l10n?.notificationJustNow ?? 'Baru saja';
    }
  }
}
