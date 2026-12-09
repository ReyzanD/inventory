import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../widgets/form_widgets.dart';
import '../utils/validation_utils.dart';
import '../utils/form_save_helper.dart';
import '../utils/provider_extensions.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../models/expense.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';

class AddInventoryItemScreen extends StatefulWidget {
  final InventoryItem? inventoryItem; // Make this optional for editing

  const AddInventoryItemScreen({super.key, this.inventoryItem});

  @override
  State<AddInventoryItemScreen> createState() => _AddInventoryItemScreenState();
}

class _AddInventoryItemScreenState extends State<AddInventoryItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _quantityController;
  final FocusNode _quantityFocusNode = FocusNode();
  late TextEditingController _costPerUnitController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _lowStockThresholdController;
  late TextEditingController _categoryController;

  late String _selectedUnit;
  late String _selectedCategory;
  DateTime? _expiryDate;
  bool _sellAsProduct = false;
  bool _recordAsExpense = false;

  /// Expense entry yang dibuat saat item ini pertama kali disimpan.
  /// Dipakai agar checkbox "Record as Expense" tetap tercentang saat edit dan
  /// bisa dibatalkan dengan menghapus expense tersebut.
  Expense? _linkedExpense;

  final List<String> _units = ['kg', 'g', 'mg', 'L', 'ml', 'pieces'];
  List<String> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();

    // Initialize controllers based on whether we're editing or adding a new item
    if (widget.inventoryItem != null) {
      // Editing existing item
      _nameController = TextEditingController(text: widget.inventoryItem!.name);
      _descriptionController = TextEditingController(
        text: widget.inventoryItem!.description,
      );
      _quantityController = TextEditingController(
        text: widget.inventoryItem!.quantity.toString(),
      );
      _costPerUnitController = TextEditingController(
        text: widget.inventoryItem!.costPerUnit.toString(),
      );
      _sellingPriceController = TextEditingController(
        text: widget.inventoryItem!.sellingPricePerUnit?.toString() ?? '',
      );
      _sellAsProduct = widget.inventoryItem!.sellingPricePerUnit != null;
      _lowStockThresholdController = TextEditingController(
        text: widget.inventoryItem!.lowStockThreshold.toString(),
      );
      _categoryController = TextEditingController(
        text: widget.inventoryItem!.category,
      );
      _selectedUnit = widget.inventoryItem!.unit;
      _selectedCategory = widget.inventoryItem!.category;
      _expiryDate = widget.inventoryItem!.expiryDate;
    } else {
      // Adding new item
      _nameController = TextEditingController();
      _descriptionController = TextEditingController();
      _quantityController = TextEditingController();
      _costPerUnitController = TextEditingController();
      _sellingPriceController = TextEditingController();
      _lowStockThresholdController = TextEditingController(text: '5');
      _categoryController = TextEditingController();
      _selectedUnit = 'kg';
      _selectedCategory = 'General';
      _expiryDate = null;
    }

    // Select the current quantity when the field gains focus so typing
    // replaces the existing value instead of appending to it.
    _quantityFocusNode.addListener(_selectQuantityTextOnFocus);

    if (widget.inventoryItem != null) {
      _loadLinkedExpense();
    }
  }

  void _selectQuantityTextOnFocus() {
    if (_quantityFocusNode.hasFocus && _quantityController.text.isNotEmpty) {
      _quantityController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _quantityController.text.length,
      );
    }
  }

  /// Cari expense yang tercatat untuk item ini.
  ///
  /// Expense lama hanya menyimpan nama item di deskripsi, sedangkan expense
  /// baru juga menyimpan ID di catatan. Keduanya tetap dikenali.
  Future<void> _loadLinkedExpense() async {
    final item = widget.inventoryItem;
    if (item == null) return;

    try {
      final databaseService = LocalDatabaseService();
      final expenseService = await databaseService.expenseService;
      final expenses = await expenseService.getAllExpenses();
      final matches = expenses.where((e) => _isLinkedExpense(e, item)).toList();
      if (!mounted) return;
      setState(() {
        _linkedExpense = matches.isEmpty ? null : matches.first;
        _recordAsExpense = matches.isNotEmpty;
      });
    } catch (e) {
      debugPrint('Failed to load linked expense: $e');
    }
  }

  bool _isLinkedExpense(Expense expense, InventoryItem item) {
    if (expense.category != ExpenseCategory.supplies) return false;
    final notes = expense.notes ?? '';
    if (notes.contains('inventoryItemId: ${item.id}')) return true;
    return expense.description == 'Inventory Purchase: ${item.name}' &&
        notes.startsWith('Initial purchase:');
  }

  /// Sinkronkan expense dengan pilihan checkbox saat menyimpan.
  ///
  /// Mencentang tanpa expense akan membuat entri baru; menghapus centang
  /// menghapus expense yang pernah dibuat sehingga bisa dibatalkan.
  Future<void> _syncExpense() async {
    try {
      final databaseService = LocalDatabaseService();
      final expenseService = await databaseService.expenseService;
      final item = widget.inventoryItem;
      final name = _nameController.text.trim();

      if (!_recordAsExpense) {
        final linked = _linkedExpense;
        if (linked != null) {
          await expenseService.deleteExpense(linked.id);
          _linkedExpense = null;
        }
        return;
      }

      final linked = _linkedExpense;
      if (linked != null) {
        // Jangan ubah nominal historis; cukup jaga deskripsi dan penanda ID
        // agar expense tetap bisa ditemukan saat item diganti namanya.
        final notes = linked.notes ?? '';
        final linkedNotes = notes.contains('inventoryItemId:')
            ? notes
            : '$notes${notes.isEmpty ? '' : ' | '}inventoryItemId: ${item!.id}';
        if (linked.description != 'Inventory Purchase: $name' ||
            linkedNotes != notes) {
          final updated = linked.copyWith(
            description: 'Inventory Purchase: $name',
            notes: linkedNotes,
          );
          await expenseService.updateExpense(updated);
          _linkedExpense = updated;
        }
        return;
      }

      final quantity = double.tryParse(_quantityController.text) ?? 0;
      final costPerUnit = double.tryParse(_costPerUnitController.text) ?? 0;
      final expense = Expense(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: 'Inventory Purchase: $name',
        amount: quantity * costPerUnit,
        category: ExpenseCategory.supplies,
        expenseDate: DateTime.now(),
        notes:
            'Initial purchase: $quantity $_selectedUnit'
            '${item != null ? ' | inventoryItemId: ${item.id}' : ''}',
        dateCreated: DateTime.now(),
      );
      await expenseService.insertExpense(expense);
      _linkedExpense = expense;
    } catch (e) {
      // Jangan gagalkan penyimpanan item hanya karena sinkronisasi expense.
      debugPrint('Failed to sync expense: $e');
    }
  }

  Future<void> _loadCategories() async {
    try {
      final dbService = LocalDatabaseService();
      final categoryService = await dbService.categoryService;
      final categories = await categoryService.getCategories('inventory');

      // Add default categories if empty
      if (categories.isEmpty) {
        _categories = [
          'General',
          'Food',
          'Beverages',
          'Electronics',
          'Clothing',
          'Other',
        ];
      } else {
        _categories = categories;
      }

      // Set default category if not set
      if (_selectedCategory.isEmpty ||
          !_categories.contains(_selectedCategory)) {
        _selectedCategory = _categories.isNotEmpty
            ? _categories.first
            : 'General';
      }

      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
      });
    } catch (e) {
      // Fallback to default categories
      _categories = [
        'General',
        'Food',
        'Beverages',
        'Electronics',
        'Clothing',
        'Other',
      ];
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  Future<void> _addNewCategory(String categoryName) async {
    try {
      final dbService = LocalDatabaseService();
      final categoryService = await dbService.categoryService;
      await categoryService.insertCategory(categoryName, 'inventory');
      await _loadCategories();

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          'Category "$categoryName" added successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: 'Failed to add category: ${e.toString()}',
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _quantityFocusNode.dispose();
    _costPerUnitController.dispose();
    _sellingPriceController.dispose();
    _lowStockThresholdController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveItem(
    BuildContext context,
    AppLocalizations? localizations,
  ) async {
    final success = await FormSaveHelper.saveInventoryItem(
      context: context,
      formKey: _formKey,
      existingItem: widget.inventoryItem,
      name: _nameController.text,
      description: _descriptionController.text,
      quantity: _quantityController.text,
      unit: _selectedUnit,
      costPerUnit: _costPerUnitController.text,
      sellingPrice: _sellingPriceController.text,
      category: _selectedCategory,
      lowStockThreshold: _lowStockThresholdController.text,
      expiryDate: _expiryDate,
      saveFunction: widget.inventoryItem != null
          ? (item) => context.inventoryProvider.updateInventoryItem(item)
          : (item) => context.inventoryProvider.addInventoryItem(item),
      successMessage: widget.inventoryItem != null
          ? localizations?.inventoryItemUpdatedSuccessfully ??
                'Inventory item updated successfully'
          : localizations?.inventoryItemAddedSuccessfully ??
                'Inventory item added successfully',
    );

    if (success) {
      await _syncExpense();
    }

    if (!context.mounted) return;
    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageHeader(
        title: widget.inventoryItem != null
            ? localizations?.editInventoryItem ?? 'Edit Bahan Inventori'
            : localizations?.addInventoryItem ?? 'Tambah Bahan Inventori',
        subtitle: 'Lengkapi informasi bahan dan pengaturan stok.',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Form(
            key: _formKey,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 880;
                final general = _buildGeneralSection(localizations);
                final stock = _buildStockSection(localizations);
                final classification = _buildClassificationSection(
                  localizations,
                );
                final options = _buildOptionsSection();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                general,
                                const SizedBox(height: 24),
                                classification,
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Column(
                              children: [
                                stock,
                                const SizedBox(height: 24),
                                options,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      general,
                      const SizedBox(height: 24),
                      stock,
                      const SizedBox(height: 24),
                      classification,
                      const SizedBox(height: 24),
                      options,
                    ],
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(localizations?.cancel ?? 'Batal'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _saveItem(context, localizations),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 16,
                            ),
                          ),
                          child: Text(
                            widget.inventoryItem != null
                                ? 'Simpan Perubahan'
                                : 'Simpan Bahan',
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralSection(AppLocalizations? localizations) {
    return _FormSection(
      title: 'Informasi Bahan',
      subtitle: 'Nama dan deskripsi yang tampil di daftar inventori.',
      icon: Icons.inventory_2_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: localizations?.itemName ?? 'Nama Bahan',
              border: const OutlineInputBorder(),
            ),
            validator: ValidationUtils.validateName,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: localizations?.description ?? 'Deskripsi',
              border: const OutlineInputBorder(),
            ),
            minLines: 2,
            maxLines: 4,
            validator: ValidationUtils.validateDescription,
          ),
        ],
      ),
    );
  }

  Widget _buildStockSection(AppLocalizations? localizations) {
    return _FormSection(
      title: 'Stok & Harga',
      subtitle: 'Jumlah stok saat ini dan harga modal per satuan.',
      icon: Icons.payments_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _quantityController,
                  focusNode: _quantityFocusNode,
                  decoration: InputDecoration(
                    labelText: localizations?.quantity ?? 'Jumlah',
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: ValidationUtils.validateQuantity,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedUnit,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: localizations?.unit ?? 'Satuan',
                    border: const OutlineInputBorder(),
                  ),
                  items: _units
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedUnit = value;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CurrencyTextFormField(
            controller: _costPerUnitController,
            label: localizations?.costPerUnit ?? 'Harga Modal per Satuan',
            validator: ValidationUtils.validatePrice,
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            title: const Text('Jual sebagai Produk'),
            subtitle: const Text(
              'Centang jika item ini dapat dijual langsung sebagai produk',
            ),
            value: _sellAsProduct,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (value) {
              setState(() {
                _sellAsProduct = value ?? false;
                if (!_sellAsProduct) {
                  _sellingPriceController.clear();
                }
              });
            },
          ),
          if (_sellAsProduct)
            CurrencyTextFormField(
              controller: _sellingPriceController,
              label:
                  localizations?.sellingPricePerUnit ?? 'Harga Jual per Satuan',
              validator: _sellAsProduct ? ValidationUtils.validatePrice : null,
            ),
        ],
      ),
    );
  }

  Widget _buildClassificationSection(AppLocalizations? localizations) {
    return _FormSection(
      title: 'Klasifikasi & Peringatan',
      subtitle: 'Kategori, batas stok minimum, dan masa kedaluwarsa.',
      icon: Icons.category_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isLoadingCategories)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            CategoryDropdownFormField(
              value: _selectedCategory,
              categories: _categories,
              type: 'inventory',
              onAddCategory: _addNewCategory,
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lowStockThresholdController,
            decoration: InputDecoration(
              labelText:
                  localizations?.lowStockThresholdLabel ?? 'Batas Stok Minimum',
              border: const OutlineInputBorder(),
              hintText:
                  localizations?.lowStockThresholdHint ??
                  'Batas peringatan stok menipis',
            ),
            keyboardType: TextInputType.number,
            validator: (value) => ValidationUtils.validatePositiveNumber(
              value,
              localizations?.lowStockThresholdLabel ?? 'Batas Stok Minimum',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(localizations?.expiryDate ?? 'Tanggal Kedaluwarsa'),
            subtitle: Text(
              _expiryDate != null
                  ? localizations?.expiresOn(
                          _expiryDate!.day,
                          _expiryDate!.month,
                          _expiryDate!.year,
                        ) ??
                        'Kedaluwarsa: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                  : localizations?.noExpiryDateSet ??
                        'Belum ada tanggal kedaluwarsa',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _expiryDate ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setState(() {
                  _expiryDate = picked;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsSection() {
    return _FormSection(
      title: 'Pencatatan',
      subtitle: 'Opsi pencatatan tambahan untuk bahan ini.',
      icon: Icons.receipt_long_outlined,
      child: CheckboxListTile(
        title: const Text('Record as Expense'),
        subtitle: const Text(
          'Automatically create expense entry for this purchase',
        ),
        value: _recordAsExpense,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (value) {
          setState(() {
            _recordAsExpense = value ?? false;
          });
        },
      ),
    );
  }
}

/// Bagian formulir dengan judul, deskripsi, dan kartu isi.
class _FormSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const _FormSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ],
    );
  }
}
