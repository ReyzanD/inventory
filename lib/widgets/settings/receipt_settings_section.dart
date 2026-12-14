import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../models/discount_preset.dart';
import 'bluetooth_printer_settings_tile.dart';

/// Pengaturan struk, QRIS, dan preset diskon.
class ReceiptSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const ReceiptSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  Future<void> _editText(
    BuildContext context, {
    required String title,
    required String initial,
    required AppSettings Function(String) apply,
  }) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(hintText: title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(AppLocalizations.of(dialogContext)!.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) onSettingsChanged(apply(result.trim()));
  }

  Future<void> _pickQris(BuildContext context) async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    if (picked.isEmpty || picked.single.path == null) return;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final target = p.join(directory.path, 'qris_logo${p.extension(picked.single.path!)}');
      await File(picked.single.path!).copy(target);
      if (!context.mounted) return;
      onSettingsChanged(settings.copyWith(qrisImagePath: target));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.settingsQrisImage),
        ),
      );
    }
  }

  Future<void> _addPreset(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final valueController = TextEditingController();
    var isPercent = true;
    var requiresPin = false;

    final result = await showDialog<DiscountPreset>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.discountPresetAdd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.discountPresetName),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: valueController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: isPercent
                      ? l10n.discountPresetPercent
                      : l10n.discountPresetAmount,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.discountPresetPercent),
                value: isPercent,
                onChanged: (value) => setDialogState(() => isPercent = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.discountPresetPin),
                value: requiresPin,
                onChanged: (value) => setDialogState(() => requiresPin = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final value = double.tryParse(valueController.text.trim());
                if (nameController.text.trim().isEmpty ||
                    value == null ||
                    value <= 0) {
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  DiscountPreset(
                    name: nameController.text.trim(),
                    type: isPercent ? 'percent' : 'amount',
                    value: value,
                    requiresPin: requiresPin,
                  ),
                );
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    valueController.dispose();
    if (result == null) return;

    final presets = [...DiscountPreset.decode(settings.discountPresets), result];
    onSettingsChanged(
      settings.copyWith(discountPresets: DiscountPreset.encode(presets)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final presets = DiscountPreset.decode(settings.discountPresets);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.settingsReceiptSection,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsReceiptHeader),
              subtitle: Text(
                settings.receiptHeader.isEmpty ? '-' : settings.receiptHeader,
              ),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () => _editText(
                context,
                title: l10n.settingsReceiptHeader,
                initial: settings.receiptHeader,
                apply: (value) => settings.copyWith(receiptHeader: value),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsReceiptFooter),
              subtitle: Text(
                settings.receiptFooter.isEmpty ? '-' : settings.receiptFooter,
              ),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () => _editText(
                context,
                title: l10n.settingsReceiptFooter,
                initial: settings.receiptFooter,
                apply: (value) => settings.copyWith(receiptFooter: value),
              ),
            ),
            Row(
              children: [
                Expanded(child: Text(l10n.settingsPaperWidth)),
                DropdownButton<int>(
                  value: settings.paperWidthMm >= 80 ? 80 : 58,
                  items: const [
                    DropdownMenuItem(value: 58, child: Text('58 mm')),
                    DropdownMenuItem(value: 80, child: Text('80 mm')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      onSettingsChanged(settings.copyWith(paperWidthMm: value));
                    }
                  },
                ),
              ],
            ),
            const BluetoothPrinterSettingsTile(),
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: settings.qrisImagePath.isNotEmpty &&
                      File(settings.qrisImagePath).existsSync()
                  ? Image.file(
                      File(settings.qrisImagePath),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    )
                  : const Icon(Icons.qr_code_2),
              title: Text(l10n.settingsQrisImage),
              subtitle: Text(
                settings.qrisImagePath.isEmpty ? l10n.qrisNotSet : l10n.qrisShowAction,
              ),
              trailing: Wrap(
                children: [
                  TextButton(
                    onPressed: () => _pickQris(context),
                    child: Text(l10n.settingsQrisPick),
                  ),
                  if (settings.qrisImagePath.isNotEmpty)
                    IconButton(
                      tooltip: l10n.settingsQrisClear,
                      onPressed: () => onSettingsChanged(
                        settings.copyWith(qrisImagePath: ''),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 18),
                    ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsCashierWaste),
              value: settings.allowCashierWaste,
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(allowCashierWaste: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsCashierProfit),
              value: settings.includeProfitInCashierSummary,
              onChanged: (value) => onSettingsChanged(
                settings.copyWith(includeProfitInCashierSummary: value),
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.discountPresetsTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addPreset(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.discountPresetAdd),
                ),
              ],
            ),
            for (final preset in presets)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(preset.label),
                subtitle: preset.requiresPin
                    ? Text(l10n.discountPresetPin)
                    : null,
                trailing: IconButton(
                  onPressed: () {
                    final updated = presets
                        .where((item) => item != preset)
                        .toList();
                    onSettingsChanged(
                      settings.copyWith(
                        discountPresets: DiscountPreset.encode(updated),
                      ),
                    );
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
