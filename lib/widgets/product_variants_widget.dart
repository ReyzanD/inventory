import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import 'product_components_widget.dart';

class ProductVariantsWidget extends StatefulWidget {
  final List<ProductVariant> variants;
  final Function(List<ProductVariant>) onVariantsChanged;
  final String productId;

  const ProductVariantsWidget({
    super.key,
    required this.variants,
    required this.onVariantsChanged,
    required this.productId,
  });

  @override
  State<ProductVariantsWidget> createState() => _ProductVariantsWidgetState();
}

class _ProductVariantsWidgetState extends State<ProductVariantsWidget> {
  void _addVariant() {
    showDialog(
      context: context,
      builder: (context) => _AddVariantDialog(
        productId: widget.productId,
        onVariantAdded: (variant) {
          setState(() {
            final newVariants = List<ProductVariant>.from(widget.variants);
            newVariants.add(variant);
            widget.onVariantsChanged(newVariants);
          });
        },
      ),
    );
  }

  void _editVariant(int index) {
    showDialog(
      context: context,
      builder: (context) => _AddVariantDialog(
        productId: widget.productId,
        existingVariant: widget.variants[index],
        onVariantAdded: (variant) {
          setState(() {
            final newVariants = List<ProductVariant>.from(widget.variants);
            newVariants[index] = variant;
            widget.onVariantsChanged(newVariants);
          });
        },
      ),
    );
  }

  void _deleteVariant(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Variant'),
        content: Text(
          'Are you sure you want to delete "${widget.variants[index].name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final newVariants = List<ProductVariant>.from(widget.variants);
                newVariants.removeAt(index);
                widget.onVariantsChanged(newVariants);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)?.productVariants ??
                      'Varian Produk',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addVariant,
                  tooltip: 'Add Variant',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.variants.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No variants added. Click + to add a variant.',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.variants.length,
                itemBuilder: (context, index) {
                  final variant = widget.variants[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        variant.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price Modifier: ${variant.priceModifier >= 0 ? '+' : ''}${CurrencyUtils.formatRupiah(variant.priceModifier)}',
                            style: TextStyle(
                              color: variant.priceModifier >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          if (variant.components.isNotEmpty)
                            Text(
                              '${variant.components.length} component(s)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _editVariant(index),
                            tooltip: 'Edit Variant',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _deleteVariant(index),
                            tooltip: 'Delete Variant',
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AddVariantDialog extends StatefulWidget {
  final String productId;
  final ProductVariant? existingVariant;
  final Function(ProductVariant) onVariantAdded;

  const _AddVariantDialog({
    required this.productId,
    this.existingVariant,
    required this.onVariantAdded,
  });

  @override
  State<_AddVariantDialog> createState() => _AddVariantDialogState();
}

class _AddVariantDialogState extends State<_AddVariantDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceModifierController;
  late List<ProductComponent> _components;

  @override
  void initState() {
    super.initState();
    if (widget.existingVariant != null) {
      _nameController = TextEditingController(
        text: widget.existingVariant!.name,
      );
      _priceModifierController = TextEditingController(
        text: widget.existingVariant!.priceModifier.toString(),
      );
      _components = List.from(widget.existingVariant!.components);
    } else {
      _nameController = TextEditingController();
      _priceModifierController = TextEditingController(text: '0');
      _components = [];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceModifierController.dispose();
    super.dispose();
  }

  void _saveVariant() {
    if (_formKey.currentState!.validate()) {
      final variant = ProductVariant(
        id:
            widget.existingVariant?.id ??
            '${widget.productId}_variant_${DateTime.now().millisecondsSinceEpoch}',
        productId: widget.productId,
        name: _nameController.text.trim(),
        priceModifier: double.tryParse(_priceModifierController.text) ?? 0.0,
        components: _components,
      );
      widget.onVariantAdded(variant);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existingVariant != null ? 'Edit Variant' : 'Add Variant',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Variant Name',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., Hot, Iced, Cold',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a variant name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceModifierController,
                        decoration: const InputDecoration(
                          labelText: 'Price Modifier',
                          border: OutlineInputBorder(),
                          hintText: '0.0 (can be negative)',
                          prefixText: 'Rp ',
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a price modifier';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Variant Components (Optional)',
                        style: TextStyle(
                          fontSize: 16,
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
                        const SizedBox(height: 16),
                        const Text(
                          'Selected Components',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveVariant,
                    child: Text(
                      widget.existingVariant != null ? 'Update' : 'Add',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
