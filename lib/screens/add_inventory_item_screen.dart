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
  }

  void _selectQuantityTextOnFocus() {
    if (_quantityFocusNode.hasFocus && _quantityController.text.isNotEmpty) {
      _quantityController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _quantityController.text.length,
      );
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

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.inventoryItem != null
              ? localizations?.editInventoryItem ?? 'Edit Inventory Item'
              : localizations?.addInventoryItem ?? 'Add Inventory Item',
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: localizations?.itemName ?? 'Item Name',
                  border: OutlineInputBorder(),
                ),
                validator: ValidationUtils.validateName,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: localizations?.description ?? 'Description',
                  border: OutlineInputBorder(),
                ),
                validator: ValidationUtils.validateDescription,
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      focusNode: _quantityFocusNode,
                      decoration: InputDecoration(
                        labelText: localizations?.quantity ?? 'Quantity',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: ValidationUtils.validateQuantity,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: InputDecoration(
                        labelText: localizations?.unit ?? 'Unit',
                        border: OutlineInputBorder(),
                      ),
                      items: _units
                          .map(
                            (unit) => DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedUnit = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              CurrencyTextFormField(
                controller: _costPerUnitController,
                label: localizations?.costPerUnit ?? 'Cost Per Unit',
                validator: ValidationUtils.validatePrice,
              ),
              SizedBox(height: 16),
              CheckboxListTile(
                title: Text('Jual sebagai Produk'),
                subtitle: Text(
                  'Centang jika item ini dapat dijual langsung sebagai produk',
                ),
                value: _sellAsProduct,
                onChanged: (value) {
                  setState(() {
                    _sellAsProduct = value ?? false;
                    if (!_sellAsProduct) {
                      _sellingPriceController.clear();
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              if (_sellAsProduct) ...[
                SizedBox(height: 8),
                CurrencyTextFormField(
                  controller: _sellingPriceController,
                  label:
                      localizations?.sellingPricePerUnit ??
                      'Selling Price Per Unit',
                  validator: _sellAsProduct
                      ? ValidationUtils.validatePrice
                      : null,
                ),
              ],
              SizedBox(height: 16),
              _isLoadingCategories
                  ? CircularProgressIndicator()
                  : CategoryDropdownFormField(
                      value: _selectedCategory,
                      categories: _categories,
                      type: 'inventory',
                      onAddCategory: _addNewCategory,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                    ),
              SizedBox(height: 16),
              TextFormField(
                controller: _lowStockThresholdController,
                decoration: InputDecoration(
                  labelText:
                      localizations?.lowStockThresholdLabel ??
                      'Low Stock Threshold',
                  border: OutlineInputBorder(),
                  hintText:
                      localizations?.lowStockThresholdHint ??
                      'Enter minimum quantity before alert',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => ValidationUtils.validatePositiveNumber(
                  value,
                  localizations?.lowStockThresholdLabel ??
                      'Low Stock Threshold',
                ),
              ),
              SizedBox(height: 16),
              // Expiry date field
              ListTile(
                title: Text(localizations?.expiryDate ?? 'Expiry Date'),
                subtitle: Text(
                  _expiryDate != null
                      ? localizations?.expiresOn(
                              _expiryDate!.day,
                              _expiryDate!.month,
                              _expiryDate!.year,
                            ) ??
                            'Expires: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                      : localizations?.noExpiryDateSet ?? 'No expiry date set',
                ),
                trailing: Icon(Icons.calendar_today),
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
              SizedBox(height: 16),
              CheckboxListTile(
                title: Text('Record as Expense'),
                subtitle: Text(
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
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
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
                        ? (item) => context.inventoryProvider
                              .updateInventoryItem(item)
                        : (item) =>
                              context.inventoryProvider.addInventoryItem(item),
                    successMessage: widget.inventoryItem != null
                        ? localizations?.inventoryItemUpdatedSuccessfully ??
                              'Inventory item updated successfully'
                        : localizations?.inventoryItemAddedSuccessfully ??
                              'Inventory item added successfully',
                  );

                  if (success &&
                      _recordAsExpense &&
                      widget.inventoryItem == null) {
                    // Create expense for new items only (not edits)
                    try {
                      final databaseService = LocalDatabaseService();
                      final expenseService =
                          await databaseService.expenseService;
                      final quantity = double.parse(_quantityController.text);
                      final costPerUnit = double.parse(
                        _costPerUnitController.text,
                      );
                      final expense = Expense(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        description:
                            'Inventory Purchase: $_nameController.text',
                        amount: quantity * costPerUnit,
                        category: ExpenseCategory.supplies,
                        expenseDate: DateTime.now(),
                        notes: 'Initial purchase: $quantity $_selectedUnit',
                        dateCreated: DateTime.now(),
                      );
                      await expenseService.insertExpense(expense);
                    } catch (e) {
                      // Log error but don't fail the operation
                      debugPrint('Failed to create expense: $e');
                    }
                  }

                  if (!context.mounted) return;
                  if (success) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  widget.inventoryItem != null
                      ? localizations?.updateItem ?? 'Update Item'
                      : localizations?.addItem ?? 'Add Item',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
