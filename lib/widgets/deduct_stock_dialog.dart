import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import '../themes/app_colors.dart';

class DeductStockDialog extends StatefulWidget {
  final String itemName;
  final String unit;
  final double currentQuantity;

  const DeductStockDialog({
    super.key,
    required this.itemName,
    required this.unit,
    required this.currentQuantity,
  });

  @override
  State<DeductStockDialog> createState() => _DeductStockDialogState();
}

class _DeductStockDialogState extends State<DeductStockDialog> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _selectedQuickReason;
  bool _recordAsExpense = false;

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _selectQuickReason(String reason) {
    setState(() {
      if (_selectedQuickReason == reason) {
        _selectedQuickReason = null;
        return;
      }
      _selectedQuickReason = reason;
      _reasonController.text = reason;
      _reasonController.selection = TextSelection.fromPosition(
        TextPosition(offset: reason.length),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final quickReasons = [
      localizations?.wasteReasonExpired ?? 'Kedaluwarsa',
      localizations?.quickReasonDamagedSpill ?? 'Rusak / Tumpah',
      localizations?.quickReasonLost ?? 'Hilang',
      localizations?.quickReasonInternalUse ?? 'Pemakaian Internal',
    ];

    return AlertDialog(
      title: Row(
        children: [
          Icon(AppIcons.removeStock, color: context.appColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              localizations?.deductStockDialogTitle ?? 'Kurangi Stok',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.itemName,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                localizations?.currentStockLabel(
                      widget.currentQuantity.toStringAsFixed(2),
                      widget.unit,
                    ) ??
                    'Stok saat ini: ${widget.currentQuantity.toStringAsFixed(2)} ${widget.unit}',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText:
                      localizations?.quantityToDeductLabel ??
                      'Jumlah yang dikurangi',
                  hintText: '0.00',
                  suffixText: widget.unit,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.inventory_2),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return localizations?.enterStockQuantity ??
                        'Masukkan jumlah stok';
                  }
                  final quantity = double.tryParse(value);
                  if (quantity == null || !quantity.isFinite || quantity <= 0) {
                    return localizations?.amountMustBePositive ??
                        'Jumlah harus lebih dari 0';
                  }
                  if (quantity > widget.currentQuantity) {
                    return localizations?.excessStockError(
                          widget.currentQuantity.toStringAsFixed(2),
                          widget.unit,
                        ) ??
                        'Melebihi stok saat ini (${widget.currentQuantity.toStringAsFixed(2)} ${widget.unit})';
                  }
                  return null;
                },
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Text(
                localizations?.quickReasonsLabel ?? 'Alasan cepat',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: quickReasons.map((reason) {
                  final selected = _selectedQuickReason == reason;
                  return ChoiceChip(
                    label: Text(reason),
                    selected: selected,
                    onSelected: (_) => _selectQuickReason(reason),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText:
                      localizations?.deductReasonLabel ??
                      'Alasan pengurangan',
                  hintText:
                      localizations?.deductReasonHint ??
                      'Contoh: Kedaluwarsa, rusak, tumpah, dll',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.note),
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (value) {
                  if (_selectedQuickReason != null &&
                      value.trim() != _selectedQuickReason) {
                    setState(() => _selectedQuickReason = null);
                  }
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return localizations?.deductReasonRequired ??
                        'Masukkan alasan pengurangan stok';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Text(
                localizations?.stockAfterDeduct(
                      _getRemainingQuantity(),
                      widget.unit,
                    ) ??
                    'Stok setelah pengurangan: ${_getRemainingQuantity()} ${widget.unit}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.warning,
                ),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  localizations?.recordAsLossLabel ??
                      'Catat sebagai kerugian / pengeluaran',
                ),
                subtitle: Text(
                  localizations?.recordAsLossHint ??
                      'Buat catatan pengeluaran senilai harga pokok stok yang berkurang',
                ),
                value: _recordAsExpense,
                onChanged: (value) {
                  setState(() {
                    _recordAsExpense = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations?.cancel ?? 'Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final quantity = double.parse(_quantityController.text);
              Navigator.of(context).pop({
                'quantity': quantity,
                'reason': _reasonController.text.trim(),
                'recordAsExpense': _recordAsExpense,
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: context.appColors.warning,
            foregroundColor: readableOn(context.appColors.warning),
          ),
          child: Text(localizations?.deductAction ?? 'Kurangi'),
        ),
      ],
    );
  }

  String _getRemainingQuantity() {
    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return widget.currentQuantity.toStringAsFixed(2);
    }
    final remaining = (widget.currentQuantity - quantity).clamp(
      0.0,
      double.infinity,
    );
    return remaining.toStringAsFixed(2);
  }
}
