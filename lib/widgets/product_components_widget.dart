import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../utils/currency_utils.dart';
import '../utils/form_preview_utils.dart';
import '../themes/app_colors.dart';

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

const List<String> _componentUnits = ['g', 'kg', 'mg', 'L', 'ml', 'pieces'];

String _unitForItem(InventoryItem item) {
  final unit = item.unit.trim().toLowerCase();
  for (final option in _componentUnits) {
    if (option.toLowerCase() == unit) return option;
  }
  return 'g';
}

class _ProductComponentsWidgetState extends State<ProductComponentsWidget> {
  String _selectedInventoryItem = '';
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );

  /// Satuan default mengikuti satuan stok bahan. Bila pengguna memilih satuan
  /// lain secara manual, pilihan itu disimpan untuk bahan yang sedang dipilih.
  String _unit = 'g';
  String _unitItemId = '';

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        final availableItems = provider.inventoryItems;
        // DropdownButtonFormField hanya memakai `initialValue` untuk tampilan.
        // Tanpa nilai efektif ini, tombol "Tambah" menolak dengan
        // "Silakan pilih item inventori" walaupun dropdown terlihat terisi.
        final selectedItemId =
            _selectedInventoryItem.isNotEmpty &&
                availableItems.any((i) => i.id == _selectedInventoryItem)
            ? _selectedInventoryItem
            : (availableItems.isNotEmpty ? availableItems.first.id : '');
        final selectedItem = availableItems.firstWhere(
          (item) => item.id == selectedItemId,
          orElse: () => availableItems.first,
        );
        final selectedUnit = _unitItemId == selectedItemId
            ? _unit
            : _unitForItem(selectedItem);

        return Card(
          key: const Key('product-component-builder'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: availableItems.isNotEmpty
                ? Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: DropdownButtonFormField<String>(
                          key: const Key('product-component-inventory-field'),
                          initialValue: selectedItemId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Pilih Bahan Inventori',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              key: const Key('product-component-search-button'),
                              icon: const Icon(Icons.search),
                              tooltip: 'Cari bahan inventori',
                              onPressed: () => _openItemSearch(availableItems),
                            ),
                          ),
                          selectedItemBuilder: (context) => availableItems
                              .map(
                                (item) => Text(
                                  item.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                              .toList(),
                          items: availableItems
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(
                                    '${item.name} (${CurrencyUtils.formatQuantity(item.quantity)} ${localizedUnitName(item.unit)})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            final item = availableItems.firstWhere(
                              (i) => i.id == value,
                              orElse: () => availableItems.first,
                            );
                            setState(() {
                              _selectedInventoryItem = value;
                              _unit = _unitForItem(item);
                              _unitItemId = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          key: const Key('product-component-quantity-field'),
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Dibutuhkan',
                            labelStyle: TextStyle(fontSize: 12),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<String>(
                          key: const Key('product-component-unit-field'),
                          initialValue: selectedUnit,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Satuan',
                            border: OutlineInputBorder(),
                          ),
                          items: _componentUnits
                              .map(
                                (unit) => DropdownMenuItem(
                                  value: unit,
                                  child: Text(localizedUnitName(unit)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _unit = value;
                              _unitItemId = selectedItemId;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        key: const Key('product-add-component-button'),
                        onPressed: () => _addComponent(
                          selectedItemId,
                          selectedUnit,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  )
                : Text(
                    'Belum ada item inventori. Tambahkan item inventori terlebih dahulu.',
                    style: TextStyle(color: context.appColors.muted),
                  ),
          ),
        );
      },
    );
  }

  Future<void> _openItemSearch(List<InventoryItem> items) async {
    final selectedId = await showDialog<String>(
      context: context,
      builder: (context) => _InventoryItemSearchDialog(
        items: items,
        selectedId: _selectedInventoryItem,
      ),
    );
    if (selectedId != null) {
      final item = items.firstWhere(
        (i) => i.id == selectedId,
        orElse: () => items.first,
      );
      setState(() {
        _selectedInventoryItem = selectedId;
        _unit = _unitForItem(item);
        _unitItemId = selectedId;
      });
    }
  }

  void _addComponent(String selectedItemId, String selectedUnit) {
    if (selectedItemId.isEmpty) {
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizations?.pleaseSelectInventoryItem ??
                'Silakan pilih item inventori',
          ),
          backgroundColor: context.appColors.danger,
        ),
      );
      return;
    }

    final quantity = double.tryParse(_quantityController.text.trim());
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Masukkan jumlah yang dibutuhkan'),
          backgroundColor: context.appColors.danger,
        ),
      );
      return;
    }

    // Check if the inventory item is already added to components
    final alreadyAdded = widget.components.any(
      (comp) => comp.inventoryItemId == selectedItemId,
    );

    if (alreadyAdded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Bahan ini sudah ditambahkan sebagai komponen'),
          backgroundColor: context.appColors.warning,
        ),
      );
      return;
    }

    final newComponents = List<ProductComponent>.from(widget.components);
    newComponents.add(
      ProductComponent(
        inventoryItemId: selectedItemId,
        quantityNeeded: quantity,
        unit: selectedUnit,
      ),
    );
    widget.onComponentsChanged(newComponents);

    // Reset only the quantity; the chosen unit stays for the next component.
    _quantityController.text = '1';
  }
}

