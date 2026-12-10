import 'package:flutter/material.dart';

import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';

/// Dialog untuk menjual barang yang tidak terdaftar di Produk.
///
/// Dipakai saat stok kosong dan belum di-restock tetapi barang tetap dijual
/// (mis. beli air mineral pakai uang kas): kasir cukup mengetik keterangan dan
/// harga, tanpa memilih produk, sehingga tidak ada stok yang dipotong.
class ManualItemDialog extends StatefulWidget {
  const ManualItemDialog({super.key});

  static Future<PosTransactionItem?> show(BuildContext context) {
    return showDialog<PosTransactionItem>(
      context: context,
      builder: (context) => const ManualItemDialog(),
    );
  }

  @override
  State<ManualItemDialog> createState() => _ManualItemDialogState();
}

class _ManualItemDialogState extends State<ManualItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;
  double get _price => double.tryParse(_priceController.text.trim()) ?? 0;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PosTransactionItem.manual(
        description: _descriptionController.text.trim(),
        quantity: _quantity,
        unitPrice: _price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Jual Item Manual'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Untuk barang yang belum ada di Produk (mis. stok kosong dan '
                'dibeli pakai uang kas). Stok tidak dipotong.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('manual-item-description-field'),
                controller: _descriptionController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  hintText: 'mis. Air mineral botol',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Keterangan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('manual-item-quantity-field'),
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final parsed = int.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed < 1) {
                          return 'Minimal 1';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      key: const Key('manual-item-price-field'),
                      controller: _priceController,
                      decoration: const InputDecoration(
                        labelText: 'Harga satuan',
                        prefixText: 'Rp ',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Harga harus lebih dari 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Subtotal: ${CurrencyUtils.formatRupiah(_price * _quantity)}',
                key: const Key('manual-item-subtotal'),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('manual-item-submit'),
          onPressed: _submit,
          child: const Text('Tambahkan'),
        ),
      ],
    );
  }
}
