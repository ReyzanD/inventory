import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';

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
  final Map<String, Map<int, String>> _productMappings = {}; // transactionId -> itemIndex -> productId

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
      builder: (context) => _ProductSelectionDialog(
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
    final controller = TextEditingController(
      text: item.quantity.toString(),
    );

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
                  const Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey,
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
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Summary',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Transactions: ${_editedTransactions.length}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'Total Items: ${_editedTransactions.fold(0, (sum, t) => sum + t.items.length)}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          'Total Value: ${CurrencyUtils.formatRupiah(_editedTransactions.fold(0.0, (sum, t) => sum + t.total))}',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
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
                            icon: const Icon(Icons.delete, color: Colors.red),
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
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      Text(
                                        'ID: ${transaction.id}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  // Items list
                                  ...transaction.items.asMap().entries.map(
                                    (entry) {
                                      final itemIndex = entry.key;
                                      final item = entry.value;
                                      return Card(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        color: Colors.grey[100],
                                        child: ListTile(
                                          title: Text(
                                            item.productName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text('Product ID: ${item.productId}'),
                                              Text(
                                                'Qty: ${item.quantity} × ${CurrencyUtils.formatRupiah(item.unitPrice)} = ${CurrencyUtils.formatRupiah(item.totalItemPrice)}',
                                              ),
                                            ],
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit),
                                                onPressed: () =>
                                                    _editItemQuantity(
                                                  transaction.id,
                                                  itemIndex,
                                                  item,
                                                ),
                                                tooltip: 'Edit Quantity',
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.swap_horiz,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () => _selectProduct(
                                                  transaction.id,
                                                  itemIndex,
                                                  item,
                                                ),
                                                tooltip: 'Change Product',
                                              ),
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.delete,
                                                  color: Colors.red,
                                                ),
                                                onPressed: () => _removeItem(
                                                  transaction.id,
                                                  itemIndex,
                                                ),
                                                tooltip: 'Remove Item',
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const Divider(),
                                  // Transaction totals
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
                                  if (transaction.tax > 0)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Tax:'),
                                        Text(
                                          CurrencyUtils.formatRupiah(
                                            transaction.tax,
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (transaction.discount > 0)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Discount:'),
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
                                              color:
                                                  Theme.of(context).primaryColor,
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
                              : () => Navigator.pop(
                                    context,
                                    _editedTransactions,
                                  ),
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

class _ProductSelectionDialog extends StatelessWidget {
  final List<Product> products;
  final Product? currentProduct;
  final String itemName;

  const _ProductSelectionDialog({
    required this.products,
    this.currentProduct,
    required this.itemName,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Product'),
          if (itemName.isNotEmpty)
            Text(
              'For: $itemName',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: products.isEmpty
            ? const Center(
                child: Text('No products available'),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  final isSelected = currentProduct?.id == product.id;
                  
                  return ListTile(
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ),
                    title: Text(product.name),
                    subtitle: Text(
                      '${CurrencyUtils.formatRupiah(product.sellingPrice)} • ${product.category}',
                    ),
                    onTap: () => Navigator.pop(context, product),
                    selected: isSelected,
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

