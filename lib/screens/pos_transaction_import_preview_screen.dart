import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';
import '../utils/app_icons.dart';
import '../widgets/pos/transaction_import_summary_card.dart';
import '../widgets/pos/product_selection_dialog.dart';
import '../widgets/pos/transaction_item_editor.dart';

class PosTransactionImportPreviewScreen extends StatefulWidget {
  final List<PosTransaction> transactions;

  const PosTransactionImportPreviewScreen({
    Key? key,
    required this.transactions,
  }) : super(key: key);

  @override
  _PosTransactionImportPreviewScreenState createState() =>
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

  Future<void> _selectProduct(
    String transactionId,
    int itemIndex,
    PosTransactionItem item,
  ) async {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final products = provider.products;

    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No products available. Please add products first.'),
          backgroundColor: Colors.orange,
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
          final subtotal = updatedItems.fold(
            0.0,
            (sum, item) => sum + item.totalItemPrice,
          );
          final tax = transaction.tax;
          final discount = transaction.discount;
          final total = subtotal + tax - discount;

          _editedTransactions[transactionIndex] = PosTransaction(
            id: transaction.id,
            items: updatedItems,
            subtotal: subtotal,
            tax: tax,
            discount: discount,
            total: total,
            transactionDate: transaction.transactionDate,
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
        );

        // Recalculate transaction totals
        final subtotal = updatedItems.fold(
          0.0,
          (sum, item) => sum + item.totalItemPrice,
        );
        final tax = transaction.tax;
        final discount = transaction.discount;
        final total = subtotal + tax - discount;

        _editedTransactions[transactionIndex] = PosTransaction(
          id: transaction.id,
          items: updatedItems,
          subtotal: subtotal,
          tax: tax,
          discount: discount,
          total: total,
          transactionDate: transaction.transactionDate,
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
          final subtotal = updatedItems.fold(
            0.0,
            (sum, item) => sum + item.totalItemPrice,
          );
          final tax = transaction.tax;
          final discount = transaction.discount;
          final total = subtotal + tax - discount;

          _editedTransactions[transactionIndex] = PosTransaction(
            id: transaction.id,
            items: updatedItems,
            subtotal: subtotal,
            tax: tax,
            discount: discount,
            total: total,
            transactionDate: transaction.transactionDate,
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
      text: transaction.tax.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Tax'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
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
              final tax = double.tryParse(controller.text) ?? transaction.tax;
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
      text: transaction.discount.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Discount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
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
                  double.tryParse(controller.text) ?? transaction.discount;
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
        final total = transaction.subtotal + tax - transaction.discount;

        _editedTransactions[transactionIndex] = PosTransaction(
          id: transaction.id,
          items: transaction.items,
          subtotal: transaction.subtotal,
          tax: tax,
          discount: transaction.discount,
          total: total,
          paymentMethod: transaction.paymentMethod,
          transactionDate: transaction.transactionDate,
        );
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
        final total = transaction.subtotal + transaction.tax - discount;

        _editedTransactions[transactionIndex] = PosTransaction(
          id: transaction.id,
          items: transaction.items,
          subtotal: transaction.subtotal,
          tax: transaction.tax,
          discount: discount,
          total: total,
          paymentMethod: transaction.paymentMethod,
          transactionDate: transaction.transactionDate,
        );
      }
    });
  }

  Future<void> _addItemToTransaction(String transactionId) async {
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final products = provider.products;

    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No products available. Please add products first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final selectedProduct = await showDialog<Product>(
      context: context,
      builder: (context) =>
          ProductSelectionDialog(products: products, itemName: ''),
    );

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
              final subtotal = updatedItems.fold(
                0.0,
                (sum, item) => sum + item.totalItemPrice,
              );
              final tax = transaction.tax;
              final discount = transaction.discount;
              final total = subtotal + tax - discount;

              _editedTransactions[transactionIndex] = PosTransaction(
                id: transaction.id,
                items: updatedItems,
                subtotal: subtotal,
                tax: tax,
                discount: discount,
                total: total,
                paymentMethod: transaction.paymentMethod,
                transactionDate: transaction.transactionDate,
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
      appBar: AppBar(
        title: const Text('Review & Edit Transactions'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _editedTransactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.empty, size: 64, color: Colors.grey),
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
                            icon: Icon(AppIcons.delete, color: Colors.red),
                            onPressed: () => _removeTransaction(index),
                            tooltip: 'Remove Transaction',
                          ),
                          title: Text(
                            'Transaction ${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${transaction.items.length} item(s) • ${CurrencyUtils.formatRupiah(transaction.total)}',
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
                                              color: Theme.of(
                                                context,
                                              ).primaryColor,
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
                        color: Colors.black.withOpacity(0.1),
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
