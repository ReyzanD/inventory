import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/product.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';
import '../../themes/app_colors.dart';

/// Isian item penjualan yang ditambahkan kasir langsung di POS.
///
/// Bila [productId] null, item diketik manual: tidak terhubung ke stok
/// inventori dan diberi HPP 0. Bila [productId] terisi, item memakai produk
/// inventori sehingga stoknya ikut berkurang saat transaksi diproses.
class ManualSaleItemInput {
  final String name;
  final double unitPrice;
  final int quantity;
  final String? productId;

  const ManualSaleItemInput({
    required this.name,
    required this.unitPrice,
    required this.quantity,
    this.productId,
  });

  bool get isLinkedToProduct => productId != null;

  double get totalPrice => unitPrice * quantity;
}

class ManualSaleItemDialog extends StatefulWidget {
  /// Produk inventori yang bisa dipilih sebagai sumber item. Bila kosong,
  /// dialog hanya menerima isian manual.
  final List<Product> products;

  const ManualSaleItemDialog({super.key, this.products = const []});

  static Future<ManualSaleItemInput?> show(
    BuildContext context, {
    List<Product> products = const [],
  }) {
    return showDialog<ManualSaleItemInput>(
      context: context,
      builder: (context) => ManualSaleItemDialog(products: products),
    );
  }

  @override
  State<ManualSaleItemDialog> createState() => _ManualSaleItemDialogState();
}

class _ManualSaleItemDialogState extends State<ManualSaleItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _searchController = TextEditingController();

  /// Produk sumber item, null berarti isian manual.
  Product? _selectedProduct;

  static const int _maxSearchResults = 8;

  /// Produk yang cocok dengan kata kunci pencarian.
  List<Product> get _filteredProducts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.products.take(_maxSearchResults).toList();
    return widget.products
        .where(
          (product) =>
              product.name.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query),
        )
        .take(_maxSearchResults)
        .toList();
  }

  double get _unitPrice =>
      CurrencyUtils.tryParseRupiah(_priceController.text) ?? 0;

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Pilih produk sumber item. Memilih produk mengisi nama dan harga dari
  /// produk; membatalkan pilihan mengosongkan keduanya.
  void _selectProduct(Product? product) {
    setState(() {
      _selectedProduct = product;
      _searchController.clear();
      if (product == null) {
        _nameController.clear();
        _priceController.clear();
      } else {
        _nameController.text = product.name;
        _priceController.text = CurrencyUtils.formatNumber(
          product.sellingPrice,
        );
      }
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ManualSaleItemInput(
        name: _nameController.text.trim(),
        unitPrice: _unitPrice,
        quantity: _quantity,
        productId: _selectedProduct?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final previewTotal = _unitPrice > 0 && _quantity > 0
        ? _unitPrice * _quantity
        : 0.0;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(l10n?.manualSaleDialogTitle ?? 'Tambah Item Manual'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n?.manualSaleDialogBody ??
                      'Tambahkan item ke keranjang. Item dari produk akan '
                          'mengurangi stok; item yang diketik tidak.',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                if (widget.products.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (_selectedProduct == null) ...[
                    TextField(
                      key: const Key('manual-sale-product-search'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText:
                            l10n?.manualSaleSearchLabel ??
                            'Cari produk di inventori (opsional)',
                        labelStyle: const TextStyle(fontSize: 13),
                        prefixIcon: const Icon(Icons.search, size: 18),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 6),
                    if (_filteredProducts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          l10n?.manualSaleSearchEmpty ??
                              'Produk tidak ditemukan',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 192),
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemExtent: 48,
                          itemCount: _filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = _filteredProducts[index];
                            return ListTile(
                              key: Key('manual-sale-product-${product.id}'),
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                              ),
                              title: Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14),
                              ),
                              trailing: Text(
                                CurrencyUtils.formatRupiah(
                                  product.sellingPrice,
                                ),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              onTap: () => _selectProduct(product),
                            );
                          },
                        ),
                      ),
                  ] else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedProduct!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const Key('manual-sale-product-clear'),
                            onPressed: () => _selectProduct(null),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 28),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n?.manualSaleChangeProduct ?? 'Ganti',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('manual-sale-name-field'),
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n?.manualSaleNameLabel ?? 'Nama item',
                    labelStyle: const TextStyle(fontSize: 13),
                    hintText:
                        l10n?.manualSaleNameHint ??
                        'mis. Jasa bungkus atau produk kustom',
                    border: const OutlineInputBorder(),
                    helperText: _selectedProduct == null
                        ? null
                        : (l10n?.manualSaleLinkedHint ??
                              'Stok produk ini akan dikurangi.'),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n?.manualSaleNameRequired ??
                          'Nama item wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: const Key('manual-sale-price-field'),
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText:
                              l10n?.manualSalePriceLabel ?? 'Harga satuan',
                          labelStyle: const TextStyle(fontSize: 13),
                          prefixText: 'Rp ',
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: const [RupiahInputFormatter()],
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() {}),
                        validator: (value) {
                          final parsed = CurrencyUtils.tryParseRupiah(value);
                          if (parsed == null || parsed <= 0) {
                            return l10n?.manualSalePricePositive ??
                                'Harga harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('manual-sale-quantity-field'),
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: l10n?.manualSaleQuantityLabel ?? 'Jumlah',
                          labelStyle: const TextStyle(fontSize: 13),
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 1) {
                            return l10n?.manualSaleQuantityInvalid ??
                                'Jumlah minimal 1';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.subtotal ?? 'Subtotal',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyUtils.formatRupiah(previewTotal),
                        key: const Key('manual-sale-subtotal-preview'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.appColors.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Batal'),
        ),
        FilledButton(
          key: const Key('manual-sale-submit'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _submit,
          child: Text(l10n?.manualSaleAddButton ?? 'Tambah ke Keranjang'),
        ),
      ],
    );
  }
}
