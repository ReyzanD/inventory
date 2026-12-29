import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/expense.dart';
import '../services/local_database_service.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../utils/rupiah_input_formatter.dart';
import '../utils/validation_utils.dart';
import '../widgets/financial/expenses_category_chart.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];
const double _contentMaxWidth = 820;

class AddEditExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddEditExpenseScreen({super.key, this.expense});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;

  ExpenseCategory _selectedCategory = ExpenseCategory.other;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;
  String? _receiptPath;
  bool _isRecurring = false;
  int _recurringIntervalDays = 30;

  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      // Editing existing expense
      _descriptionController = TextEditingController(
        text: widget.expense!.description,
      );
      _amountController = TextEditingController(
        text: editableRupiah(widget.expense!.amount),
      );
      _notesController = TextEditingController(
        text: widget.expense!.notes ?? '',
      );
      _selectedCategory = widget.expense!.category;
      _selectedDate = widget.expense!.expenseDate;
      _receiptPath = widget.expense!.receiptPath;
      _isRecurring = widget.expense!.isRecurring;
      _recurringIntervalDays = widget.expense!.recurringIntervalDays;
    } else {
      // Adding new expense
      _descriptionController = TextEditingController();
      _amountController = TextEditingController();
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickReceipt() async {
    try {
      final picked = await FilePicker.pickFiles(type: FileType.image);
      if (picked.isEmpty || picked.single.path == null) return;

      final source = File(picked.single.path!);
      final documents = await getApplicationDocumentsDirectory();
      final receipts = Directory('${documents.path}/receipts');
      await receipts.create(recursive: true);
      final destination = File(
        p.join(
          receipts.path,
          '${const Uuid().v4()}${p.extension(source.path)}',
        ),
      );
      await source.copy(destination.path);

      if (!mounted) return;
      setState(() => _receiptPath = destination.path);
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.attachReceiptFailed ??
            'Gagal melampirkan struk',
      );
    }
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final expenseService = await LocalDatabaseService.shared.expenseService;
      final amount =
          CurrencyUtils.tryParseRupiah(_amountController.text) ?? 0.0;
      final notes = _notesController.text.trim();

      final expense =
          widget.expense?.copyWith(
            description: _descriptionController.text.trim(),
            amount: amount,
            category: _selectedCategory,
            expenseDate: _selectedDate,
            notes: notes.isEmpty ? null : notes,
            receiptPath: _receiptPath,
            isRecurring: _isRecurring,
            recurringIntervalDays: _recurringIntervalDays,
          ) ??
          Expense(
            id: const Uuid().v4(),
            description: _descriptionController.text.trim(),
            amount: amount,
            category: _selectedCategory,
            expenseDate: _selectedDate,
            notes: notes.isEmpty ? null : notes,
            dateCreated: DateTime.now(),
            receiptPath: _receiptPath,
            isRecurring: _isRecurring,
            recurringIntervalDays: _recurringIntervalDays,
          );

      if (widget.expense != null) {
        await expenseService.updateExpense(expense);
      } else {
        await expenseService.insertExpense(expense);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.expense != null
                  ? (AppLocalizations.of(context)?.expenseUpdated ??
                        'Pengeluaran berhasil diperbarui')
                  : (AppLocalizations.of(context)?.expenseAdded ??
                        'Pengeluaran berhasil ditambahkan'),
            ),
            backgroundColor: context.appColors.success,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.expenseSaveFailed ??
            'Gagal menyimpan pengeluaran',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.rent:
        return Colors.blue;
      case ExpenseCategory.utilities:
        return Colors.orange;
      case ExpenseCategory.salary:
        return Colors.green;
      case ExpenseCategory.supplies:
        return Colors.purple;
      case ExpenseCategory.marketing:
        return Colors.pink;
      case ExpenseCategory.maintenance:
        return Colors.brown;
      case ExpenseCategory.transportation:
        return Colors.teal;
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n?.backButtonTooltip ?? 'Kembali',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          widget.expense != null
              ? l10n?.editExpense ?? 'Edit Pengeluaran'
              : l10n?.addExpenseTitle ?? 'Tambah Pengeluaran',
        ),
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        backgroundColor: InventoryTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Description field
                        TextFormField(
                          controller: _descriptionController,
                          decoration: InputDecoration(
                            labelText: l10n?.descriptionLabel ?? 'Deskripsi',
                            hintText:
                                l10n?.expenseDescriptionHint ??
                                'Masukkan deskripsi pengeluaran',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.description),
                          ),
                          validator: ValidationUtils.validateName,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),

                        // Amount field
                        TextFormField(
                          key: const Key('expense-amount-field'),
                          controller: _amountController,
                          style: const TextStyle(
                            fontFeatures: _tabularFigures,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n?.amountLabel ?? 'Jumlah',
                            hintText: '0',
                            border: const OutlineInputBorder(),
                            prefixText: 'Rp ',
                            prefixStyle: const TextStyle(
                              fontFeatures: _tabularFigures,
                            ),
                            prefixIcon: const Icon(Icons.attach_money),
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: const [RupiahInputFormatter()],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n?.amountRequired ??
                                  'Jumlah harus diisi';
                            }
                            final amount = CurrencyUtils.tryParseRupiah(value);
                            if (amount == null || amount <= 0) {
                              return l10n?.amountMustBePositive ??
                                  'Jumlah harus lebih dari 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Category dropdown
                        DropdownButtonFormField<ExpenseCategory>(
                          initialValue: _selectedCategory,
                          decoration: InputDecoration(
                            labelText: l10n?.categoryLabel ?? 'Kategori',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.category),
                          ),
                          items: ExpenseCategory.values.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Row(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: _getCategoryColor(category),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(expenseCategoryLabel(category, l10n)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _selectedCategory = value;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        // Date picker
                        ListTile(
                          key: const Key('expense-date-field'),
                          title: Text(
                            l10n?.expenseDateTitle ?? 'Tanggal Pengeluaran',
                          ),
                          subtitle: Text(
                            DateFormat(
                              'dd MMMM yyyy',
                              'id_ID',
                            ).format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 15,
                              fontFeatures: _tabularFigures,
                            ),
                          ),
                          leading: Icon(AppIcons.expiryDate),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                          ),
                          onTap: _selectDate,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: context.appColors.border),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Notes field
                        TextFormField(
                          controller: _notesController,
                          decoration: InputDecoration(
                            labelText:
                                l10n?.notesOptional ?? 'Catatan (Opsional)',
                            hintText:
                                l10n?.expenseNotesHint ??
                                'Tambahkan catatan jika diperlukan',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.note),
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Receipt attachment
                        Material(
                          color: Colors.transparent,
                          child: ListTile(
                            key: const Key('expense-receipt-field'),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: context.appColors.border,
                              ),
                            ),
                            leading: Icon(
                              _receiptPath == null
                                  ? Icons.receipt_long_outlined
                                  : Icons.attachment,
                            ),
                            title: Text(
                              l10n?.receiptTitle ?? 'Struk / Bukti',
                            ),
                            subtitle: Text(
                              _receiptPath == null
                                  ? l10n?.noAttachment ?? 'Belum ada lampiran'
                                  : p.basename(_receiptPath!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: _receiptPath == null
                                ? TextButton(
                                    onPressed: _pickReceipt,
                                    child: Text(
                                      l10n?.attachReceipt ?? 'Lampirkan',
                                    ),
                                  )
                                : IconButton(
                                    tooltip:
                                        l10n?.removeAttachment ??
                                        'Hapus lampiran',
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () =>
                                        setState(() => _receiptPath = null),
                                  ),
                            onTap: _receiptPath == null ? _pickReceipt : null,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Recurring expense
                        SwitchListTile(
                          key: const Key('expense-recurring-field'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            l10n?.recurringExpensesTitle ??
                                'Pengeluaran Berulang',
                          ),
                          subtitle: Text(
                            l10n?.recurringHint ??
                                'Catat otomatis setiap periode selama biaya ini berjalan.',
                          ),
                          value: _isRecurring,
                          onChanged: (value) =>
                              setState(() => _isRecurring = value),
                        ),
                        if (_isRecurring)
                          DropdownButtonFormField<int>(
                            initialValue: _recurringIntervalDays,
                            decoration: InputDecoration(
                              labelText: l10n?.repeatEvery ?? 'Ulangi Setiap',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.event_repeat),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 7,
                                child: Text(
                                  l10n?.weekly7Days ?? 'Mingguan (7 hari)',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 30,
                                child: Text(
                                  l10n?.monthly30Days ?? 'Bulanan (30 hari)',
                                ),
                              ),
                              DropdownMenuItem(
                                value: 90,
                                child: Text(
                                  l10n?.quarterly90Days ??
                                      'Triwulan (90 hari)',
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _recurringIntervalDays = value);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Footer sama dengan form edit lain: Batal lalu Simpan di kanan.
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0D1B1A) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white12 : const Color(0xFFE5E7EB),
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                child: Row(
                  key: const Key('expense-form-footer'),
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      key: const Key('expense-cancel-button'),
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      child: Text(l10n?.cancel ?? 'Batal'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      key: const Key('expense-save-button'),
                      onPressed: _isSaving ? null : _saveExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: InventoryTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n?.save ?? 'Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
