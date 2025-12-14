import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../services/local_database_service.dart';
import '../utils/currency_utils.dart';
import '../providers/inventory_provider.dart';
import '../utils/error_handler.dart';
import '../utils/unit_converter.dart';
import 'package:intl/intl.dart';

class PosTransactionListScreen extends StatefulWidget {
  @override
  _PosTransactionListScreenState createState() =>
      _PosTransactionListScreenState();
}

class _PosTransactionListScreenState extends State<PosTransactionListScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  List<PosTransaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final posService = await _databaseService.posTransactionService;
      final transactions = await posService.getAllPosTransactions();
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = ErrorHandler.getUserFriendlyMessage(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _undoTransaction(PosTransaction transaction) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Transaksi?'),
        content: Text(
          'Apakah Anda yakin ingin membatalkan transaksi ini?\n\n'
          'ID: ${transaction.id}\n'
          'Total: ${CurrencyUtils.formatRupiah(transaction.total)}\n\n'
          'Transaksi akan dihapus dan inventory akan dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final posService = await _databaseService.posTransactionService;

      // Restore inventory if InventoryProvider is available
      try {
        final inventoryProvider = Provider.of<InventoryProvider>(
          context,
          listen: false,
        );
        for (final item in transaction.items) {
          try {
            // Restore inventory for each item
            await inventoryProvider.restoreInventoryForCancelledTransaction(
              item.productId,
              item.quantity,
            );
          } catch (e) {
            // Product might not have inventory components or not found
            // Continue silently
          }
        }
      } catch (e) {
        // InventoryProvider not available - this is OK for standalone POS
      }

      // Delete transaction from database
      await posService.undoTransaction(transaction.id);

      // Reload transactions
      await _loadTransactions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil dibatalkan'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal membatalkan transaksi',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Transaksi POS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactions,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: Colors.red[300]),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(color: Colors.red[700]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadTransactions,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : _transactions.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long,
                              size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada transaksi',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadTransactions,
                      child: ListView.builder(
                        itemCount: _transactions.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final transaction = _transactions[index];
                          final dateFormat =
                              DateFormat('dd/MM/yyyy HH:mm:ss');
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 2,
                            child: InkWell(
                              onTap: () {
                                _showTransactionDetails(transaction);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'ID: ${transaction.id}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                dateFormat.format(
                                                    transaction
                                                        .transactionDate),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              CurrencyUtils.formatRupiah(
                                                  transaction.total),
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              transaction.paymentMethodName,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Show products sold (not inventory items)
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: transaction.items.take(3).map((item) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.blue[50],
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: Colors.blue[200]!,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            '${item.productName} (${item.quantity}x)',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.blue[800],
                                            ),
                                          ),
                                        );
                                      }).toList()
                                        ..addAll(
                                          transaction.items.length > 3
                                              ? [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[200],
                                                      borderRadius:
                                                          BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      '+${transaction.items.length - 3} lainnya',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey[700],
                                                      ),
                                                    ),
                                                  ),
                                                ]
                                              : [],
                                        ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton.icon(
                                          onPressed: () =>
                                              _undoTransaction(transaction),
                                          icon: const Icon(
                                            Icons.undo,
                                            size: 18,
                                          ),
                                          label: const Text('Batalkan'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  void _showTransactionDetails(PosTransaction transaction) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    showDialog(
      context: context,
      builder: (context) => Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          // Get inventory items used in this transaction
          final Map<String, Map<String, dynamic>> inventoryChanges = {};
          
          for (final item in transaction.items) {
            try {
              // Find product to get components
              final product = inventoryProvider.products.firstWhere(
                (p) => p.id == item.productId,
              );
              
              // For each component, calculate how much was used
              for (final component in product.components) {
                final inventoryItem = inventoryProvider.getInventoryItemById(
                  component.inventoryItemId,
                );
                
                if (inventoryItem != null) {
                  // Calculate total quantity needed for all units sold
                  final totalQuantityNeeded = component.quantityNeeded * item.quantity;
                  
                  // Calculate amount in inventory unit
                  final conversionFactor = UnitConverter.getConversionFactor(
                    inventoryItem.unit,
                    component.unit,
                  );
                  final amountInInventoryUnit = totalQuantityNeeded / conversionFactor;
                  
                  // Add to inventory changes map
                  if (inventoryChanges.containsKey(component.inventoryItemId)) {
                    inventoryChanges[component.inventoryItemId]!['amount'] += amountInInventoryUnit;
                  } else {
                    inventoryChanges[component.inventoryItemId] = {
                      'name': inventoryItem.name,
                      'unit': inventoryItem.unit,
                      'amount': amountInInventoryUnit,
                    };
                  }
                }
              }
            } catch (e) {
              // Product or item not found, skip
              continue;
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
                      const Text(
                        'Detail Transaksi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow('ID', transaction.id),
                  _buildDetailRow(
                      'Tanggal', dateFormat.format(transaction.transactionDate)),
                  _buildDetailRow('Metode Pembayaran', transaction.paymentMethodName),
                  const Divider(),
                  const SizedBox(height: 8),
                  // Products sold section
                  const Text(
                    'Produk yang Dijual:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: transaction.items.length,
                      itemBuilder: (context, index) {
                        final item = transaction.items[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.productName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '${item.quantity}x ${CurrencyUtils.formatRupiah(item.unitPrice)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                CurrencyUtils.formatRupiah(item.totalItemPrice),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Inventory items used section
                  if (inventoryChanges.isNotEmpty) ...[
                    const Divider(),
                    const SizedBox(height: 8),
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
                      constraints: const BoxConstraints(maxHeight: 150),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: inventoryChanges.length,
                        itemBuilder: (context, index) {
                          final entry = inventoryChanges.entries.elementAt(index);
                          final change = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.remove_circle_outline,
                                  size: 16,
                                  color: Colors.red[700],
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    change['name'],
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(
                                  '-${change['amount'].toStringAsFixed(2)} ${change['unit']}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red[700],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const Divider(),
                  const SizedBox(height: 8),
                  _buildDetailRow('Subtotal',
                      CurrencyUtils.formatRupiah(transaction.subtotal)),
                  if (transaction.tax > 0)
                    _buildDetailRow('Tax',
                        CurrencyUtils.formatRupiah(transaction.tax)),
                  if (transaction.discount > 0)
                    _buildDetailRow('Discount',
                        '-${CurrencyUtils.formatRupiah(transaction.discount)}'),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'TOTAL',
                    CurrencyUtils.formatRupiah(transaction.total),
                    isTotal: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Tutup'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _undoTransaction(transaction);
                        },
                        icon: const Icon(Icons.undo, size: 18),
                        label: const Text('Batalkan Transaksi'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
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

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? Colors.green[700] : Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}

