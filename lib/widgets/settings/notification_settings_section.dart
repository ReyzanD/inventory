import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

class NotificationSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const NotificationSettingsSection({
    Key? key,
    required this.settings,
    required this.onSettingsChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: Text(localizations.lowStockNotifications),
              value: settings.enableLowStockNotifications,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableLowStockNotifications: value),
                );
              },
            ),
            SwitchListTile(
              title: Text(localizations.expiryNotifications),
              value: settings.enableExpiryNotifications,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableExpiryNotifications: value),
                );
              },
            ),
            SwitchListTile(
              title: Text(localizations.transactionNotifications),
              value: settings.enableTransactionNotifications,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableTransactionNotifications: value),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

