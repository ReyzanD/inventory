import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

/// Isian item penjualan manual/kustom yang ditambahkan kasir langsung di POS.
///
/// Tidak terhubung ke stok inventori dan diberi HPP 0 agar tidak mengganggu
/// pelacakan bahan baku.
class ManualSaleItemInput {
  final String name;
  final double unitPrice;
  final int quantity;

  const ManualSaleItemInput({
    required this.name,
    required this.unitPrice,
    required this.quantity,
  });

  double get totalPrice => unitPrice * quantity;
}

class ManualSaleItemDialog extends StatefulWidget {
  const ManualSaleItemDialog({super.key});

  static Future<ManualSaleItemInput?> show(BuildContext context) {
    return showDialog<ManualSaleItemInput>(
      context: context,
      builder: (context) => const ManualSaleItemDialog(),
    );
  }

  @override
  State<ManualSaleItemDialog> createState() => _ManualSaleItemDialogState();
}

class _ManualSaleItemDialogState extends State<ManualSaleItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  double get _unitPrice =>
      CurrencyUtils.tryParseRupiah(_priceController.text) ?? 0;

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ManualSaleItemInput(
        name: _nameController.text.trim(),
        unitPrice: _unitPrice,
        quantity: _quantity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final previewTotal = _unitPrice > 0 && _quantity > 0
        ? _unitPrice * _quantity
        : 0.0;

    return AlertDialog(
      title: Text(l10n?.manualSaleDialogTitle ?? 'Tambah Item Manual'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n?.manualSaleDialogBody ??
                      'Tambahkan penjualan kustom atau manual ke keranjang '
                          'tanpa mengubah stok inventori.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('manual-sale-name-field'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n?.manualSaleNameLabel ?? 'Nama item',
                    hintText:
                        l10n?.manualSaleNameHint ??
                        'mis. Jasa bungkus atau produk kustom',
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n?.manualSaleNameRequired ??
                          'Nama item wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: const Key('manual-sale-price-field'),
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.manualSalePriceLabel ?? 'Harga satuan',
                          prefixText: 'Rp ',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: const [RupiahInputFormatter()],
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final parsed = CurrencyUtils.tryParseRupiah(value);
                          if (parsed == null || parsed <= 0) {
                            return l10n?.manualSalePricePositive ??
                                'Harga harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('manual-sale-quantity-field'),
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: l10n?.manualSaleQuantityLabel ?? 'Jumlah',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 1) {
                            return l10n?.manualSaleQuantityInvalid ??
                                'Jumlah minimal 1';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.subtotal ?? 'Subtotal',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyUtils.formatRupiah(previewTotal),
                        key: const Key('manual-sale-subtotal-preview'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        FilledButton(
          key: const Key('manual-sale-submit'),
          onPressed: _submit,
          child: Text(l10n?.manualSaleAddButton ?? 'Tambah ke Keranjang'),
        ),
      ],
    );
  }
}
