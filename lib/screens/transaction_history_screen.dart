import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/inventory_transaction.dart';
import '../services/audit_service.dart';
import '../utils/error_handler.dart';
import '../utils/filter_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/app_localizations.dart';
import '../providers/inventory_provider.dart';

// Helper class for grouped transactions
class _ProductTransactionGroup {
  final String? productName;
  final String? productId; // For cancelled transactions
  final TransactionType type;
  final DateTime timestamp;
  final List<InventoryTransaction> transactions;
  final int itemCount;

  _ProductTransactionGroup({
    this.productName,
    this.productId,
    required this.type,
    required this.timestamp,
    required this.transactions,
  }) : itemCount = transactions.length;
}

// Extension for TransactionType to add helper methods
extension TransactionTypeExtension on TransactionType {
  IconData getIcon() {
    switch (this) {
      case TransactionType.addition:
        return Icons.add;
      case TransactionType.deduction:
        return Icons.remove;
      case TransactionType.transfer:
        return Icons.swap_horiz;
    }
  }

  Color getColor() {
    switch (this) {
      case TransactionType.addition:
        return Colors.green;
      case TransactionType.deduction:
        return Colors.red;
      case TransactionType.transfer:
        return Colors.blue;
    }
  }

  String getTypeDisplay() {
    switch (this) {
      case TransactionType.addition:
        return 'Added';
      case TransactionType.deduction:
        return 'Removed';
      case TransactionType.transfer:
        return 'Transferred';
    }
  }
}

