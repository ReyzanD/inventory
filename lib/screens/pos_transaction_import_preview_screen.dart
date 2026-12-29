import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import '../themes/app_colors.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import '../widgets/pos/product_selection_dialog.dart';
import '../widgets/pos/transaction_import_summary_card.dart';
import '../widgets/pos/transaction_item_editor.dart';
import '../widgets/shell/shell_models.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class PosTransactionImportPreviewScreen extends StatefulWidget {
  final List<PosTransaction> transactions;

  const PosTransactionImportPreviewScreen({
    super.key,
    required this.transactions,
  });

  @override
  State<PosTransactionImportPreviewScreen> createState() =>
      _PosTransactionImportPreviewScreenState();
}

class _PosTransactionImportPreviewScreenState
    extends State<PosTransactionImportPreviewScreen> {
  // Store edited transactions
  late List<PosTransaction> _editedTransactions;
  final Map<String, Map<int, String>> _productMappings =
      {}; // transactionId -> itemIndex -> productId

  @override
  void initState() {
    super.initState();
    _editedTransactions = List.from(widget.transactions);
  }

  /// Helper method to recalculate transaction totals and return updated transaction
  PosTransaction _recalculateTransactionTotal(
    PosTransaction transaction,
    List<PosTransactionItem> items,
  ) {
    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalItemPrice);
    final total = subtotal + transaction.tax - transaction.discount;

    return transaction.copyWith(items: items, subtotal: subtotal, total: total);
  }

  void _showNoProductsMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)?.noProductsAvailableHint ??
              'Belum ada produk. Tambahkan produk terlebih dahulu.',
        ),
        backgroundColor: context.appColors.warning,
      ),
    );
  }

  Future<void> _selectProduct(
    String transactionId,
    int itemIndex,
    PosTransactionItem item,
  ) async {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final products = provider.products;

    if (products.isEmpty) {
      _showNoProductsMessage();
      return;
    }

    // Find current product if exists
    Product? currentProduct;
    try {
      currentProduct = products.firstWhere((p) => p.id == item.productId);
    } catch (e) {
      // Product not found, that's okay
    }

    final selectedProduct = await showDialog<Product>(
      context: context,
      builder: (context) => ProductSelectionDialog(
        products: products,
        currentProduct: currentProduct,
        itemName: item.productName,
      ),
    );

    if (selectedProduct != null) {
      setState(() {
        // Store the mapping
        if (!_productMappings.containsKey(transactionId)) {
          _productMappings[transactionId] = {};
        }
        _productMappings[transactionId]![itemIndex] = selectedProduct.id;

        // Update the transaction item
        final transactionIndex = _editedTransactions.indexWhere(
          (t) => t.id == transactionId,
        );
        if (transactionIndex != -1) {
          final transaction = _editedTransactions[transactionIndex];
          final updatedItems = List<PosTransactionItem>.from(transaction.items);

          // Update the item with new product info
          updatedItems[itemIndex] = PosTransactionItem(
            productId: selectedProduct.id,
            productName: selectedProduct.name,
            quantity: item.quantity,
            unitPrice: selectedProduct.sellingPrice,
            totalItemPrice: selectedProduct.sellingPrice * item.quantity,
          );

          // Recalculate transaction totals
          _editedTransactions[transactionIndex] = _recalculateTransactionTotal(
            transaction,
            updatedItems,
          );
        }
      });
    }
  }

  Future<void> _editItemQuantity(
    String transactionId,
    int itemIndex,
    PosTransactionItem item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: item.quantity.toString());

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.editQuantityTitle ?? 'Ubah Jumlah'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n?.quantity ?? 'Jumlah',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            onPressed: () {
              final quantity = int.tryParse(controller.text) ?? item.quantity;
              if (quantity > 0) {
                _updateItemQuantity(transactionId, itemIndex, item, quantity);
              }
              Navigator.pop(dialogContext);
            },
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  void _updateItemQuantity(
    String transactionId,
    int itemIndex,
    PosTransactionItem item,
    int newQuantity,
  ) {
    setState(() {
      final transactionIndex = _editedTransactions.indexWhere(
        (t) => t.id == transactionId,
      );
      if (transactionIndex != -1) {
        final transaction = _editedTransactions[transactionIndex];
        final updatedItems = List<PosTransactionItem>.from(transaction.items);

        updatedItems[itemIndex] = PosTransactionItem(
          productId: item.productId,
          productName: item.productName,
          quantity: newQuantity,
          unitPrice: item.unitPrice,
          totalItemPrice: item.unitPrice * newQuantity,
          variantId: item.variantId,
          variantName: item.variantName,
          addOnIds: item.addOnIds,
          addOnNames: item.addOnNames,
          unitCogs: item.unitCogs,
        );

        // Recalculate transaction totals
        _editedTransactions[transactionIndex] = _recalculateTransactionTotal(
          transaction,
          updatedItems,
        );
      }
    });
  }

  void _removeItem(String transactionId, int itemIndex) {
    setState(() {
      final transactionIndex = _editedTransactions.indexWhere(
        (t) => t.id == transactionId,
      );
      if (transactionIndex != -1) {
        final transaction = _editedTransactions[transactionIndex];
        final updatedItems = List<PosTransactionItem>.from(transaction.items);
        updatedItems.removeAt(itemIndex);

        if (updatedItems.isEmpty) {
          // Remove transaction if no items left
          _editedTransactions.removeAt(transactionIndex);
        } else {
          // Recalculate transaction totals
          _editedTransactions[transactionIndex] = _recalculateTransactionTotal(
            transaction,
            updatedItems,
          );
        }
      }
    });
  }

  void _removeTransaction(int index) {
    setState(() {
      _editedTransactions.removeAt(index);
    });
  }

  Future<void> _editTax(
    String transactionId,
    PosTransaction transaction,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: editableRupiah(transaction.tax),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.editTaxTitle ?? 'Ubah Pajak'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: const [RupiahInputFormatter()],
          decoration: InputDecoration(
            labelText: l10n?.taxAmountLabel ?? 'Nominal pajak',
            border: const OutlineInputBorder(),
            prefixText: 'Rp ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            onPressed: () {
              final tax =
                  CurrencyUtils.tryParseRupiah(controller.text) ??
                  transaction.tax;
              _updateTransactionTax(transactionId, tax);
              Navigator.pop(dialogContext);
            },
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _editDiscount(
    String transactionId,
    PosTransaction transaction,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(
      text: editableRupiah(transaction.discount),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.editDiscountTitle ?? 'Ubah Diskon'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: const [RupiahInputFormatter()],
          decoration: InputDecoration(
            labelText: l10n?.discountAmountLabel ?? 'Nominal diskon',
            border: const OutlineInputBorder(),
            prefixText: 'Rp ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            onPressed: () {
              final discount =
                  CurrencyUtils.tryParseRupiah(controller.text) ??
                  transaction.discount;
              _updateTransactionDiscount(transactionId, discount);
              Navigator.pop(dialogContext);
            },
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  void _updateTransactionTax(String transactionId, double tax) {
    setState(() {
      final transactionIndex = _editedTransactions.indexWhere(
        (t) => t.id == transactionId,
      );
      if (transactionIndex != -1) {
        final transaction = _editedTransactions[transactionIndex];
        final updatedTransaction = transaction.copyWith(
          tax: tax,
          total: transaction.subtotal + tax - transaction.discount,
        );
        _editedTransactions[transactionIndex] = updatedTransaction;
      }
    });
  }

  void _updateTransactionDiscount(String transactionId, double discount) {
    setState(() {
      final transactionIndex = _editedTransactions.indexWhere(
        (t) => t.id == transactionId,
      );
      if (transactionIndex != -1) {
        final transaction = _editedTransactions[transactionIndex];
        final updatedTransaction = transaction.copyWith(
          discount: discount,
          total: transaction.subtotal + transaction.tax - discount,
        );
        _editedTransactions[transactionIndex] = updatedTransaction;
      }
    });
  }

  Future<void> _addItemToTransaction(String transactionId) async {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final products = provider.products;

    if (products.isEmpty) {
      _showNoProductsMessage();
      return;
    }

    final selectedProduct = await showDialog<Product>(
      context: context,
      builder: (context) =>
          ProductSelectionDialog(products: products, itemName: ''),
    );

    if (!mounted) return;
    if (selectedProduct != null) {
      final l10n = AppLocalizations.of(context);
      // Ask for quantity
      final quantityController = TextEditingController(text: '1');
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n?.addItem ?? 'Tambah Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.productLabel(selectedProduct.name) ??
                    'Produk: ${selectedProduct.name}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n?.quantity ?? 'Jumlah',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n?.cancel ?? 'Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n?.add ?? 'Tambah'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        final quantity = int.tryParse(quantityController.text) ?? 1;
        if (quantity > 0) {
          setState(() {
            final transactionIndex = _editedTransactions.indexWhere(
              (t) => t.id == transactionId,
            );
            if (transactionIndex != -1) {
              final transaction = _editedTransactions[transactionIndex];
              final updatedItems = List<PosTransactionItem>.from(
                transaction.items,
              );

              // Add new item
              updatedItems.add(
                PosTransactionItem(
                  productId: selectedProduct.id,
                  productName: selectedProduct.name,
                  quantity: quantity,
                  unitPrice: selectedProduct.sellingPrice,
                  totalItemPrice: selectedProduct.sellingPrice * quantity,
                ),
              );

              // Recalculate transaction totals
              _editedTransactions[transactionIndex] =
                  _recalculateTransactionTotal(transaction, updatedItems);
            }
          });
        }
      }
      quantityController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isEmpty = _editedTransactions.isEmpty;

    return Scaffold(
      appBar: PageHeader(
        title: l10n?.reviewTransactionsTitle ?? 'Tinjau & Edit Transaksi',
        forceBackButton: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.empty,
                            size: 56,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n?.noTransactionsToImport ??
                                'Tidak ada transaksi untuk diimpor',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: TransactionImportSummaryCard(
                              transactions: _editedTransactions,
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              itemCount: _editedTransactions.length,
                              itemBuilder: (context, index) {
                                final transaction = _editedTransactions[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ExpansionTile(
                                    leading: IconButton(
                                      icon: Icon(
                                        AppIcons.delete,
                                        color: colors.danger,
                                      ),
                                      onPressed: () => _removeTransaction(index),
                                      tooltip:
                                          l10n?.removeTransactionTooltip ??
                                          'Hapus transaksi',
                                    ),
                                    title: Text(
                                      l10n?.transactionNumberLabel(
                                            '${index + 1}',
                                          ) ??
                                          'Transaksi ${index + 1}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${transaction.items.length} ${l10n?.items ?? 'item'} • '
                                      '${transaction.paymentMethodName} • '
                                      '${CurrencyUtils.formatRupiah(transaction.total)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontFeatures: _tabularFigures,
                                      ),
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          children: [
                                            // Transaction details
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  '${l10n?.dateLabel ?? 'Tanggal'}: '
                                                  '${transaction.transactionDateFormatted}',
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(fontSize: 13),
                                                ),
                                                Text(
                                                  'ID: ${transaction.id}',
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(fontSize: 13),
                                                ),
                                              ],
                                            ),
                                            const Divider(),
                                            // Items list
                                            ...transaction.items.asMap().entries
                                                .map((entry) {
                                                  final itemIndex = entry.key;
                                                  final item = entry.value;
                                                  return TransactionItemEditor(
                                                    item: item,
                                                    itemIndex: itemIndex,
                                                    onEditQuantity: (idx, itm) =>
                                                        _editItemQuantity(
                                                          transaction.id,
                                                          idx,
                                                          itm,
                                                        ),
                                                    onSelectProduct:
                                                        (idx, itm) =>
                                                            _selectProduct(
                                                              transaction.id,
                                                              idx,
                                                              itm,
                                                            ),
                                                    onRemoveItem: (idx) =>
                                                        _removeItem(
                                                          transaction.id,
                                                          idx,
                                                        ),
                                                  );
                                                }),
                                            const Divider(),
                                            // Add item button
                                            OutlinedButton.icon(
                                              icon: const Icon(Icons.add),
                                              label: Text(
                                                l10n?.addItem ??
                                                    'Tambah Item',
                                              ),
                                              onPressed: () =>
                                                  _addItemToTransaction(
                                                    transaction.id,
                                                  ),
                                            ),
                                            const SizedBox(height: 8),
                                            const Divider(),
                                            // Transaction totals with edit buttons
                                            _totalRow(
                                              context,
                                              l10n?.subtotal ?? 'Subtotal:',
                                              CurrencyUtils.formatRupiah(
                                                transaction.subtotal,
                                              ),
                                            ),
                                            _totalRow(
                                              context,
                                              l10n?.tax ?? 'Pajak',
                                              CurrencyUtils.formatRupiah(
                                                transaction.tax,
                                              ),
                                              onEdit: () => _editTax(
                                                transaction.id,
                                                transaction,
                                              ),
                                              editTooltip:
                                                  l10n?.editTaxTitle ??
                                                  'Ubah Pajak',
                                            ),
                                            _totalRow(
                                              context,
                                              l10n?.discount ?? 'Diskon',
                                              CurrencyUtils.formatRupiah(
                                                transaction.discount,
                                              ),
                                              onEdit: () => _editDiscount(
                                                transaction.id,
                                                transaction,
                                              ),
                                              editTooltip:
                                                  l10n?.editDiscountTitle ??
                                                  'Ubah Diskon',
                                            ),
                                            const Divider(),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  l10n?.total ?? 'Total',
                                                  style: theme
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                                Text(
                                                  CurrencyUtils.formatRupiah(
                                                    transaction.total,
                                                  ),
                                                  style: theme.textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: colors.accent,
                                                        fontFeatures:
                                                            _tabularFigures,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          // Action buttons
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(
                top: BorderSide(color: colors.border, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 160,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, null),
                        child: Text(l10n?.cancel ?? 'Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 200,
                      height: 44,
                      child: FilledButton(
                        key: const Key('import-transactions-confirm'),
                        onPressed: isEmpty
                            ? null
                            : () =>
                                  Navigator.pop(context, _editedTransactions),
                        child: Text(
                          l10n?.importTransactionsAction ?? 'Impor Transaksi',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalRow(
    BuildContext context,
    String label,
    String value, {
    VoidCallback? onEdit,
    String? editTooltip,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit, size: 16),
                onPressed: onEdit,
                tooltip: editTooltip,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }
}
