import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import 'product_components_widget.dart';
import '../themes/app_colors.dart';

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
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
        title: Text(l10n?.deleteVariantTitle ?? 'Hapus Varian'),
        content: Text(
          l10n?.deleteItemConfirmName(widget.variants[index].name) ??
              'Yakin ingin menghapus "${widget.variants[index].name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n?.cancel ?? 'Batal'),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appColors.danger,
              foregroundColor: readableOn(context.appColors.danger),
            ),
            child: Text(l10n?.delete ?? 'Hapus'),
          ),
        ],
      );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  l10n?.productVariants ?? 'Varian Produk',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addVariant,
                  tooltip: l10n?.addVariantTooltip ?? 'Tambah Varian',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.variants.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n?.noVariantsYet ??
                      'Belum ada varian. Klik + untuk menambahkan varian.',
                  style: TextStyle(
                    color: context.appColors.muted,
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
                  final modifierLabel = variant.priceModifier >= 0
                      ? '+${CurrencyUtils.formatRupiah(variant.priceModifier)}'
                      : CurrencyUtils.formatRupiah(variant.priceModifier);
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
                            l10n?.priceDifferenceLabel(modifierLabel) ??
                                'Selisih Harga: $modifierLabel',
                            style: TextStyle(
                              color: variant.priceModifier >= 0
                                  ? context.appColors.success
                                  : context.appColors.danger,
                            ),
                          ),
                          if (variant.components.isNotEmpty)
                            Text(
                              l10n?.recipeIngredientsCount(
                                    '${variant.components.length}',
                                  ) ??
                                  '${variant.components.length} komponen',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.appColors.muted,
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
                            tooltip: l10n?.editVariantTooltip ?? 'Edit Varian',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _deleteVariant(index),
                            tooltip:
                                l10n?.deleteVariantTitle ?? 'Hapus Varian',
                            color: context.appColors.danger,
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
        text: editableRupiah(
          widget.existingVariant!.priceModifier,
          allowNegative: true,
        ),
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
        priceModifier:
            CurrencyUtils.tryParseRupiah(_priceModifierController.text) ?? 0.0,
        components: _components,
      );
      widget.onVariantAdded(variant);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                widget.existingVariant != null
                    ? (l10n?.editVariantTitle ?? 'Edit Varian')
                    : (l10n?.addVariantTooltip ?? 'Tambah Varian'),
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
                        decoration: InputDecoration(
                          labelText:
                              l10n?.variantNameLabel ?? 'Nama Varian',
                          border: const OutlineInputBorder(),
                          hintText:
                              l10n?.variantNameHint ?? 'mis. Panas, Dingin, Es',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n?.variantNameRequired ??
                                'Nama varian wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceModifierController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.priceDifferenceFieldLabel ??
                              'Selisih Harga',
                          border: const OutlineInputBorder(),
                          hintText:
                              l10n?.priceDifferenceHint ??
                              'Contoh: 5.000 atau -2.000',
                          prefixText: 'Rp ',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: const [
                          RupiahInputFormatter(
                            allowDecimal: true,
                            allowNegative: true,
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n?.priceDifferenceRequired ??
                                'Selisih harga wajib diisi';
                          }
                          if (CurrencyUtils.tryParseRupiah(value) == null) {
                            return l10n?.enterValidNumber ??
                                'Masukkan angka yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n?.variantComponentsOptional ??
                            'Komponen Varian (Opsional)',
                        style: const TextStyle(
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
                        Text(
                          l10n?.selectedComponentsTitle ?? 'Komponen Terpilih',
                          style: const TextStyle(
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
                    child: Text(l10n?.cancel ?? 'Batal'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveVariant,
                    child: Text(
                      widget.existingVariant != null
                          ? (l10n?.updateAction ?? 'Perbarui')
                          : (l10n?.add ?? 'Tambah'),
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
