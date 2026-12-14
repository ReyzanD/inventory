import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory_notification.dart';
import '../widgets/notification_item.dart';
import '../providers/inventory_provider.dart';
import 'inventory_screen.dart';
import '../services/logging_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/shell/shell_models.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final inventory = context.watch<InventoryProvider>();
    final notifications = inventory.notifications;
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: PageHeader(
        title: localizations!.notifications,
        subtitle:
            'Peringatan stok menipis, margin produk tidak sehat, dan bahan '
            'yang mendekati kedaluwarsa.',
        actions: [
          if (unreadCount > 0)
            IconButton(
              tooltip: 'Tandai semua dibaca ($unreadCount)',
              onPressed: () =>
                  context.read<InventoryProvider>().markAllNotificationsRead(),
              icon: const Icon(Icons.done_all),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 60,
                    // Warna skema ikut tema; abu-abu tetap hilang di tema malam.
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada notifikasi',
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Semua beres! Stok dan masa simpan bahan masih aman.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return NotificationItem(
                  // ID stabil supaya status dismiss/tap tidak pindah ke item
                  // lain saat daftar berubah.
                  key: ValueKey(notification.id),
                  notification: notification,
                  onTap: () {
                    LoggingService.info(
                      'Notification tapped: ${notification.title}',
                    );
                    context.read<InventoryProvider>().markNotificationRead(
                      notification.id,
                    );
                    if (notification.type == NotificationType.lowStock) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const InventoryScreen(
                            initialShowLowStockOnly: true,
                          ),
                        ),
                      );
                    }
                  },
                  onDismiss: () {
                    context.read<InventoryProvider>().dismissNotification(
                      notification.id,
                    );
                  },
                );
              },
            ),
    );
  }
}
