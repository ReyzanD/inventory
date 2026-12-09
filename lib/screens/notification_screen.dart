import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/notification_item.dart';
import '../providers/riverpod_inventory_provider.dart';
import '../services/logging_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/shell/shell_models.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context);
    final inventoryState = ref.watch(inventoryProvider);
    final notifications = inventoryState.notifications;
    
    return Scaffold(
      appBar: PageHeader(
        title: localizations!.notifications,
        subtitle:
            'Peringatan stok menipis, margin produk tidak sehat, dan bahan '
            'yang mendekati kedaluwarsa.',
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
                        'No notifications',
                        style: TextStyle(
                          fontSize: 18,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'You\'re all caught up!',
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
                      notification: notification,
                      onTap: () {
                        // Mark as read and navigate to relevant screen
                        LoggingService.info(
                          'Notification tapped: ${notification.title}',
                        );
                        // Could navigate to the inventory item screen here
                      },
                      onDismiss: () {
                        // For now, just remove from the list
                        // In a real implementation, this would mark as read in the database
                      },
                    );
                  },
                )
    );
  }
}
