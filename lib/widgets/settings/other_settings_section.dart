import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_icons.dart';
import '../../screens/backup_restore_screen.dart';

class OtherSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const OtherSettingsSection({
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
              title: Text(localizations.autoBackup),
              value: settings.enableAutoBackup,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableAutoBackup: value),
                );
              },
            ),
            if (settings.enableAutoBackup)
              Padding(
                padding: EdgeInsets.only(left: 16.0, right: 16.0),
                child: Row(
                  children: [
                    Expanded(child: Text(localizations.autoBackupInterval)),
                    DropdownButton<int>(
                      value: settings.autoBackupIntervalDays,
                      items: [1, 3, 7, 14, 30].map((days) {
                        return DropdownMenuItem<int>(
                          value: days,
                          child: Text('$days ${localizations.days}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          onSettingsChanged(
                            settings.copyWith(
                              autoBackupIntervalDays: value,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            SwitchListTile(
              title: Text(localizations.soundEffects),
              value: settings.enableSoundEffects,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableSoundEffects: value),
                );
              },
            ),
            SwitchListTile(
              title: Text(localizations.hapticFeedback),
              value: settings.enableHapticFeedback,
              onChanged: (value) {
                onSettingsChanged(
                  settings.copyWith(enableHapticFeedback: value),
                );
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(AppIcons.backup),
              title: Text('Backup & Restore'),
              subtitle: Text('Export/Import data and POS transactions'),
              trailing: Icon(AppIcons.arrowRight),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BackupRestoreScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

