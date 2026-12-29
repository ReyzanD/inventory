import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

class InventorySettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const InventorySettingsSection({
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
              localizations.defaultLowStockThreshold,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Text(
              localizations.thresholdDescription,
              // Warna skema mengikuti tema, jadi tetap terbaca di tema malam.
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: settings.defaultLowStockThreshold,
                    min: 1.0,
                    max: 100.0,
                    divisions: 99,
                    label: settings.defaultLowStockThreshold.round().toString(),
                    onChanged: (value) {
                      onSettingsChanged(
                        settings.copyWith(defaultLowStockThreshold: value),
                      );
                    },
                  ),
                ),
                SizedBox(width: 16),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    initialValue: settings.defaultLowStockThreshold
                        .toStringAsFixed(1),
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      labelText:
                          AppLocalizations.of(context)?.valueLabel ?? 'Value',
                    ),
                    onChanged: (value) {
                      double? parsedValue = double.tryParse(value);
                      if (parsedValue != null &&
                          parsedValue >= 1.0 &&
                          parsedValue <= 100.0) {
                        onSettingsChanged(
                          settings.copyWith(
                            defaultLowStockThreshold: parsedValue,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '${localizations.currentValue}: ${settings.defaultLowStockThreshold.toInt()}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
