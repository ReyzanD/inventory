import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

class AppearanceSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const AppearanceSettingsSection({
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
              localizations.selectTheme,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 12),
            RadioListTile<String>(
              title: Text(localizations.lightTheme),
              value: 'light',
              groupValue: settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(settings.copyWith(themeMode: value));
                }
              },
            ),
            RadioListTile<String>(
              title: Text(localizations.darkTheme),
              value: 'dark',
              groupValue: settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(settings.copyWith(themeMode: value));
                }
              },
            ),
            RadioListTile<String>(
              title: Text(localizations.systemTheme),
              value: 'system',
              groupValue: settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(settings.copyWith(themeMode: value));
                }
              },
            ),
            Divider(),
            ListTile(
              title: Text(localizations.currencySymbol),
              subtitle: Text(settings.currencySymbol),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                _showCurrencySymbolDialog(context, localizations);
              },
            ),
            Divider(),
            ListTile(
              title: Text(localizations.dateFormat),
              subtitle: Text(settings.dateFormat),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                _showDateFormatDialog(context, localizations);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencySymbolDialog(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    final symbols = ['Rp ', '€', '£', '¥'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.currencySymbol),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: symbols.map((symbol) {
            return ListTile(
              title: Text(symbol),
              onTap: () {
                onSettingsChanged(settings.copyWith(currencySymbol: symbol));
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDateFormatDialog(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    final formats = [
      'MMM dd, yyyy',
      'dd/MM/yyyy',
      'yyyy-MM-dd',
      'dd MMM yyyy',
      'MM/dd/yyyy',
    ];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.dateFormat),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: formats.map((format) {
            return ListTile(
              title: Text(format),
              onTap: () {
                onSettingsChanged(settings.copyWith(dateFormat: format));
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}

