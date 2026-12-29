import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../models/discount_preset.dart';
import '../../services/receipt_image_service.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';
import 'bluetooth_printer_settings_tile.dart';

/// Pengaturan struk, QRIS, dan preset diskon.
class ReceiptSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  /// Bisa diganti saat test supaya tidak membuka pemilih berkas asli.
  final ReceiptImageService? imageService;

  const ReceiptSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
    this.imageService,
  });

  ReceiptImageService get _images => imageService ?? ReceiptImageService();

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
    await _pickImage(
      context,
      pick: _images.pickQris,
      apply: (path) => settings.copyWith(qrisImagePath: path),
    );
  }

  Future<void> _pickLogo(BuildContext context) async {
    await _pickImage(
      context,
      pick: _images.pickLogo,
      apply: (path) => settings.copyWith(receiptLogoPath: path),
    );
  }

  Future<void> _pickImage(
    BuildContext context, {
    required Future<String?> Function() pick,
    required AppSettings Function(String path) apply,
  }) async {
    try {
      final path = await pick();
      if (path == null || path.isEmpty || !context.mounted) return;
      onSettingsChanged(apply(path));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.receiptImageFailed),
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
                inputFormatters: isPercent
                    ? null
                    : const [RupiahInputFormatter()],
                decoration: InputDecoration(
                  labelText: isPercent
                      ? l10n.discountPresetPercent
                      : l10n.discountPresetAmount,
                  prefixText: isPercent ? null : 'Rp ',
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
                final value = isPercent
                    ? double.tryParse(valueController.text.trim())
                    : CurrencyUtils.tryParseRupiah(valueController.text);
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

    final presets = [
      ...DiscountPreset.decode(settings.discountPresets),
      result,
    ];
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
              leading:
                  settings.receiptLogoPath.isNotEmpty &&
                      File(settings.receiptLogoPath).existsSync()
                  ? Image.file(
                      File(settings.receiptLogoPath),
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_outlined),
                    )
                  : const Icon(Icons.image_outlined),
              title: Text(l10n.settingsReceiptLogo),
              subtitle: Text(
                settings.receiptLogoPath.isEmpty
                    ? l10n.settingsReceiptLogoNotSet
                    : settings.receiptLogoPath
                          .split(Platform.pathSeparator)
                          .last,
              ),
              trailing: Wrap(
                children: [
                  TextButton(
                    key: const Key('receipt-logo-pick'),
                    onPressed: () => _pickLogo(context),
                    child: Text(l10n.settingsReceiptLogoPick),
                  ),
                  if (settings.receiptLogoPath.isNotEmpty)
                    IconButton(
                      key: const Key('receipt-logo-clear'),
                      tooltip: l10n.settingsReceiptLogoClear,
                      onPressed: () => onSettingsChanged(
                        settings.copyWith(receiptLogoPath: ''),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 18),
                    ),
                ],
              ),
            ),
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
            ListTile(
              key: const Key('settings-store-address-tile'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsStoreAddress),
              subtitle: Text(
                settings.storeAddress.isEmpty ? '-' : settings.storeAddress,
              ),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () => _editText(
                context,
                title: l10n.settingsStoreAddress,
                initial: settings.storeAddress,
                apply: (value) => settings.copyWith(storeAddress: value),
              ),
            ),
            ListTile(
              key: const Key('settings-store-phone-tile'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsStorePhone),
              subtitle: Text(
                settings.storePhone.isEmpty ? '-' : settings.storePhone,
              ),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: () => _editText(
                context,
                title: l10n.settingsStorePhone,
                initial: settings.storePhone,
                apply: (value) => settings.copyWith(storePhone: value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.receiptHeaderPreviewTitle,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    key: const Key('receipt-header-preview'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          settings.storeName.isEmpty
                              ? 'BonInv'
                              : settings.storeName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        for (final line in [
                          settings.receiptHeader,
                          settings.storeAddress,
                          settings.storePhone,
                        ])
                          for (final part in line.split('\n'))
                            if (part.trim().isNotEmpty)
                              Text(
                                part.trim(),
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                      ],
                    ),
                  ),
                ],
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
              leading:
                  settings.qrisImagePath.isNotEmpty &&
                      File(settings.qrisImagePath).existsSync()
                  ? Image.file(
                      File(settings.qrisImagePath),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.qr_code_2),
                    )
                  : const Icon(Icons.qr_code_2),
              title: Text(l10n.settingsQrisImage),
              subtitle: Text(
                settings.qrisImagePath.isEmpty
                    ? l10n.qrisNotSet
                    : l10n.qrisShowAction,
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
              key: const Key('receipt-qris-toggle'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsQrisOnReceipt),
              value: settings.showQrisOnReceipt,
              onChanged: (value) => onSettingsChanged(
                settings.copyWith(showQrisOnReceipt: value),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsCashierWaste),
              value: settings.allowCashierWaste,
              onChanged: (value) => onSettingsChanged(
                settings.copyWith(allowCashierWaste: value),
              ),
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
