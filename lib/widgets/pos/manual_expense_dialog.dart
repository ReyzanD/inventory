import 'package:flutter/material.dart';

import '../../models/expense.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

/// Isian pengeluaran yang dicatat kasir dari POS.
///
/// Dipakai saat uang kas dipakai membeli sesuatu di luar alur restock (mis.
/// beli es atau gas elpiji mendadak), sehingga uang keluar tetap tercatat dan
/// tidak dianggap sebagai selisih kas saat tutup shift.
class ManualExpenseInput {
  final String description;
  final double amount;
  final ExpenseCategory category;

  const ManualExpenseInput({
    required this.description,
    required this.amount,
    required this.category,
  });
}

class ManualExpenseDialog extends StatefulWidget {
  const ManualExpenseDialog({super.key});

  static Future<ManualExpenseInput?> show(BuildContext context) {
    return showDialog<ManualExpenseInput>(
      context: context,
      builder: (context) => const ManualExpenseDialog(),
    );
  }

  @override
  State<ManualExpenseDialog> createState() => _ManualExpenseDialogState();
}

class _ManualExpenseDialogState extends State<ManualExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.supplies;

  /// Kategori yang wajar dipakai kasir. Sewa/gaji sengaja tidak ditawarkan:
  /// itu urusan pemilik lewat menu Pengeluaran.
  static const List<ExpenseCategory> _categories = [
    ExpenseCategory.supplies,
    ExpenseCategory.other,
    ExpenseCategory.transportation,
    ExpenseCategory.maintenance,
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ManualExpenseInput(
        description: _descriptionController.text.trim(),
        amount: CurrencyUtils.tryParseRupiah(_amountController.text) ?? 0,
        category: _category,
      ),
    );
  }

  String _categoryLabel(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.supplies:
        return 'Bahan baku';
      case ExpenseCategory.other:
        return 'Lain-lain';
      case ExpenseCategory.transportation:
        return 'Transportasi';
      case ExpenseCategory.maintenance:
        return 'Perawatan';
      case ExpenseCategory.rent:
        return 'Sewa';
      case ExpenseCategory.utilities:
        return 'Listrik & air';
      case ExpenseCategory.salary:
        return 'Gaji';
      case ExpenseCategory.marketing:
        return 'Marketing';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Pengeluaran Manual'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Catat uang kas yang keluar untuk pembelian mendadak. '
                  'Pengeluaran ini masuk ke laporan keuangan.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('manual-expense-description-field'),
                  controller: _descriptionController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    hintText: 'mis. Beli es batu',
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
                TextFormField(
                  key: const Key('manual-expense-amount-field'),
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Nominal',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter()],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) {
                    final parsed = CurrencyUtils.tryParseRupiah(value);
                    if (parsed == null || parsed <= 0) {
                      return 'Nominal harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ExpenseCategory>(
                  key: const Key('manual-expense-category-field'),
                  initialValue: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(_categoryLabel(category)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _category = value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('manual-expense-submit'),
          onPressed: _submit,
          child: const Text('Simpan Pengeluaran'),
        ),
      ],
    );
  }
}
