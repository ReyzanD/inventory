import 'package:flutter/material.dart';
import '../constants.dart';
import '../themes/app_colors.dart';
import '../models/inventory_item.dart';
import '../widgets/form_widgets.dart';
import '../utils/validation_utils.dart';
import '../utils/form_save_helper.dart';
import '../utils/form_preview_utils.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import '../utils/provider_extensions.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/settings_service.dart';
import '../models/expense.dart';
import '../models/supplier.dart';
import '../utils/error_handler.dart';
import '../utils/unit_format.dart';
import '../themes/app_theme.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class AddInventoryItemScreen extends StatefulWidget {
  final InventoryItem? inventoryItem; // Make this optional for editing

  /// Optional category loader, injectable for tests and previews.
  final Future<List<String>> Function()? loadCategories;

  const AddInventoryItemScreen({
    super.key,
    this.inventoryItem,
    this.loadCategories,
  });

  @override
  State<AddInventoryItemScreen> createState() => _AddInventoryItemScreenState();
}

class _AddInventoryItemScreenState extends State<AddInventoryItemScreen> {
  static const double _contentMaxWidth = 820;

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
  /// Dipakai agar checkbox "Catat sebagai Pengeluaran" tetap tercentang saat
  /// edit dan bisa dibatalkan dengan menghapus expense tersebut.
  Expense? _linkedExpense;

  final List<String> _units = ['kg', 'g', 'mg', 'L', 'ml', 'pcs'];
  List<String> _categories = [];
  bool _isLoadingCategories = true;

  List<Supplier> _suppliers = [];
  String? _selectedSupplierId;
  bool _isLoadingSuppliers = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadSuppliers();

    // Initialize controllers based on whether we're editing or adding a new item
    if (widget.inventoryItem != null) {
      // Editing existing item
      _nameController = TextEditingController(text: widget.inventoryItem!.name);
      _descriptionController = TextEditingController(
        text: widget.inventoryItem!.description,
      );
      _quantityController = TextEditingController(
        text: editableNumber(widget.inventoryItem!.quantity),
      );
      _costPerUnitController = TextEditingController(
        text: editableRupiah(widget.inventoryItem!.costPerUnit),
      );
      _sellingPriceController = TextEditingController(
        text: widget.inventoryItem!.sellingPricePerUnit != null
            ? editableRupiah(widget.inventoryItem!.sellingPricePerUnit!)
            : '',
      );
      _sellAsProduct = widget.inventoryItem!.sellingPricePerUnit != null;
      _lowStockThresholdController = TextEditingController(
        text: editableNumber(widget.inventoryItem!.lowStockThreshold),
      );
      _categoryController = TextEditingController(
        text: widget.inventoryItem!.category,
      );
      _selectedUnit = formatUnitLabel(widget.inventoryItem!.unit);
      _selectedCategory = widget.inventoryItem!.category;
      _expiryDate = widget.inventoryItem!.expiryDate;
      _selectedSupplierId = widget.inventoryItem!.supplierId;
    } else {
      // Adding new item
      _nameController = TextEditingController();
      _descriptionController = TextEditingController();
      _quantityController = TextEditingController();
      _costPerUnitController = TextEditingController();
      _sellingPriceController = TextEditingController();
      _lowStockThresholdController = TextEditingController(
        text: editableNumber(AppConstants.defaultLowStockThreshold),
      );
      _categoryController = TextEditingController();
      _selectedUnit = 'kg';
      _selectedCategory = 'Umum';
      _expiryDate = null;
      _selectedSupplierId = null;
    }

    // Select the current quantity when the field gains focus so typing
    // replaces the existing value instead of appending to it.
    _quantityFocusNode.addListener(_selectQuantityTextOnFocus);

