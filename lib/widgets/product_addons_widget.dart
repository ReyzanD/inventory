import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/product.dart';
import '../models/product_addon.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import 'product_components_widget.dart';
import '../themes/app_colors.dart';

class ProductAddOnsWidget extends StatefulWidget {
  final List<ProductAddOn> addOns;
  final Function(List<ProductAddOn>) onAddOnsChanged;
  final String productId;

  const ProductAddOnsWidget({
    super.key,
    required this.addOns,
    required this.onAddOnsChanged,
    required this.productId,
  });

  @override
  State<ProductAddOnsWidget> createState() => _ProductAddOnsWidgetState();
}

class _ProductAddOnsWidgetState extends State<ProductAddOnsWidget> {
  void _addAddOn() {
    showDialog(
      context: context,
      builder: (context) => _AddAddOnDialog(
        productId: widget.productId,
        onAddOnAdded: (addOn) {
          setState(() {
            final newAddOns = List<ProductAddOn>.from(widget.addOns);
            newAddOns.add(addOn);
            widget.onAddOnsChanged(newAddOns);
          });
        },
      ),
    );
  }

  void _editAddOn(int index) {
    showDialog(
      context: context,
      builder: (context) => _AddAddOnDialog(
        productId: widget.productId,
        existingAddOn: widget.addOns[index],
        onAddOnAdded: (addOn) {
          setState(() {
            final newAddOns = List<ProductAddOn>.from(widget.addOns);
            newAddOns[index] = addOn;
            widget.onAddOnsChanged(newAddOns);
          });
        },
      ),
    );
  }

  void _deleteAddOn(int index) {
    showDialog(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
        title: Text(l10n?.deleteAddOnTitle ?? 'Hapus Tambahan'),
        content: Text(
          l10n?.deleteItemConfirmName(widget.addOns[index].name) ??
              'Yakin ingin menghapus "${widget.addOns[index].name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final newAddOns = List<ProductAddOn>.from(widget.addOns);
                newAddOns.removeAt(index);
                widget.onAddOnsChanged(newAddOns);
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
                  l10n?.productAddOnsTitle ?? 'Tambahan (Add-on) Produk',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addAddOn,
                  tooltip: l10n?.addAddOnTooltip ?? 'Tambah Tambahan',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.addOns.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n?.noAddOnsYet ??
                      'Belum ada tambahan. Klik + untuk menambahkan item.',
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
                itemCount: widget.addOns.length,
                itemBuilder: (context, index) {
                  final addOn = widget.addOns[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        addOn.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.addOnPriceLabel(
                                  CurrencyUtils.formatRupiah(addOn.price),
                                ) ??
                                'Harga: ${CurrencyUtils.formatRupiah(addOn.price)}',
                            style: TextStyle(
                              color: context.appColors.success,
                            ),
                          ),
                          if (addOn.components.isNotEmpty)
                            Text(
                              l10n?.recipeIngredientsCount(
                                    '${addOn.components.length}',
                                  ) ??
                                  '${addOn.components.length} komponen',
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
                            onPressed: () => _editAddOn(index),
                            tooltip: l10n?.editAddOnTitle ?? 'Edit Tambahan',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _deleteAddOn(index),
                            tooltip:
                                l10n?.deleteAddOnTitle ?? 'Hapus Tambahan',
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

class _AddAddOnDialog extends StatefulWidget {
  final String productId;
  final ProductAddOn? existingAddOn;
  final Function(ProductAddOn) onAddOnAdded;

  const _AddAddOnDialog({
    required this.productId,
    this.existingAddOn,
    required this.onAddOnAdded,
  });

  @override
  State<_AddAddOnDialog> createState() => _AddAddOnDialogState();
}

class _AddAddOnDialogState extends State<_AddAddOnDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late List<ProductComponent> _components;

  @override
  void initState() {
    super.initState();
    if (widget.existingAddOn != null) {
      _nameController = TextEditingController(text: widget.existingAddOn!.name);
      _priceController = TextEditingController(
        text: editableRupiah(widget.existingAddOn!.price),
      );
      _components = List.from(widget.existingAddOn!.components);
    } else {
      _nameController = TextEditingController();
      _priceController = TextEditingController(text: '0');
      _components = [];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveAddOn() {
    if (_formKey.currentState!.validate()) {
      final addOn = ProductAddOn(
        id:
            widget.existingAddOn?.id ??
            '${widget.productId}_addon_${DateTime.now().millisecondsSinceEpoch}',
        productId: widget.productId,
        name: _nameController.text.trim(),
        price: CurrencyUtils.tryParseRupiah(_priceController.text) ?? 0.0,
        components: _components,
      );
      widget.onAddOnAdded(addOn);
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
                widget.existingAddOn != null
                    ? (l10n?.editAddOnTitle ?? 'Edit Tambahan')
                    : (l10n?.addAddOnTooltip ?? 'Tambah Tambahan'),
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
                              l10n?.addOnNameLabel ?? 'Nama Tambahan',
                          border: const OutlineInputBorder(),
                          hintText:
                              l10n?.addOnNameHint ??
                              'mis. Extra Shot, Whipped Cream',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n?.addOnNameRequired ??
                                'Nama tambahan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.addOnPriceFieldLabel ??
                              'Harga Tambahan',
                          border: const OutlineInputBorder(),
                          hintText: l10n?.addOnPriceHint ?? 'Contoh: 5.000',
                          prefixText: 'Rp ',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: const [
                          RupiahInputFormatter(allowDecimal: true),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n?.priceRequired ?? 'Harga wajib diisi';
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
                        l10n?.addOnComponentsOptional ??
                            'Komponen Tambahan (Opsional)',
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
                    onPressed: _saveAddOn,
                    child: Text(
                      widget.existingAddOn != null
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
