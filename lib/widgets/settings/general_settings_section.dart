import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

class GeneralSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const GeneralSettingsSection({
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
            Text(
              localizations.selectLanguage,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 12),
            RadioListTile<String>(
              title: Text(localizations.bahasaIndonesia),
              value: 'id',
              groupValue: settings.languageCode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(
                    settings.copyWith(
                      languageCode: value,
                      countryCode: 'ID',
                    ),
                  );
                }
              },
            ),
            RadioListTile<String>(
              title: Text(localizations.english),
              value: 'en',
              groupValue: settings.languageCode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(
                    settings.copyWith(
                      languageCode: value,
                      countryCode: 'US',
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

