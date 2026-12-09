import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/product_addon.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import 'product_components_widget.dart';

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
      builder: (context) => AlertDialog(
        title: const Text('Delete Add-on'),
        content: Text(
          'Are you sure you want to delete "${widget.addOns[index].name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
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
                  AppLocalizations.of(context)?.productAddOns ??
                      'Tambahan Produk',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addAddOn,
                  tooltip: 'Add Add-on',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.addOns.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No add-ons added. Click + to add an add-on.',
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
                            'Price: ${CurrencyUtils.formatRupiah(addOn.price)}',
                            style: const TextStyle(color: Colors.green),
                          ),
                          if (addOn.components.isNotEmpty)
                            Text(
                              '${addOn.components.length} component(s)',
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
                            onPressed: () => _editAddOn(index),
                            tooltip: 'Edit Add-on',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _deleteAddOn(index),
                            tooltip: 'Delete Add-on',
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
        text: widget.existingAddOn!.price.toString(),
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
        price: double.tryParse(_priceController.text) ?? 0.0,
        components: _components,
      );
      widget.onAddOnAdded(addOn);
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
                widget.existingAddOn != null ? 'Edit Add-on' : 'Add Add-on',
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
                          labelText: 'Add-on Name',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., Extra Shot, Whipped Cream',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an add-on name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _priceController,
                        decoration: const InputDecoration(
                          labelText: 'Add-on Price',
                          border: OutlineInputBorder(),
                          hintText: '0.0',
                          prefixText: 'Rp ',
                        ),
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Add-on Components (Optional)',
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
                    onPressed: _saveAddOn,
                    child: Text(
                      widget.existingAddOn != null ? 'Update' : 'Add',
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
