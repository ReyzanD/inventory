import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import '../utils/app_icons.dart';
import '../widgets/pos/transaction_import_summary_card.dart';
import '../widgets/pos/product_selection_dialog.dart';
import '../widgets/pos/transaction_item_editor.dart';
import '../themes/app_colors.dart';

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

    return PosTransaction(
      id: transaction.id,
      items: items,
      subtotal: subtotal,
      tax: transaction.tax,
      discount: transaction.discount,
      total: total,
      paymentMethod: transaction.paymentMethod,
      transactionDate: transaction.transactionDate,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'No products available. Please add products first.',
          ),
          backgroundColor: context.appColors.warning,
        ),
      );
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

  void _editItemQuantity(
    String transactionId,
    int itemIndex,
    PosTransactionItem item,
  ) {
    final controller = TextEditingController(text: item.quantity.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Quantity'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Quantity',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = int.tryParse(controller.text) ?? item.quantity;
              if (quantity > 0) {
                _updateItemQuantity(transactionId, itemIndex, item, quantity);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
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

  void _editTax(String transactionId, PosTransaction transaction) {
    final controller = TextEditingController(
      text: editableRupiah(transaction.tax),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Tax'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: const [RupiahInputFormatter()],
          decoration: const InputDecoration(
            labelText: 'Tax Amount',
            border: OutlineInputBorder(),
            prefixText: 'Rp ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final tax =
                  CurrencyUtils.tryParseRupiah(controller.text) ??
                  transaction.tax;
              _updateTransactionTax(transactionId, tax);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editDiscount(String transactionId, PosTransaction transaction) {
    final controller = TextEditingController(
      text: editableRupiah(transaction.discount),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Discount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: const [RupiahInputFormatter()],
          decoration: const InputDecoration(
            labelText: 'Discount Amount',
            border: OutlineInputBorder(),
            prefixText: 'Rp ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final discount =
                  CurrencyUtils.tryParseRupiah(controller.text) ??
                  transaction.discount;
              _updateTransactionDiscount(transactionId, discount);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _updateTransactionTax(String transactionId, double tax) {
    setState(() {
      final transactionIndex = _editedTransactions.indexWhere(
        (t) => t.id == transactionId,
      );
      if (transactionIndex != -1) {
        final transaction = _editedTransactions[transactionIndex];
        final updatedTransaction = PosTransaction(
          id: transaction.id,
          items: transaction.items,
          subtotal: transaction.subtotal,
          tax: tax,
          discount: transaction.discount,
          total: transaction.subtotal + tax - transaction.discount,
          paymentMethod: transaction.paymentMethod,
          transactionDate: transaction.transactionDate,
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
        final updatedTransaction = PosTransaction(
          id: transaction.id,
          items: transaction.items,
          subtotal: transaction.subtotal,
          tax: transaction.tax,
          discount: discount,
          total: transaction.subtotal + transaction.tax - discount,
          paymentMethod: transaction.paymentMethod,
          transactionDate: transaction.transactionDate,
        );
        _editedTransactions[transactionIndex] = updatedTransaction;
      }
    });
  }

  Future<void> _addItemToTransaction(String transactionId) async {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final products = provider.products;

    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'No products available. Please add products first.',
          ),
          backgroundColor: context.appColors.warning,
        ),
      );
      return;
    }

    final selectedProduct = await showDialog<Product>(
      context: context,
      builder: (context) =>
          ProductSelectionDialog(products: products, itemName: ''),
    );

    if (!mounted) return;
    if (selectedProduct != null) {
      // Ask for quantity
      final quantityController = TextEditingController(text: '1');
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Add Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Product: ${selectedProduct.name}'),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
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
              final updatedTransaction = PosTransaction(
                id: transaction.id,
                items: updatedItems,
                subtotal: 0.0, // Will be recalculated
                tax: transaction.tax,
                discount: transaction.discount,
                total: 0.0, // Will be recalculated
                paymentMethod: transaction.paymentMethod,
                transactionDate: transaction.transactionDate,
              );
              _editedTransactions[transactionIndex] =
                  _recalculateTransactionTotal(
                    updatedTransaction,
                    updatedItems,
                  );
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review & Edit Transactions')),
      body: _editedTransactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.empty,
                    size: 64,
                    color: context.appColors.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No transactions to import',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Summary card
                TransactionImportSummaryCard(transactions: _editedTransactions),
                // Transactions list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _editedTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = _editedTransactions[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ExpansionTile(
                          leading: IconButton(
                            icon: Icon(
                              AppIcons.delete,
                              color: context.appColors.danger,
                            ),
                            onPressed: () => _removeTransaction(index),
                            tooltip: 'Remove Transaction',
                          ),
                          title: Text(
                            'Transaction ${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${transaction.items.length} item(s) • '
                            '${transaction.paymentMethodName} • '
                            '${CurrencyUtils.formatRupiah(transaction.total)}',
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  // Transaction details
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Date: ${transaction.transactionDateFormatted}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                      Text(
                                        'ID: ${transaction.id}',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  // Items list
                                  ...transaction.items.asMap().entries.map((
                                    entry,
                                  ) {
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
                                      onSelectProduct: (idx, itm) =>
                                          _selectProduct(
                                            transaction.id,
                                            idx,
                                            itm,
                                          ),
                                      onRemoveItem: (idx) =>
                                          _removeItem(transaction.id, idx),
                                    );
                                  }),
                                  const Divider(),
                                  // Add item button
                                  OutlinedButton.icon(
                                    icon: Icon(Icons.add),
                                    label: const Text('Add Item'),
                                    onPressed: () =>
                                        _addItemToTransaction(transaction.id),
                                  ),
                                  const SizedBox(height: 8),
                                  const Divider(),
                                  // Transaction totals with edit buttons
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Subtotal:'),
                                      Text(
                                        CurrencyUtils.formatRupiah(
                                          transaction.subtotal,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Text('Tax:'),
                                          IconButton(
                                            icon: Icon(Icons.edit, size: 16),
                                            onPressed: () => _editTax(
                                              transaction.id,
                                              transaction,
                                            ),
                                            tooltip: 'Edit Tax',
                                            padding: EdgeInsets.zero,
                                            constraints: BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        CurrencyUtils.formatRupiah(
                                          transaction.tax,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          const Text('Discount:'),
                                          IconButton(
                                            icon: Icon(Icons.edit, size: 16),
                                            onPressed: () => _editDiscount(
                                              transaction.id,
                                              transaction,
                                            ),
                                            tooltip: 'Edit Discount',
                                            padding: EdgeInsets.zero,
                                            constraints: BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        CurrencyUtils.formatRupiah(
                                          transaction.discount,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total:',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      Text(
                                        CurrencyUtils.formatRupiah(
                                          transaction.total,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: context.appColors.accent,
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
                // Action buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, null),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _editedTransactions.isEmpty
                              ? null
                              : () =>
                                    Navigator.pop(context, _editedTransactions),
                          child: const Text('Import Transactions'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