class TransactionHistoryScreen extends StatefulWidget {
  @override
  _TransactionHistoryScreenState createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _searchQuery = '';
  TransactionType? _selectedFilter;
  final AuditService _auditService = AuditService();

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations!.transactionHistory),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<InventoryTransaction>>(
        future: _auditService.auditTrail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Error loading transactions',
                    style: TextStyle(fontSize: 18, color: Colors.red),
                  ),
                  SizedBox(height: 8),
                  Text(
                    ErrorHandler.getUserFriendlyMessage(snapshot.error),
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {}); // Retry by rebuilding
                    },
                    child: Text(localizations.retry),
                  ),
                ],
              ),
            );
          }

          // Get transactions and apply filters using helper utilities
          List<InventoryTransaction> allTransactions =
              FilterHelper.applyTransactionFilters(
                transactions: snapshot.data ?? [],
                searchQuery: _searchQuery,
                type: _selectedFilter,
              );

          // Group transactions by product
          final groupedTransactions = _groupTransactionsByProduct(
            allTransactions,
          );

          return Column(
            children: [
              // Search and filter bar
              Container(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PopupMenuButton<TransactionType?>(
                            initialValue: _selectedFilter,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey[100],
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.filter_list, size: 16),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _selectedFilter == null
                                          ? localizations.allTransactions
                                          : _getTransactionTypeString(
                                              _selectedFilter!,
                                              localizations,
                                            ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: null,
                                child: Text(localizations.allTransactions),
                              ),
                              PopupMenuItem(
                                value: TransactionType.addition,
                                child: Text(localizations.additions),
                              ),
                              PopupMenuItem(
                                value: TransactionType.deduction,
                                child: Text(localizations.deductions),
                              ),
                              PopupMenuItem(
                                value: TransactionType.transfer,
                                child: Text(localizations.transfers),
                              ),
                            ],
                            onSelected: (TransactionType? type) {
                              setState(() {
                                _selectedFilter = type;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = null;
                            });
                          },
                          child: Text(localizations.clear),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Transactions list
              Expanded(
                child: groupedTransactions.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.history,
                        title: 'No transaction history found',
                        subtitle:
                            'All your inventory transactions will appear here',
                      )
                    : Consumer<InventoryProvider>(
                        builder: (context, inventoryProvider, child) {
                          return ListView.builder(
                            itemCount: groupedTransactions.length,
                            itemBuilder: (context, index) {
                              final group = groupedTransactions[index];

                              // Get product name - if productId exists, look it up
                              String? displayProductName = group.productName;
                              if (displayProductName == null &&
                                  group.productId != null) {
                                try {
                                  final product = inventoryProvider.products
                                      .firstWhere(
                                        (p) => p.id == group.productId,
                                      );
                                  displayProductName = product.name;
                                } catch (e) {
                                  // Product not found, use productId as fallback
                                  displayProductName = group.productId;
                                }
                              }

                              return Card(
                                margin: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: InkWell(
                                  onTap: () => _showProductTransactionDetails(
                                    context,
                                    group,
                                  ),
                                  child: ListTile(
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: group.type
                                            .getColor()
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Icon(
                                        group.type.getIcon(),
                                        color: group.type.getColor(),
                                      ),
                                    ),
                                    title: Text(
                                      displayProductName ??
                                          'Transaksi Inventory',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 4),
                                        Text(
                                          '${group.type.getTypeDisplay()} • ${group.itemCount} item(s)',
                                          style: TextStyle(
                                            color: group.type.getColor(),
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          DateFormat(
                                            'MMM dd, yyyy HH:mm',
                                          ).format(group.timestamp),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getTransactionTypeString(
    TransactionType type,
    AppLocalizations localizations,
  ) {
    switch (type) {
      case TransactionType.addition:
        return localizations.additions;
      case TransactionType.deduction:
        return localizations.deductions;
      case TransactionType.transfer:
        return localizations.transfers;
    }
  }

  // Group transactions by product
  List<_ProductTransactionGroup> _groupTransactionsByProduct(
    List<InventoryTransaction> transactions,
  ) {
    final Map<String, List<InventoryTransaction>> productGroups = {};
    final List<InventoryTransaction> nonProductTransactions = [];

    for (final transaction in transactions) {
      String? productName;
      String? productId;

      if (transaction.reason != null &&
          transaction.reason!.contains('Used in product:')) {
        final parts = transaction.reason!.split('Used in product:');
        if (parts.length > 1) {
          productName = parts[1].trim();
        }
      } else if (transaction.reason != null &&
          transaction.reason!.contains('Transaction cancelled:')) {
        final parts = transaction.reason!.split('Transaction cancelled:');
        if (parts.length > 1) {
          productId = parts[1].trim(); // This is productId, not productName
        }
      }

      if (productName != null || productId != null) {
        // Use productId for grouping if it's a cancelled transaction
        final key = productId != null
            ? '${productId}_${transaction.type}_${transaction.timestamp.millisecondsSinceEpoch ~/ 1000}'
            : '${productName}_${transaction.type}_${transaction.timestamp.millisecondsSinceEpoch ~/ 1000}';
        if (!productGroups.containsKey(key)) {
          productGroups[key] = [];
        }
        productGroups[key]!.add(transaction);
      } else {
        nonProductTransactions.add(transaction);
      }
    }

    final List<_ProductTransactionGroup> groups = [];

    // Add product groups
    productGroups.forEach((key, transList) {
      if (transList.isNotEmpty) {
        final firstTrans = transList.first;
        String? productName;
        String? productId;

        if (firstTrans.reason != null &&
            firstTrans.reason!.contains('Used in product:')) {
          final parts = firstTrans.reason!.split('Used in product:');
          if (parts.length > 1) {
            productName = parts[1].trim();
          }
        } else if (firstTrans.reason != null &&
            firstTrans.reason!.contains('Transaction cancelled:')) {
          final parts = firstTrans.reason!.split('Transaction cancelled:');
          if (parts.length > 1) {
            productId = parts[1].trim(); // This is productId
          }
        }

        groups.add(
          _ProductTransactionGroup(
            productName: productName,
            productId: productId, // Store productId for later lookup
            type: firstTrans.type,
            timestamp: firstTrans.timestamp,
            transactions: transList,
          ),
        );
      }
    });

    // Add non-product transactions as individual groups
    for (final transaction in nonProductTransactions) {
      groups.add(
        _ProductTransactionGroup(
          productName: null,
          type: transaction.type,
          timestamp: transaction.timestamp,
          transactions: [transaction],
        ),
      );
    }

    // Sort by timestamp (most recent first)
    groups.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return groups;
  }

  void _showProductTransactionDetails(
    BuildContext context,
    _ProductTransactionGroup group,
  ) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    showDialog(
      context: context,
      builder: (context) => Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          // Get product name - if productId exists, look it up
          String? displayProductName = group.productName;
          if (displayProductName == null && group.productId != null) {
            try {
              final product = inventoryProvider.products.firstWhere(
                (p) => p.id == group.productId,
              );
              displayProductName = product.name;
            } catch (e) {
              // Product not found, use productId as fallback
              displayProductName = group.productId;
            }
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: group.type.getColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              group.type.getIcon(),
                              color: group.type.getColor(),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Detail Transaksi',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Product name
                  if (displayProductName != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shopping_cart,
                            size: 20,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Produk:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  displayProductName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[900],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildDetailRow(
                    'Tipe',
                    group.type.getTypeDisplay(),
                    valueColor: group.type.getColor(),
                  ),
                  _buildDetailRow(
                    'Tanggal',
                    dateFormat.format(group.timestamp),
                  ),
                  _buildDetailRow(
                    'Jumlah Item',
                    '${group.itemCount} item inventory',
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  // Show inventory items used
                  const Text(
                    'Item Inventory yang Digunakan:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: group.transactions.length,
                      itemBuilder: (context, index) {
                        final transaction = group.transactions[index];
                        final inventoryItem = inventoryProvider
                            .getInventoryItemById(transaction.inventoryItemId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                group.type == TransactionType.deduction
                                    ? Icons.remove_circle_outline
                                    : Icons.add_circle_outline,
                                size: 18,
                                color: group.type.getColor(),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      transaction.itemName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (inventoryItem != null)
                                      Text(
                                        'Saat ini: ${inventoryItem.quantity} ${inventoryItem.unit}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                '${group.type == TransactionType.deduction ? '-' : '+'}${transaction.quantity.toStringAsFixed(2)} ${transaction.unit}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: group.type.getColor(),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
