import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../themes/app_colors.dart';

class AddStockDialog extends StatefulWidget {
  final String itemName;
  final String unit;
  final double currentQuantity;

  const AddStockDialog({
    super.key,
    required this.itemName,
    required this.unit,
    required this.currentQuantity,
  });

  @override
  State<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _recordAsExpense = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.add_circle, color: context.appColors.success),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              localizations?.addStockDialogTitle ?? 'Tambah Stok',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
              SizedBox(height: 8),
              Text(
                localizations?.currentStockLabel(
                      widget.currentQuantity.toStringAsFixed(2),
                      widget.unit,
                    ) ??
                    'Stok saat ini: ${widget.currentQuantity.toStringAsFixed(2)} ${widget.unit}',
                // Warna skema, bukan abu-abu tetap: tetap terbaca di tema malam.
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 24),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText:
                      localizations?.quantityToAddLabel ??
                      'Jumlah yang ditambahkan',
                  hintText: '0.00',
                  suffixText: widget.unit,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return localizations?.enterStockQuantity ??
                        'Masukkan jumlah stok';
                  }
                  final quantity = double.tryParse(value);
                  if (quantity == null || quantity <= 0) {
                    return localizations?.amountMustBePositive ??
                        'Jumlah harus lebih dari 0';
                  }
                  return null;
                },
                autofocus: true,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText:
                      localizations?.addReasonOptionalLabel ??
                      'Alasan (opsional)',
                  hintText:
                      localizations?.addReasonHint ??
                      'Contoh: Restock, Pembelian baru, dll',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              SizedBox(height: 8),
              Text(
                localizations?.stockAfterAdd(
                      _getNewQuantity(),
                      widget.unit,
                    ) ??
                    'Stok setelah penambahan: ${_getNewQuantity()} ${widget.unit}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.success,
                ),
              ),
              SizedBox(height: 16),
              CheckboxListTile(
                title: Text(
                  localizations?.recordAsExpenseLabel ??
                      'Record as Expense',
                ),
                subtitle: Text(
                  localizations?.addStockExpenseHint ??
                      'Automatically create expense entry for this purchase',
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
                'reason': _reasonController.text.trim().isEmpty
                    ? null
                    : _reasonController.text.trim(),
                'recordAsExpense': _recordAsExpense,
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: context.appColors.success,
            foregroundColor: readableOn(context.appColors.success),
          ),
          child: Text(localizations?.add ?? 'Tambah'),
        ),
      ],
    );
  }

  String _getNewQuantity() {
    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      return widget.currentQuantity.toStringAsFixed(2);
    }
    return (widget.currentQuantity + quantity).toStringAsFixed(2);
  }

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(() {
      setState(() {}); // Update new quantity display
    });
  }
}
