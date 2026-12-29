import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/product.dart';
import '../widgets/form_widgets.dart';
import '../widgets/product_components_widget.dart';
import '../widgets/product_variants_widget.dart';
import '../widgets/product_addons_widget.dart';
import '../utils/validation_utils.dart';
import '../utils/form_preview_utils.dart';
import '../utils/currency_utils.dart';
import '../models/product_variant.dart';
import '../models/product_addon.dart';
import '../utils/error_handler.dart';
import '../widgets/product/product_photo_field.dart';
import '../utils/form_save_helper.dart';
import '../utils/rupiah_input_formatter.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../themes/app_theme.dart';
import 'package:uuid/uuid.dart';
import '../themes/app_colors.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // Make product optional for editing
  final String? prefilledBarcode; // Optional barcode to pre-fill
  final bool fromPosApp; // Indicates if called from POS app (Android)

  /// Optional category loader, injectable for tests and previews.
  final Future<List<String>> Function()? loadCategories;

  const AddProductScreen({
    super.key,
    this.product,
    this.prefilledBarcode,
    this.fromPosApp = false, // Default to false (inventory app)
    this.loadCategories,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const double _contentMaxWidth = 640;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _categoryController;
  late TextEditingController _barcodeController;

  late String _selectedCategory;
  List<String> _categories = [];
  bool _isLoadingCategories = true;

  /// Path foto produk di perangkat ini; kosong berarti tanpa foto.
  String _photoPath = '';

  // For product components
  late List<ProductComponent> _components;
  // For product variants
  late List<ProductVariant> _variants;
  // For product add-ons
  late List<ProductAddOn> _addOns;
  // Product ID (generated for new products)
  late String _productId;

  @override
  void initState() {
    super.initState();
    _loadCategories();

    // Initialize values based on whether we're editing or creating
    if (widget.product != null) {
      // Editing existing product
      _nameController = TextEditingController(text: widget.product!.name);
      _descriptionController = TextEditingController(
        text: widget.product!.description,
      );
      _sellingPriceController = TextEditingController(
        text: editableRupiah(widget.product!.sellingPrice),
      );
      _categoryController = TextEditingController(
        text: widget.product!.category,
      );
      _barcodeController = TextEditingController(
        text: widget.product!.barcode ?? '',
      );
      _selectedCategory = widget.product!.category;
      _photoPath = widget.product!.photoPath;
      _components = List.from(widget.product!.components);
      _variants = List.from(widget.product!.variants);
      _addOns = List.from(widget.product!.addOns);
      _productId = widget.product!.id;
    } else {
      // Creating new product - generate ID upfront for variants/add-ons
      _productId = Uuid().v4();
      _nameController = TextEditingController();
      _descriptionController = TextEditingController();
      _sellingPriceController = TextEditingController();
      _categoryController = TextEditingController();
      _barcodeController = TextEditingController(
        text: widget.prefilledBarcode ?? '',
      );
      _selectedCategory = 'Umum';
      _components = [];
      _variants = [];
      _addOns = [];
    }
  }

  /// Produk boleh memakai nama yang sama; beri tahu pengguna supaya tidak
  /// mengira entri keduanya tidak tersimpan.
  bool _isDuplicateName(InventoryProvider provider) {
    final name = _nameController.text.trim().toLowerCase();
    if (name.isEmpty) return false;
    return [...provider.products, ...provider.archivedProducts].any(
      (p) => p.id != widget.product?.id && p.name.trim().toLowerCase() == name,
    );
  }

  Future<void> _loadCategories() async {
    List<String> categories;
    try {
      if (widget.loadCategories != null) {
        categories = await widget.loadCategories!();
      } else {
        final dbService = LocalDatabaseService.shared;
        final categoryService = await dbService.categoryService;
        categories = await categoryService.getCategories('product');
      }
    } catch (_) {
      categories = [];
    }

    if (!mounted) return;

    final resolved = categories.isEmpty
        ? List<String>.of(kDefaultCategoryNames)
        : List<String>.of(categories);

    // Keep the stored category of an edited product selectable even when it is
    // not part of the loaded list (for example legacy English names).
    final existingCategory = widget.product?.category;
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
      await categoryService.insertCategory(categoryName, 'product');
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

  double get _sellingPriceValue =>
      CurrencyUtils.tryParseRupiah(_sellingPriceController.text) ?? 0;



  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _sellingPriceController.dispose();
    _categoryController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product != null
              ? localizations?.editProduct ?? 'Edit Produk'
              : localizations?.createProduct ?? 'Buat Produk',
        ),
        backgroundColor: InventoryTheme.drawerHeader,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              // Extra bottom room keeps the fixed footer from covering the
              // "Komponen yang Dipilih" list, variants, and add-on rows.
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 160),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _contentMaxWidth),
                  child: SizedBox(
                    key: const Key('product-form-container'),
                    width: double.infinity,
                    child: Form(
                      key: _formKey,
                      child: Consumer<InventoryProvider>(
                        builder: (context, provider, child) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                key: const Key('product-name-field'),
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText:
                                      localizations?.productName ??
                                      'Nama Produk',
                                  border: const OutlineInputBorder(),
                                ),
                                validator: ValidationUtils.validateName,
                                onChanged: (_) => setState(() {}),
                              ),
                              if (_isDuplicateName(provider))
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 6,
                                    left: 4,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 15,
                                        color: context.appColors.warning,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          localizations?.duplicateProductNameHint ??
                                              'Nama ini sudah dipakai produk lain. '
                                                  'Produk baru tetap disimpan sebagai '
                                                  'entri terpisah.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: context.appColors.warning,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('product-description-field'),
                                controller: _descriptionController,
                                decoration: InputDecoration(
                                  labelText:
                                      localizations?.description ?? 'Deskripsi',
                                  hintText:
                                      localizations?.hintOptional ?? 'Opsional',
                                  border: const OutlineInputBorder(),
                                ),
                                minLines: 1,
                                maxLines: 3,
                                validator: ValidationUtils.validateDescription,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: CurrencyTextFormField(
                                      key: const Key(
                                        'product-selling-price-field',
                                      ),
                                      controller: _sellingPriceController,
                                      label:
                                          localizations?.sellingPrice ??
                                          'Harga Jual',
                                      validator: ValidationUtils.validatePrice,
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _isLoadingCategories
                                        ? const SizedBox(
                                            height: 56,
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          )
                                        : CategoryDropdownFormField(
                                            key: const Key(
                                              'product-category-field',
                                            ),
                                            value: _selectedCategory,
                                            categories: _categories,
                                            type: 'product',
                                            onAddCategory: _addNewCategory,
                                            onChanged: (value) {
                                              if (value == null) return;
                                              setState(() {
                                                _selectedCategory = value;
                                              });
                                            },
                                          ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('product-barcode-field'),
                                controller: _barcodeController,
                                decoration: InputDecoration(
                                  labelText:
                                      localizations?.barcodeOptional ??
                                      'Barcode (Opsional)',
                                  hintText:
                                      localizations?.barcodeEntryHint ??
                                      'Masukkan atau pindai barcode',
                                  border: const OutlineInputBorder(),
                                  prefixIcon: const Icon(Icons.qr_code),
                                ),
                              ),
                              const SizedBox(height: 14),
                              ProductPhotoField(
                                productId: _productId,
                                photoPath: _photoPath,
                                onChanged: (path) =>
                                    setState(() => _photoPath = path),
                              ),
                              const SizedBox(height: 14),
                              _buildHppCard(provider, isDark),
                              const SizedBox(height: 14),
                              Text(
                                localizations?.productComponents ??
                                    'Komponen Produk',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ProductComponentsWidget(
                                components: _components,
                                onComponentsChanged: (newComponents) {
                                  setState(() {
                                    _components = newComponents;
                                  });
                                },
                              ),
                              if (_components.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text(
                                  localizations?.selectedComponents ??
                                      'Komponen yang Dipilih',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ProductComponentsList(
                                  components: _components,
                                  onComponentUpdated:
                                      (index, updatedComponent) {
                                        setState(() {
                                          _components[index] = updatedComponent;
                                        });
                                      },
                                  onComponentRemoved: (index) {
                                    setState(() {
                                      _components.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                              const SizedBox(height: 14),
                              ProductVariantsWidget(
                                variants: _variants,
                                onVariantsChanged: (newVariants) {
                                  setState(() {
                                    _variants = newVariants;
                                  });
                                },
                                productId: _productId,
                              ),
                              const SizedBox(height: 14),
                              ProductAddOnsWidget(
                                addOns: _addOns,
                                onAddOnsChanged: (newAddOns) {
                                  setState(() {
                                    _addOns = newAddOns;
                                  });
                                },
                                productId: _productId,
                              ),
                            ],
                          );
                        },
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

  Widget _buildHppCard(InventoryProvider provider, bool isDark) {
    final inventoryById = {
      for (final item in provider.inventoryItems) item.id: item,
    };
    final hpp = calculateRecipeHpp(
      components: _components,
      inventoryById: inventoryById,
    );
    final sellingPrice = _sellingPriceValue;
    final profit = sellingPrice - hpp;
    // Markup dihitung dari HPP; margin kotor dihitung dari harga jual, sama
    // seperti kolom "Margin" di tabel Produk.
    final markupPercent = calculateProfitMarginPercent(
      sellingPrice: sellingPrice,
      cost: hpp,
    );
    final grossMarginPercent = sellingPrice > 0
        ? (profit / sellingPrice) * 100
        : 0.0;
    final isLoss = profit < 0;
    final profitColor = isLoss
        ? context.appColors.danger
        : context.appColors.success;

    final l10n = AppLocalizations.of(context);
    final warning = _components.isEmpty
        ? l10n?.recipeEmptyWarning ??
              'Resep belum diisi. Tambahkan minimal satu bahan agar HPP terhitung.'
        : hpp <= 0
        ? l10n?.recipeZeroHppWarning ??
              'HPP masih Rp 0. Periksa jumlah dan satuan bahan pada resep.'
        : null;
    final warningColor = context.appColors.warning;

    final dividerColor = context.appColors.border;
    Widget divider() => Container(
      width: 1,
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: dividerColor,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tiga kolom sama lebar, label dan nilai sejajar pada garis atas.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildHppMetric(
                      label: l10n?.hppTotalRecipeLabel ?? 'Total HPP (Modal Resep)',
                      value: CurrencyUtils.formatRupiah(hpp),
                      valueKey: const Key('product-hpp-total'),
                      isDark: isDark,
                    ),
                  ),
                  divider(),
                  Expanded(
                    child: _buildHppMetric(
                      label: l10n?.sellingPrice ?? 'Harga Jual',
                      value: CurrencyUtils.formatRupiah(sellingPrice),
                      valueKey: const Key('product-hpp-selling'),
                      isDark: isDark,
                    ),
                  ),
                  divider(),
                  Expanded(
                    child: _buildHppMetric(
                      label: l10n?.estimatedProfitLabel ?? 'Estimasi Keuntungan',
                      // Tanpa resep belum ada HPP, jadi laba belum bisa dihitung.
                      value: _components.isEmpty
                          ? '—'
                          : CurrencyUtils.formatRupiah(profit),
                      valueKey: const Key('product-hpp-profit'),
                      isDark: isDark,
                      valueColor: profitColor,
                    ),
                  ),
                ],
              ),
            ),
            if (_components.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  l10n?.marginCaption(
                        sellingPrice > 0
                            ? '${grossMarginPercent.toStringAsFixed(1)}%'
                            : '—',
                        hpp > 0 ? '${markupPercent.toStringAsFixed(1)}%' : '—',
                      ) ??
                      'Margin kotor '
                          '${sellingPrice > 0 ? '${grossMarginPercent.toStringAsFixed(1)}%' : '—'}'
                          ' dari harga jual · Markup '
                          '${hpp > 0 ? '${markupPercent.toStringAsFixed(1)}%' : '—'}'
                          ' dari HPP',
                  key: const Key('product-margin-caption'),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.appColors.muted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            if (warning != null) ...[
              const SizedBox(height: 12),
              Row(
                key: const Key('product-hpp-warning'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 16, color: warningColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      warning,
                      style: TextStyle(fontSize: 12.5, color: warningColor),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHppMetric({
    required String label,
    required String value,
    required Key valueKey,
    required bool isDark,
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            color: context.appColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          key: valueKey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: valueColor ?? context.appColors.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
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
              key: const Key('product-form-footer'),
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  key: const Key('product-cancel-button'),
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(localizations?.cancel ?? 'Batal'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  key: const Key('product-save-button'),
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
                    widget.product != null
                        ? (localizations?.updateProduct ?? 'Perbarui Produk')
                        : (localizations?.saveProduct ?? 'Simpan Produk'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final localizations = AppLocalizations.of(context);
    final provider = context.read<InventoryProvider>();

    if (_components.isEmpty) {
      final message =
          localizations?.pleaseAddAtLeastOneComponent ??
          'Harap tambahkan setidaknya satu komponen';
      ErrorHandler.showErrorSnackBar(context, message, customMessage: message);
      return;
    }

    // Update variant and add-on product IDs to match the product
    final updatedVariants = _variants
        .map(
          (v) => ProductVariant(
            id: v.id,
            productId: _productId,
            name: v.name,
            priceModifier: v.priceModifier,
            components: v.components,
          ),
        )
        .toList();

    final updatedAddOns = _addOns
        .map(
          (a) => ProductAddOn(
            id: a.id,
            productId: _productId,
            name: a.name,
            price: a.price,
            components: a.components,
          ),
        )
        .toList();

    final success = await FormSaveHelper.saveProduct(
      context: context,
      formKey: _formKey,
      existingProduct: widget.product,
      name: _nameController.text,
      description: _descriptionController.text,
      sellingPrice: _sellingPriceController.text,
      category: _selectedCategory,
      components: _components,
      barcode: _barcodeController.text.trim().isNotEmpty
          ? _barcodeController.text.trim()
          : null,
      photoPath: _photoPath,
      variants: updatedVariants,
      addOns: updatedAddOns,
      productId: widget.product == null ? _productId : null,
      saveFunction: widget.product != null
          ? (product) => provider.updateProduct(
              product,
              alsoUpdatePos: !widget.fromPosApp,
            )
          : (product) =>
                provider.addProduct(product, alsoAddToPos: !widget.fromPosApp),
      successMessage: widget.product != null
          ? localizations?.productUpdatedSuccessfully ??
                'Produk berhasil diperbarui'
          : localizations?.productCreatedSuccessfully ??
                'Produk berhasil dibuat',
    );

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    }
  }
}