class _InventoryItemSearchDialog extends StatefulWidget {
  final List<InventoryItem> items;
  final String? selectedId;

  const _InventoryItemSearchDialog({required this.items, this.selectedId});

  @override
  State<_InventoryItemSearchDialog> createState() =>
      _InventoryItemSearchDialogState();
}

class _InventoryItemSearchDialogState
    extends State<_InventoryItemSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? widget.items
        : widget.items
              .where(
                (item) =>
                    item.name.toLowerCase().contains(query) ||
                    item.unit.toLowerCase().contains(query),
              )
              .toList();

    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                key: const Key('product-component-search-field'),
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText:
                      localizations?.searchInventoryItem ??
                      'Cari Bahan Inventori',
                  hintText:
                      localizations?.searchInventoryItemHint ??
                      'Ketik nama bahan...',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
              ),
            ),
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Tidak ada bahan yang cocok dengan pencarian.',
                        style: TextStyle(color: context.appColors.muted),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final selected = item.id == widget.selectedId;
                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text(
                            '${CurrencyUtils.formatQuantity(item.quantity)} '
                            '${localizedUnitName(item.unit)}',
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check,
                                  color: context.appColors.success,
                                )
                              : null,
                          selected: selected,
                          onTap: () => Navigator.pop(context, item.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        title: Text(
          item?.name ?? 'Item tidak ditemukan',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          '${CurrencyUtils.formatQuantity(component.quantityNeeded)} '
          '${localizedUnitName(component.unit)} dibutuhkan',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: context.appColors.info),
              tooltip: 'Edit Komponen',
              onPressed: () => _showEditDialog(context, index, component),
            ),
            IconButton(
              key: Key('component-remove-$index'),
              icon: Icon(Icons.remove, color: context.appColors.danger),
              tooltip: 'Hapus Komponen',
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
          title: Text(localizations?.editComponent ?? 'Edit Komponen'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: newQuantity.toString(),
                decoration: const InputDecoration(labelText: 'Jumlah'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  if (parsed != null) {
                    newQuantity = parsed;
                  }
                },
              ),
              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                  initialValue: newUnit,
                  decoration: const InputDecoration(labelText: 'Satuan'),
                  items: _componentUnits
                    .map(
                      (unit) => DropdownMenuItem(
                        value: unit,
                        child: Text(localizedUnitName(unit)),
                      ),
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
              child: Text(localizations?.cancel ?? 'Batal'),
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
              child: Text(localizations?.save ?? 'Simpan'),
            ),
          ],
        );
      },
    );
  }
}
