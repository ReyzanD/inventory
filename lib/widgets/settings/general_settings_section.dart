import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

class GeneralSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const GeneralSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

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
            RadioGroup<String>(
              groupValue: settings.languageCode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(
                    settings.copyWith(
                      languageCode: value,
                      countryCode: value == 'id' ? 'ID' : 'US',
                    ),
                  );
                }
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: Text(localizations.bahasaIndonesia),
                    value: 'id',
                  ),
                  RadioListTile<String>(
                    title: Text(localizations.english),
                    value: 'en',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

