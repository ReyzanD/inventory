import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../models/waste_event.dart';
import '../utils/currency_utils.dart';
import '../utils/unit_format.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Isian satu kejadian limbah.
class WasteLogInput {
  final InventoryItem item;
  final double quantity;
  final WasteReason reason;
  final String? note;

  const WasteLogInput({
    required this.item,
    required this.quantity,
    required this.reason,
    this.note,
  });
}

/// Dialog catat limbah: pilih barang, jumlah, alasan, dan catatan.
class WasteLogDialog extends StatefulWidget {
  final List<InventoryItem> items;
  final InventoryItem? initialItem;

  const WasteLogDialog({super.key, required this.items, this.initialItem});

  static Future<WasteLogInput?> show(
    BuildContext context, {
    required List<InventoryItem> items,
    InventoryItem? initialItem,
  }) {
    return showDialog<WasteLogInput>(
      context: context,
      builder: (_) => WasteLogDialog(items: items, initialItem: initialItem),
    );
  }

  @override
  State<WasteLogDialog> createState() => _WasteLogDialogState();
}

class _WasteLogDialogState extends State<WasteLogDialog> {
  String? _itemId;
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  WasteReason _reason = WasteReason.expired;
  String? _error;

  InventoryItem? get _item {
    for (final item in widget.items) {
      if (item.id == _itemId) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Dropdown membandingkan nilai, jadi simpan ID dan cari objeknya.
    _itemId = widget.initialItem?.id;
    _quantityController.addListener(() {
      setState(() => _error = null);
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Simpan aktif hanya bila barang dipilih dan jumlah valid (positif serta
  /// tidak melebihi stok yang tersisa).
  bool get _canSubmit {
    final item = _item;
    if (item == null) return false;
    final quantity = double.tryParse(
      _quantityController.text.trim().replaceAll(',', '.'),
    );
    return quantity != null &&
        quantity.isFinite &&
        quantity > 0 &&
        quantity <= item.quantity;
  }

  String _reasonLabel(AppLocalizations l10n, WasteReason reason) {
    switch (reason) {
      case WasteReason.spilled:
        return l10n.wasteReasonSpilled;
      case WasteReason.expired:
        return l10n.wasteReasonExpired;
      case WasteReason.damaged:
        return l10n.wasteReasonDamaged;
      case WasteReason.staffMeal:
        return l10n.wasteReasonStaffMeal;
      case WasteReason.other:
        return l10n.wasteReasonOther;
    }
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    final quantity = double.tryParse(
      _quantityController.text.trim().replaceAll(',', '.'),
    );
    if (item == null) {
      setState(() => _error = l10n.wasteItemLabel);
      return;
    }
    if (quantity == null || quantity <= 0) {
      setState(() => _error = l10n.wasteQuantityLabel);
      return;
    }
    if (quantity > item.quantity) {
      setState(
        () => _error =
            '${l10n.wasteQuantityLabel}: '
            '${CurrencyUtils.formatQuantity(item.quantity)} '
            '${formatUnitLabel(item.unit)}',
      );
      return;
    }
    Navigator.pop(
      context,
      WasteLogInput(
        item: item,
        quantity: quantity,
        reason: _reason,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = _item;
    return AlertDialog(
      title: Text(l10n.wasteTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                key: const Key('waste-item-field'),
                initialValue: _itemId,
                decoration: InputDecoration(labelText: l10n.wasteItemLabel),
                items: [
                  for (final item in widget.items)
                    DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        '${item.name} • '
                        '${CurrencyUtils.formatQuantity(item.quantity)} '
                        '${formatUnitLabel(item.unit)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _itemId = value;
                  _error = null;
                }),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('waste-quantity-field'),
                controller: _quantityController,
                style: const TextStyle(fontFeatures: _tabularFigures),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.wasteQuantityLabel,
                  suffixText: item == null
                      ? null
                      : formatUnitLabel(item.unit),
                  suffixStyle: const TextStyle(
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ),
              if (item != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    key: const Key('waste-stock-hint'),
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)?.remainingStockHint(
                                CurrencyUtils.formatQuantity(item.quantity),
                                formatUnitLabel(item.unit),
                              ) ??
                              'Sisa stok: '
                                  '${CurrencyUtils.formatQuantity(item.quantity)} '
                                  '${formatUnitLabel(item.unit)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontFeatures: _tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                l10n.wasteReasonLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final reason in WasteReason.values)
                    ChoiceChip(
                      label: Text(_reasonLabel(l10n, reason)),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: l10n.wasteNoteLabel),
                maxLength: 160,
              ),
              if (item != null)
                Text(
                  '${l10n.wasteReportTitle}: '
                  '${CurrencyUtils.formatRupiah(item.costPerUnit)} / '
                  '${formatUnitLabel(item.unit)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFeatures: _tabularFigures,
                  ),
                ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('waste-save-button'),
          onPressed: _canSubmit ? _submit : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