    if (widget.inventoryItem != null) {
      _loadLinkedExpense();
    } else {
      _loadDefaultLowStockThreshold();
    }
  }

  /// Item baru memakai batas stok rendah dari pengaturan, bukan angka 5 yang
  /// ditulis mati di form. Bila pengaturan gagal dibaca, nilai bawaan tetap
  /// dipakai agar form tidak kosong.
  Future<void> _loadDefaultLowStockThreshold() async {
    try {
      final settings = await SettingsService().loadSettings();
      if (!mounted) return;
      final defaultText = editableNumber(AppConstants.defaultLowStockThreshold);
      if (_lowStockThresholdController.text.trim() != defaultText) return;
      setState(() {
        _lowStockThresholdController.text = editableNumber(
          settings.defaultLowStockThreshold,
        );
      });
    } catch (e) {
      debugPrint('Gagal memuat batas stok rendah: $e');
    }
  }

  /// Muat supplier aktif untuk pilihan pemasok item.
  ///
  /// Gagal memuat supplier tidak boleh menghalangi penyimpanan item: pilihan
  /// pemasok hanya pelengkap, jadi daftar kosong dibiarkan apa adanya.
  Future<void> _loadSuppliers() async {
    try {
      final suppliers = await LocalDatabaseService.shared.getAllSuppliers();
      if (!mounted) return;
      setState(() {
        _suppliers = suppliers.where((supplier) => supplier.isActive).toList();
        _isLoadingSuppliers = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat supplier: $e');
      if (!mounted) return;
      setState(() => _isLoadingSuppliers = false);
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
      final databaseService = LocalDatabaseService.shared;
      final expenseService = await databaseService.expenseService;
      final expenses = await expenseService.getAllExpenses();
      var matches = expenses.where((e) => _isLinkedExpense(e, item)).toList();

      // Expense dari build lama hanya punya teks pembelian, belum ID item.
      // Simpan kaitannya sekarang supaya tidak perlu ditebak lagi.
      if (matches.isNotEmpty && matches.first.inventoryItemId != item.id) {
        final linked = matches.first.copyWith(inventoryItemId: item.id);
        try {
          await expenseService.updateExpense(linked);
          matches = [linked, ...matches.skip(1)];
        } catch (e) {
          debugPrint('Gagal menautkan pengeluaran lama: $e');
        }
      }

      if (!mounted) return;
      setState(() {
        _linkedExpense = matches.isEmpty ? null : matches.first;
        _recordAsExpense = matches.isNotEmpty;
      });
    } catch (e) {
      debugPrint('Gagal memuat pengeluaran terkait: $e');
    }
  }

  bool _isLinkedExpense(Expense expense, InventoryItem item) {
    // Kaitan eksplisit dari kolom inventoryItemId selalu menang.
    if (expense.inventoryItemId == item.id) return true;
    if (expense.category != ExpenseCategory.supplies) return false;

    final notes = (expense.notes ?? '').toLowerCase();
    final description = expense.description.toLowerCase();
    final itemName = item.name.trim().toLowerCase();

    // Expense baru menyimpan ID item di catatan, jadi kaitannya pasti.
    if (notes.contains('inventoryitemid: ${item.id}'.toLowerCase())) {
      return true;
    }

    if (itemName.isEmpty) return false;

    // Build lama menulis template tetap ("Inventory Purchase: <nama>" /
    // "Pembelian Inventori: <nama>") dengan catatan "Initial purchase:" /
    // "Pembelian awal:". Cocokkan penanda catatan + nama item, bukan string
    // persis, supaya pembelian yang dibuat sebelum pembaruan tetap terbaca
    // dan centangnya bisa dibatalkan (yang menghapus expense-nya).
    final hasInitialPurchaseNote =
        notes.contains('initial purchase:') ||
        notes.contains('pembelian awal:');
    final looksLikePurchase =
        description.contains('inventory purchase') ||
        description.contains('pembelian inventori');

    return description.contains(itemName) &&
        (hasInitialPurchaseNote || looksLikePurchase);
  }

  /// Sinkronkan expense dengan pilihan checkbox saat menyimpan.
  ///
  /// Mencentang tanpa expense akan membuat entri baru; menghapus centang
  /// menghapus expense yang pernah dibuat sehingga bisa dibatalkan.
  Future<void> _syncExpense() async {
    try {
      final databaseService = LocalDatabaseService.shared;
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
        if (linked.description != 'Pembelian Inventori: $name' ||
            linkedNotes != notes) {
          final updated = linked.copyWith(
            description: 'Pembelian Inventori: $name',
            notes: linkedNotes,
          );
          await expenseService.updateExpense(updated);
          _linkedExpense = updated;
        }
        return;
      }

      // Jangan buat entri ganda: kalau expense pembelian item ini ternyata
      // sudah ada tetapi tidak terdeteksi saat layar dibuka, adopsi yang ada.
      if (item != null) {
        final existing = (await expenseService.getAllExpenses())
            .where((e) => _isLinkedExpense(e, item))
            .toList();
        if (existing.isNotEmpty) {
          _linkedExpense = existing.first;
          return;
        }
      }

      final quantity = _quantityValue;
      final costPerUnit = _costPerUnitValue;
      final expense = Expense(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: 'Pembelian Inventori: $name',
        amount: quantity * costPerUnit,
        category: ExpenseCategory.supplies,
        expenseDate: DateTime.now(),
        notes:
            'Pembelian awal: $quantity $_selectedUnit'
            '${item != null ? ' | inventoryItemId: ${item.id}' : ''}',
        dateCreated: DateTime.now(),
        inventoryItemId: item?.id,
      );
      await expenseService.insertExpense(expense);
      _linkedExpense = expense;
    } catch (e) {
      // Jangan gagalkan penyimpanan item hanya karena sinkronisasi expense.
      debugPrint('Gagal menyinkronkan pengeluaran: $e');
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

  Future<void> _loadCategories() async {
    List<String> categories;
    try {
      if (widget.loadCategories != null) {
        categories = await widget.loadCategories!();
      } else {
        final dbService = LocalDatabaseService.shared;
        final categoryService = await dbService.categoryService;
        categories = await categoryService.getCategories('inventory');
      }
    } catch (_) {
      categories = [];
    }

    if (!mounted) return;

    final resolved = categories.isEmpty
        ? List<String>.of(kDefaultCategoryNames)
        : List<String>.of(categories);

    // Keep the stored category of an edited item selectable even when it is
    // not part of the loaded list (for example legacy English names).
    final existingCategory = widget.inventoryItem?.category;
    if (existingCategory != null &&
        existingCategory.isNotEmpty &&
        !resolved.contains(existingCategory)) {
      resolved.insert(0, existingCategory);
    }

    setState(() {
      _categories = resolved;
      if (_selectedCategory.isEmpty ||
          !_categories.contains(_selectedCategory)) {
        _selectedCategory = _categories.first;
      }
      _isLoadingCategories = false;
    });
  }

  Future<void> _addNewCategory(String categoryName) async {
    try {
      final dbService = LocalDatabaseService.shared;
      final categoryService = await dbService.categoryService;
      await categoryService.insertCategory(categoryName, 'inventory');
      await _loadCategories();

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          'Kategori "$categoryName" berhasil ditambahkan',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: 'Gagal menambahkan kategori: ${e.toString()}',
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

  double get _quantityValue =>
      double.tryParse(_quantityController.text.trim().replaceAll(',', '.')) ??
      0;

  double get _costPerUnitValue =>
      CurrencyUtils.tryParseRupiah(_costPerUnitController.text) ?? 0;

  double get _sellingPriceValue =>
      CurrencyUtils.tryParseRupiah(_sellingPriceController.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: localizations?.backButtonTooltip ?? 'Kembali',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          widget.inventoryItem != null
              ? localizations?.editInventoryItem ?? 'Edit Item Inventori'
              : localizations?.addInventoryItem ?? 'Tambah Item Inventori',
        ),
        backgroundColor: InventoryTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                  child: SizedBox(
                    key: const Key('inventory-form-container'),
                    width: double.infinity,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('inventory-name-field'),
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: localizations?.itemName ?? 'Nama Item',
                              border: const OutlineInputBorder(),
                            ),
                            validator: ValidationUtils.validateName,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: const Key('inventory-description-field'),
                            controller: _descriptionController,
                            decoration: InputDecoration(
                              labelText:
                                  localizations?.description ?? 'Deskripsi',
                              hintText:
                                  localizations?.inventoryDescriptionHint ??
                                  'Contoh: kopi sangrai kemasan 1 kg',
                              border: const OutlineInputBorder(),
                            ),
                            minLines: 1,
                            maxLines: 3,
                            validator: ValidationUtils.validateDescription,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _isLoadingCategories
                                    ? const _FieldPlaceholder()
                                    : CategoryDropdownFormField(
                                        key: const Key(
                                          'inventory-category-field',
                                        ),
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
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  key: const Key('inventory-low-stock-field'),
                                  controller: _lowStockThresholdController,
                                  decoration: InputDecoration(
                                    labelText:
                                        localizations?.lowStockThresholdLabel ??
                                        'Batas Stok Rendah',
                                    border: const OutlineInputBorder(),
                                    hintText:
                                        localizations?.lowStockThresholdHint ??
                                        'Batas minimum sebelum peringatan',
                                  ),
                                  style: const TextStyle(
                                    fontFeatures: _tabularFigures,
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  validator: (value) =>
                                      ValidationUtils.validatePositiveNumber(
                                        value,
                                        localizations?.lowStockThresholdLabel ??
                                            'Batas Stok Rendah',
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildSupplierField(),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  key: const Key('inventory-quantity-field'),
                                  controller: _quantityController,
                                  focusNode: _quantityFocusNode,
                                  style: const TextStyle(
                                    fontFeatures: _tabularFigures,
                                  ),
                                  decoration: InputDecoration(
                                    labelText:
                                        localizations?.quantity ?? 'Jumlah',
                                    border: const OutlineInputBorder(),
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  validator: ValidationUtils.validateQuantity,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: UnitDropdownFormField(
                                  key: const Key('inventory-unit-field'),
                                  value: _selectedUnit,
                                  units: _units.contains(_selectedUnit)
                                      ? _units
                                      : [..._units, _selectedUnit],
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setState(() {
                                      _selectedUnit = value;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 3,
                                child: CurrencyTextFormField(
                                  key: const Key('inventory-cost-field'),
                                  controller: _costPerUnitController,
                                  label:
                                      localizations?.costPerUnit ??
                                      'Biaya per Satuan',
                                  validator: ValidationUtils.validatePrice,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              localizations?.totalStockValueLabel(
                                    CurrencyUtils.formatRupiah(
                                      calculateStockValue(
                                        _quantityValue,
                                        _costPerUnitValue,
                                      ),
                                    ),
                                  ) ??
                                  'Total Nilai Stok: '
                                      '${CurrencyUtils.formatRupiah(calculateStockValue(_quantityValue, _costPerUnitValue))}',
                              key: const Key('inventory-total-stock-value'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: context.appColors.success,
                                fontFeatures: _tabularFigures,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          CheckboxListTile(
                            key: const Key('inventory-sell-as-product'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              localizations?.sellAsProductLabel ??
                                  'Jual sebagai Produk',
                            ),
                            subtitle: Text(
                              localizations?.sellAsProductHint ??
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
                            const SizedBox(height: 8),
                            _buildSellingPriceRow(isDark),
                          ],
                          const SizedBox(height: 8),
                          ListTile(
                            key: const Key('inventory-expiry-tile'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              localizations?.expiryDate ??
                                  'Tanggal Kadaluarsa',
                            ),
                            subtitle: Text(
                              _expiryDate != null
                                  ? localizations?.expiresOn(
                                          _expiryDate!.day,
                                          _expiryDate!.month,
                                          _expiryDate!.year,
                                        ) ??
                                        'Kadaluarsa: ${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                                  : localizations?.noExpiryDateSet ??
                                        'Tidak ada tanggal kadaluarsa yang ditetapkan',
                              style: const TextStyle(
                                fontFeatures: _tabularFigures,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_expiryDate != null)
                                  IconButton(
                                    key: const Key('inventory-expiry-clear'),
                                    icon: const Icon(Icons.close, size: 20),
                                    tooltip:
                                        localizations?.clearExpiryDateTooltip ??
                                        'Hapus tanggal kadaluarsa',
                                    onPressed: () =>
                                        setState(() => _expiryDate = null),
                                  ),
                                const Icon(Icons.calendar_today),
                              ],
                            ),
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
                          const SizedBox(height: 8),
                          CheckboxListTile(
                            key: const Key('inventory-record-as-expense'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              localizations?.recordAsExpenseTitle ??
                                  'Catat sebagai Pengeluaran',
                            ),
                            subtitle: Text(
                              localizations?.recordAsExpenseHint ??
                                  'Otomatis buat catatan pengeluaran untuk pembelian stok ini',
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
                ),
              ),
            ),
          ),
          _buildFooter(localizations, isDark),
        ],
      ),
    );
  }

  Widget _buildSellingPriceRow(bool isDark) {
    final cost = _costPerUnitValue;
    final sellingPrice = _sellingPriceValue;
    final margin = calculateProfitMarginPercent(
      sellingPrice: sellingPrice,
      cost: cost,
    );
    final isLoss = sellingPrice < cost;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CurrencyTextFormField(
          key: const Key('inventory-selling-price-field'),
          controller: _sellingPriceController,
          label:
              AppLocalizations.of(context)?.sellingPricePerUnit ??
              'Harga Jual per Satuan',
          validator: ValidationUtils.validatePrice,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Text(
          'Margin keuntungan: ${margin.toStringAsFixed(2)}%',
          key: const Key('inventory-margin-preview'),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isLoss
                ? context.appColors.danger
                : context.appColors.success,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(AppLocalizations? localizations, bool isDark) {
    final surface = context.appColors.surface;
    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: context.appColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
          child: SizedBox(
            width: double.infinity,
            child: Row(
              key: const Key('inventory-form-footer'),
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  key: const Key('inventory-cancel-button'),
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(localizations?.cancel ?? 'Batal'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  key: const Key('inventory-save-button'),
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: InventoryTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                  ),
                  child: Text(
                    widget.inventoryItem != null
                        ? (localizations?.updateItem ?? 'Perbarui Item')
                        : (localizations?.saveItem ?? 'Simpan Item'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Pilihan pemasok untuk item ini.
  ///
  /// Supplier yang sedang terpasang tetap ditampilkan walau statusnya sudah
  /// nonaktif, supaya nilai dropdown tidak menunjuk opsi yang tidak ada.
  Widget _buildSupplierField() {
    final l10n = AppLocalizations.of(context);
    final options = <Supplier>[
      ..._suppliers.where(
        (supplier) => supplier.isActive || supplier.id == _selectedSupplierId,
      ),
    ];

    return DropdownButtonFormField<String?>(
      key: const Key('inventory-supplier-field'),
      initialValue: _selectedSupplierId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n?.supplierTitle ?? 'Supplier',
        border: const OutlineInputBorder(),
        hintText: _isLoadingSuppliers
            ? (l10n?.loadingSuppliers ?? 'Memuat supplier...')
            : (l10n?.notSetLabel ?? 'Belum diatur'),
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(l10n?.withoutSupplierLabel ?? 'Tanpa supplier'),
        ),
        ...options.map(
          (supplier) => DropdownMenuItem<String?>(
            value: supplier.id,
            child: Text(supplier.name),
          ),
        ),
      ],
      onChanged: (value) => setState(() => _selectedSupplierId = value),
    );
  }

  Future<void> _save() async {
    final localizations = AppLocalizations.of(context);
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
      supplierId: _selectedSupplierId,
      saveFunction: widget.inventoryItem != null
          ? (item) => context.inventoryProvider.updateInventoryItem(item)
          : (item) => context.inventoryProvider.addInventoryItem(item),
      successMessage: widget.inventoryItem != null
          ? localizations?.inventoryItemUpdatedSuccessfully ??
                'Item inventori berhasil diperbarui'
          : localizations?.inventoryItemAddedSuccessfully ??
                'Item inventori berhasil ditambahkan',
    );

    if (success) {
      await _syncExpense();
    }

    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
    }
  }
}

class _FieldPlaceholder extends StatelessWidget {
  const _FieldPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 56,
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}
