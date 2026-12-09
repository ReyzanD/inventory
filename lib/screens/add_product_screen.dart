import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/product.dart';
import '../widgets/form_widgets.dart';
import '../widgets/product_components_widget.dart';
import '../widgets/product_variants_widget.dart';
import '../widgets/product_addons_widget.dart';
import '../utils/validation_utils.dart';
import '../utils/currency_utils.dart';
import '../models/product_variant.dart';
import '../models/product_addon.dart';
import '../utils/error_handler.dart';
import '../utils/form_save_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../widgets/shell/shell_models.dart';
import 'package:uuid/uuid.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // Make product optional for editing
  final String? prefilledBarcode; // Optional barcode to pre-fill
  final bool fromPosApp; // Indicates if called from POS app (Android)

  const AddProductScreen({
    super.key,
    this.product,
    this.prefilledBarcode,
    this.fromPosApp = false, // Default to false (inventory app)
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _categoryController;
  late TextEditingController _barcodeController;

  late String _selectedCategory;
  List<String> _categories = [];
  bool _isLoadingCategories = true;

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
        text: widget.product!.sellingPrice.toString(),
      );
      _categoryController = TextEditingController(
        text: widget.product!.category,
      );
      _barcodeController = TextEditingController(
        text: widget.product!.barcode ?? '',
      );
      _selectedCategory = widget.product!.category;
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
      _selectedCategory = 'General';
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
    try {
      final dbService = LocalDatabaseService();
      final categoryService = await dbService.categoryService;
      final categories = await categoryService.getCategories('product');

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
      await categoryService.insertCategory(categoryName, 'product');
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

  double _calculateHpp(InventoryProvider provider) {
    final inventory = {
      for (final item in provider.inventoryItems) item.id: item,
    };
    return Product(
      id: _productId,
      name: '',
      description: '',
      sellingPrice: 0,
      components: _components,
      dateCreated: DateTime.now(),
      category: '',
    ).calculateCogs(inventory);
  }

  double _calculateMargin(double hpp) {
    final sellingPrice = double.tryParse(_sellingPriceController.text) ?? 0;
    if (sellingPrice <= 0) return 0;
    return ((sellingPrice - hpp) / sellingPrice) * 100;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _sellingPriceController.dispose();
    _categoryController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct(
    BuildContext context,
    InventoryProvider provider,
    AppLocalizations? localizations,
  ) async {
    if (_components.isEmpty) {
      final message =
          localizations?.pleaseAddAtLeastOneComponent ??
          'Please add at least one component';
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
                'Product updated successfully'
          : localizations?.productCreatedSuccessfully ??
                'Product created successfully',
    );

    if (!context.mounted) return;
    if (success) {
      Navigator.pop(
        context,
        true,
      ); // Return true to indicate product was created/updated
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageHeader(
        title: widget.product != null
            ? localizations?.editProduct ?? 'Edit Produk'
            : localizations?.createProduct ?? 'Buat Produk',
        subtitle: 'Atur informasi produk, komponen, varian, dan tambahan.',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Form(
            key: _formKey,
            child: Consumer<InventoryProvider>(
              builder: (context, provider, child) {
                final hpp = _calculateHpp(provider);
                final margin = _calculateMargin(hpp);
                final info = _buildInfoSection(localizations, provider);
                final components = _buildComponentsSection(
                  localizations,
                  hpp,
                  margin,
                );

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 880;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                      children: [
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: info),
                              const SizedBox(width: 24),
                              Expanded(child: components),
                            ],
                          )
                        else ...[
                          info,
                          const SizedBox(height: 24),
                          components,
                        ],
                        const SizedBox(height: 24),
                        ProductVariantsWidget(
                          variants: _variants,
                          onVariantsChanged: (newVariants) {
                            setState(() {
                              _variants = newVariants;
                            });
                          },
                          productId: _productId,
                        ),
                        const SizedBox(height: 16),
                        ProductAddOnsWidget(
                          addOns: _addOns,
                          onAddOnsChanged: (newAddOns) {
                            setState(() {
                              _addOns = newAddOns;
                            });
                          },
                          productId: _productId,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(localizations?.cancel ?? 'Batal'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () => _saveProduct(
                                context,
                                provider,
                                localizations,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                localizations?.saveProduct ?? 'Simpan Produk',
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    AppLocalizations? localizations,
    InventoryProvider provider,
  ) {
    return _FormSection(
      title: 'Informasi Produk',
      subtitle: 'Detail dasar yang tampil di daftar produk dan POS.',
      icon: Icons.sell_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: localizations?.productName ?? 'Nama Produk',
              border: const OutlineInputBorder(),
            ),
            validator: ValidationUtils.validateName,
            onChanged: (_) => setState(() {}),
          ),
          if (_isDuplicateName(provider))
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Colors.orange.shade800,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Nama ini sudah dipakai produk lain. Produk baru '
                      'tetap disimpan sebagai entri terpisah.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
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
          const SizedBox(height: 16),
          CurrencyTextFormField(
            controller: _sellingPriceController,
            label: localizations?.sellingPrice ?? 'Harga Jual',
            validator: ValidationUtils.validatePrice,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _isLoadingCategories
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(child: CircularProgressIndicator()),
                )
              : CategoryDropdownFormField(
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
          const SizedBox(height: 16),
          TextFormField(
            controller: _barcodeController,
            decoration: InputDecoration(
              labelText: localizations?.barcodeOptional ?? 'Barcode (Opsional)',
              hintText: 'Masukkan atau pindai barcode',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.qr_code),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentsSection(
    AppLocalizations? localizations,
    double hpp,
    double margin,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          title: localizations?.productComponents ?? 'Komponen Produk',
          subtitle: 'Bahan inventori yang dipakai untuk membuat produk ini.',
          icon: Icons.blender_outlined,
        ),
        const SizedBox(height: 12),
        ProductComponentsWidget(
          components: _components,
          onComponentsChanged: (newComponents) {
            setState(() {
              _components = newComponents;
            });
          },
        ),
        if (_components.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            localizations?.selectedComponents ?? 'Komponen yang Dipilih',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ProductComponentsList(
            components: _components,
            onComponentUpdated: (index, updatedComponent) {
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
        const SizedBox(height: 16),
        _HppPreview(hpp: hpp, margin: margin),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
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
    );
  }
}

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: title, subtitle: subtitle, icon: icon),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ],
    );
  }
}

class _HppPreview extends StatelessWidget {
  final double hpp;
  final double margin;

  const _HppPreview({required this.hpp, required this.margin});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context);
    final marginColor = margin >= 0 ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PreviewValue(
              label: localizations?.hppLabel ?? 'HPP',
              value: CurrencyUtils.formatRupiah(hpp),
              color: theme.colorScheme.primary,
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: Colors.grey.withValues(alpha: 0.3),
          ),
          Expanded(
            child: _PreviewValue(
              label: localizations?.profitMarginLabel ?? 'Margin Keuntungan',
              value: '${margin.toStringAsFixed(1)}%',
              color: marginColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewValue extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _PreviewValue({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
