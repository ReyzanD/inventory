import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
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

  String _categoryLabel(ExpenseCategory category, AppLocalizations? l10n) {
    switch (category) {
      case ExpenseCategory.supplies:
        return l10n?.categoryRawMaterial ?? 'Bahan baku';
      case ExpenseCategory.other:
        return l10n?.expenseCategoryOther ?? 'Lain-lain';
      case ExpenseCategory.transportation:
        return l10n?.expenseCategoryTransportation ?? 'Transportasi';
      case ExpenseCategory.maintenance:
        return l10n?.expenseCategoryMaintenance ?? 'Perawatan';
      case ExpenseCategory.rent:
        return l10n?.expenseCategoryRent ?? 'Sewa';
      case ExpenseCategory.utilities:
        return l10n?.expenseCategoryUtilities ?? 'Listrik & air';
      case ExpenseCategory.salary:
        return l10n?.expenseCategorySalary ?? 'Gaji';
      case ExpenseCategory.marketing:
        return l10n?.expenseCategoryMarketing ?? 'Marketing';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n?.manualExpenseDialogTitle ?? 'Pengeluaran Manual'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.manualExpenseDialogBody ??
                      'Catat uang kas yang keluar untuk pembelian mendadak. '
                          'Pengeluaran ini masuk ke laporan keuangan.',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('manual-expense-description-field'),
                  controller: _descriptionController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n?.expenseNotesLabel ?? 'Keterangan',
                    labelStyle: const TextStyle(fontSize: 13),
                    hintText:
                        l10n?.expenseNotesHintExample ?? 'mis. Beli es batu',
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n?.expenseNotesRequired ??
                          'Keterangan wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('manual-expense-amount-field'),
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: l10n?.expenseNominalLabel ?? 'Nominal',
                    labelStyle: const TextStyle(fontSize: 13),
                    prefixText: 'Rp ',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter()],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) {
                    final parsed = CurrencyUtils.tryParseRupiah(value);
                    if (parsed == null || parsed <= 0) {
                      return l10n?.expenseAmountPositive ??
                          'Nominal harus lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ExpenseCategory>(
                  key: const Key('manual-expense-category-field'),
                  initialValue: _category,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n?.categoryLabel ?? 'Kategori',
                    labelStyle: const TextStyle(fontSize: 13),
                    border: const OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(_categoryLabel(category, l10n)),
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
      actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        FilledButton(
          key: const Key('manual-expense-submit'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _submit,
          child: Text(l10n?.saveExpenseButton ?? 'Simpan Pengeluaran'),
        ),
      ],
    );
  }
}
