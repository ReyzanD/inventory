import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/product.dart';
import '../widgets/form_widgets.dart';
import '../widgets/product_components_widget.dart';
import '../widgets/product_variants_widget.dart';
import '../widgets/product_addons_widget.dart';
import '../utils/validation_utils.dart';
import '../models/product_variant.dart';
import '../models/product_addon.dart';
import '../utils/error_handler.dart';
import '../utils/form_save_helper.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import 'package:uuid/uuid.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // Make product optional for editing
  final String? prefilledBarcode; // Optional barcode to pre-fill
  final bool fromPosApp; // Indicates if called from POS app (Android)

  const AddProductScreen({super.key, 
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
      (p) =>
          p.id != widget.product?.id && p.name.trim().toLowerCase() == name,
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product != null
              ? localizations?.editProduct ?? 'Edit Product'
              : localizations?.createProduct ?? 'Create Product',
        ),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Consumer<InventoryProvider>(
            builder: (context, provider, child) {
              return ListView(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: localizations?.productName ?? 'Product Name',
                      border: OutlineInputBorder(),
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
                  CurrencyTextFormField(
                    controller: _sellingPriceController,
                    label: localizations?.sellingPrice ?? 'Selling Price',
                    validator: ValidationUtils.validatePrice,
                  ),
                  SizedBox(height: 16),
                  _isLoadingCategories
                      ? CircularProgressIndicator()
                      : CategoryDropdownFormField(
                          value: _selectedCategory,
                          categories: _categories,
                          type: 'product',
                          onAddCategory: _addNewCategory,
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory = value!;
                            });
                          },
                        ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _barcodeController,
                    decoration: InputDecoration(
                      labelText: 'Barcode (Optional)',
                      hintText: 'Enter or scan barcode',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.qr_code),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    localizations?.productComponents ?? 'Product Components',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  ProductComponentsWidget(
                    components: _components,
                    onComponentsChanged: (newComponents) {
                      setState(() {
                        _components = newComponents;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  if (_components.isNotEmpty) ...[
                    Text(
                      localizations?.selectedComponents ??
                          'Selected Components',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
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
                    SizedBox(height: 16),
                  ],
                  SizedBox(height: 24),
                  ProductVariantsWidget(
                    variants: _variants,
                    onVariantsChanged: (newVariants) {
                      setState(() {
                        _variants = newVariants;
                      });
                    },
                    productId: _productId,
                  ),
                  SizedBox(height: 16),
                  ProductAddOnsWidget(
                    addOns: _addOns,
                    onAddOnsChanged: (newAddOns) {
                      setState(() {
                        _addOns = newAddOns;
                      });
                    },
                    productId: _productId,
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_components.isEmpty) {
                        final message =
                            localizations?.pleaseAddAtLeastOneComponent ??
                            'Please add at least one component';
                        ErrorHandler.showErrorSnackBar(
                          context,
                          message,
                          customMessage: message,
                        );
                        return;
                      }

                      // Update variant and add-on product IDs to match the product
                      final updatedVariants = _variants.map((v) => ProductVariant(
                        id: v.id,
                        productId: _productId,
                        name: v.name,
                        priceModifier: v.priceModifier,
                        components: v.components,
                      )).toList();
                      
                      final updatedAddOns = _addOns.map((a) => ProductAddOn(
                        id: a.id,
                        productId: _productId,
                        name: a.name,
                        price: a.price,
                        components: a.components,
                      )).toList();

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
                            : (product) => provider.addProduct(
                                product,
                                alsoAddToPos: !widget.fromPosApp,
                              ),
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
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      widget.product != null
                          ? localizations?.updateProduct ?? 'Update Product'
                          : localizations?.createProductButton ??
                                'Create Product',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
