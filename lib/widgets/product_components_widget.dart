import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/product.dart';
import '../utils/currency_utils.dart';

class ProductComponentsWidget extends StatefulWidget {
  final List<ProductComponent> components;
  final Function(List<ProductComponent>) onComponentsChanged;

  const ProductComponentsWidget({
    super.key,
    required this.components,
    required this.onComponentsChanged,
  });

  @override
  State<ProductComponentsWidget> createState() =>
      _ProductComponentsWidgetState();
}

class _ProductComponentsWidgetState extends State<ProductComponentsWidget> {
  String _selectedInventoryItem = '';
  double _quantityNeeded = 1.0;
  String _unit = 'g';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final availableItems = provider.inventoryItems;
        final query = _searchQuery.trim().toLowerCase();
        final filteredItems = query.isEmpty
            ? availableItems
            : availableItems
                  .where(
                    (item) =>
                        item.name.toLowerCase().contains(query) ||
                        item.unit.toLowerCase().contains(query),
                  )
                  .toList();

        // DropdownButtonFormField hanya memakai `initialValue` untuk tampilan.
        // Tanpa nilai efektif ini, tombol "Tambah Komponen" menolak dengan
        // "Silakan pilih item inventori" walaupun dropdown terlihat terisi.
        final selectedItemId =
            _selectedInventoryItem.isNotEmpty &&
                filteredItems.any((i) => i.id == _selectedInventoryItem)
            ? _selectedInventoryItem
            : (filteredItems.isNotEmpty ? filteredItems.first.id : '');

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (availableItems.isNotEmpty) ...[
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText:
                          localizations?.searchInventoryItem ??
                          'Cari Bahan Inventori',
                      hintText:
                          localizations?.searchInventoryItemHint ??
                          'Ketik nama bahan...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            ),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (filteredItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Tidak ada bahan yang cocok dengan pencarian.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedItemId,
                      isExpanded: true,
                      menuMaxHeight: 280,
                      borderRadius: BorderRadius.circular(12),
                      decoration: InputDecoration(
                        labelText:
                            localizations?.selectInventoryItem ??
                            'Pilih Bahan Inventori',
                        border: const OutlineInputBorder(),
                      ),
                      items: filteredItems
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.id,
                              child: Text(
                                '${item.name} (${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _selectedInventoryItem = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            decoration: InputDecoration(
                              labelText:
                                  localizations?.quantityNeeded ??
                                  'Jumlah Dibutuhkan',
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            initialValue: _quantityNeeded.toString(),
                            onChanged: (value) {
                              final parsed = double.tryParse(value);
                              if (parsed != null) {
                                setState(() {
                                  _quantityNeeded = parsed;
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<String>(
                            initialValue: _unit,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: localizations?.unit ?? 'Satuan',
                              border: const OutlineInputBorder(),
                            ),
                            items: ['g', 'kg', 'mg', 'L', 'ml', 'pieces']
                                .map(
                                  (unit) => DropdownMenuItem(
                                    value: unit,
                                    child: Text(unit),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _unit = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            _addComponent(provider, selectedItemId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          localizations?.addComponent ?? 'Tambah Komponen',
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    localizations?.noInventoryItemsAvailable ??
                        'Tidak ada bahan inventori. Tambahkan bahan terlebih dahulu.',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _addComponent(InventoryProvider provider, String selectedItemId) {
    if (selectedItemId.isNotEmpty) {
      // Check if the inventory item is already added to components
      final alreadyAdded = widget.components.any(
        (comp) => comp.inventoryItemId == selectedItemId,
      );

      if (alreadyAdded) {
        final localizations = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizations?.componentAlreadyAdded ??
                  'Bahan inventori ini sudah ditambahkan sebagai komponen',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() {
        final newComponents = List<ProductComponent>.from(widget.components);
        newComponents.add(
          ProductComponent(
            inventoryItemId: selectedItemId,
            quantityNeeded: _quantityNeeded,
            unit: _unit,
          ),
        );
        widget.onComponentsChanged(newComponents);
      });

      // Reset form
      _quantityNeeded = 1.0;
      _unit = 'g';
    } else {
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizations?.pleaseSelectInventoryItem ??
                'Silakan pilih item inventori',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class ProductComponentsList extends StatelessWidget {
  final List<ProductComponent> components;
  final Function(int, ProductComponent) onComponentUpdated;
  final Function(int) onComponentRemoved;

  const ProductComponentsList({
    super.key,
    required this.components,
    required this.onComponentUpdated,
    required this.onComponentRemoved,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        // Semua komponen ditampilkan penuh. Sebelumnya daftar dikunci pada
        // kotak 200px sehingga hanya ~2 baris terlihat dan sisanya tersembunyi
        // di dalam scroll kecil yang tidak kelihatan.
        return Column(
          children: [
            for (var index = 0; index < components.length; index++)
              _buildComponentTile(context, provider, index),
          ],
        );
      },
    );
  }

  Widget _buildComponentTile(
    BuildContext context,
    InventoryProvider provider,
    int index,
  ) {
    final component = components[index];
    final item = provider.getInventoryItemById(component.inventoryItemId);

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        title: Text(
          item?.name ?? 'Unknown Item',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${CurrencyUtils.formatQuantity(component.quantityNeeded)} ${component.unit} required',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _showEditDialog(context, index, component),
            ),
            IconButton(
              icon: Icon(Icons.remove, color: Colors.red),
              onPressed: () => onComponentRemoved(index),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    int index,
    ProductComponent component,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        double newQuantity = component.quantityNeeded;
        String newUnit = component.unit;
        final localizations = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(localizations?.editComponent ?? 'Edit Component'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: newQuantity.toString(),
                decoration: InputDecoration(
                  labelText: localizations?.quantity ?? 'Jumlah',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  if (parsed != null) {
                    newQuantity = parsed;
                  }
                },
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: newUnit,
                decoration: InputDecoration(
                  labelText: localizations?.unit ?? 'Satuan',
                ),
                items: ['g', 'kg', 'mg', 'L', 'ml', 'pieces']
                    .map(
                      (unit) =>
                          DropdownMenuItem(value: unit, child: Text(unit)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    newUnit = value;
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localizations?.cancel ?? 'Cancel'),
            ),
            TextButton(
              onPressed: () {
                onComponentUpdated(
                  index,
                  ProductComponent(
                    inventoryItemId: component.inventoryItemId,
                    quantityNeeded: newQuantity,
                    unit: newUnit,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: Text(localizations?.save ?? 'Save'),
            ),
          ],
        );
      },
    );
  }
}
