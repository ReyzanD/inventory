import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

/// Isian satu kali restock, sebelum ditulis lewat `SupplierRestockService`.
class RestockInput {
  final InventoryItem item;
  final double quantity;
  final double unitCost;
  final bool recordExpense;
  final String? note;

  const RestockInput({
    required this.item,
    required this.quantity,
    required this.unitCost,
    required this.recordExpense,
    this.note,
  });

  double get total => quantity * unitCost;
}

/// Dialog "Tambah Stok": pilih item, jumlah, dan harga beli per satuan.
class RestockDialog extends StatefulWidget {
  final List<InventoryItem> items;
  final InventoryItem? initialItem;
  final String supplierName;

  /// Jumlah awal, mis. saran restock dari riwayat penjualan.
  final double? initialQuantity;

  const RestockDialog({
    super.key,
    required this.items,
    required this.supplierName,
    this.initialItem,
    this.initialQuantity,
  });

  static Future<RestockInput?> show(
    BuildContext context, {
    required List<InventoryItem> items,
    required String supplierName,
    InventoryItem? initialItem,
    double? initialQuantity,
  }) {
    return showDialog<RestockInput>(
      context: context,
      builder: (context) => RestockDialog(
        items: items,
        supplierName: supplierName,
        initialItem: initialItem,
        initialQuantity: initialQuantity,
      ),
    );
  }

  @override
  State<RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<RestockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _unitCostController = TextEditingController();
  final _noteController = TextEditingController();
  InventoryItem? _selectedItem;
  bool _recordExpense = true;

  @override
  void initState() {
    super.initState();
    // DropdownButton mencocokkan nilai berdasarkan identitas objek, jadi item
    // awal harus diambil dari daftar yang sama; kalau pemanggil mengirim
    // salinan lain, dialog akan gagal membangun dropdown.
    final desired =
        widget.initialItem ??
        (widget.items.length == 1 ? widget.items.first : null);
    if (desired != null) {
      _selectedItem = widget.items.firstWhere(
        (item) => item.id == desired.id,
        orElse: () => desired,
      );
      _unitCostController.text = editableRupiah(_selectedItem!.costPerUnit);
    }
    final initialQuantity = widget.initialQuantity;
    if (initialQuantity != null && initialQuantity > 0) {
      _quantityController.text = initialQuantity == initialQuantity.roundToDouble()
          ? initialQuantity.toStringAsFixed(0)
          : initialQuantity.toString();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitCostController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _quantity =>
      double.tryParse(_quantityController.text.trim().replaceAll(',', '.')) ??
      0;
  double get _unitCost =>
      CurrencyUtils.tryParseRupiah(_unitCostController.text) ?? 0;

  void _submit() {
    // Validasi selalu dijalankan supaya kasir melihat alasan simpan ditolak
    // (mis. belum memilih item), bukan tombol yang seolah tidak bereaksi.
    if (!_formKey.currentState!.validate()) return;
    if (_selectedItem == null) return;

    Navigator.of(context).pop(
      RestockInput(
        item: _selectedItem!,
        quantity: _quantity,
        unitCost: _unitCost,
        recordExpense: _recordExpense,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unit = _selectedItem?.unit ?? '';

    return AlertDialog(
      title: Text(l10n?.addStockDialogTitle ?? 'Tambah Stok'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.restockDialogBody(widget.supplierName) ??
                      'Stok masuk dari ${widget.supplierName}. Item akan dikaitkan '
                          'ke supplier ini dan harga beli terakhir menjadi HPP baru.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<InventoryItem>(
                  key: const Key('restock-item-field'),
                  initialValue: _selectedItem,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText:
                        l10n?.inventoryItemLabel ?? 'Item inventori',
                    border: const OutlineInputBorder(),
                  ),
                  items: widget.items
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text('${item.name} (${item.unit})'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedItem = value;
                      if (value != null) {
                        _unitCostController.text = editableRupiah(
                          value.costPerUnit,
                        );
                      }
                    });
                  },
                  validator: (value) => value == null
                      ? (l10n?.selectSuppliedItemError ??
                            'Pilih item yang dipasok')
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('restock-quantity-field'),
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: l10n?.quantity ?? 'Jumlah',
                          suffixText: unit.isEmpty ? null : unit,
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final parsed = double.tryParse(
                            (value ?? '').trim().replaceAll(',', '.'),
                          );
                          if (parsed == null || parsed <= 0) {
                            return l10n?.amountMustBePositive ??
                                'Jumlah harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('restock-unit-cost-field'),
                        controller: _unitCostController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.unitCostLabel ?? 'Harga beli / satuan',
                          prefixText: 'Rp ',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: const [RupiahInputFormatter()],
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final parsed = CurrencyUtils.tryParseRupiah(value);
                          if (parsed == null || parsed < 0) {
                            return l10n?.invalidPriceError ?? 'Harga tidak valid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('restock-note-field'),
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText:
                        l10n?.noteOptionalLabel ?? 'Catatan (opsional)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  key: const Key('restock-record-expense'),
                  contentPadding: EdgeInsets.zero,
                  value: _recordExpense,
                  onChanged: (value) =>
                      setState(() => _recordExpense = value ?? false),
                  title: Text(
                    l10n?.recordAsExpenseLabel ??
                        'Catat sebagai pengeluaran',
                  ),
                  subtitle: Text(
                    l10n?.restockExpenseHint ??
                        'Masuk ke laporan keuangan sebagai pembelian bahan baku.',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n?.restockTotalLabel(
                          CurrencyUtils.formatRupiah(_quantity * _unitCost),
                        ) ??
                        'Total belanja: ${CurrencyUtils.formatRupiah(_quantity * _unitCost)}',
                    key: const Key('restock-total'),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        FilledButton(
          key: const Key('restock-submit'),
          onPressed: _submit,
          child: Text(l10n?.saveStockAction ?? 'Simpan Stok'),
        ),
      ],
    );
  }
}
