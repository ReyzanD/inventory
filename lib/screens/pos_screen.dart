import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../widgets/pos_widgets.dart';
import '../utils/safe_state_helper.dart';
import '../utils/currency_utils.dart';
import '../l10n/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/pos_export_service.dart';
import '../utils/error_handler.dart';

class POSScreen extends StatefulWidget {
  @override
  _POSScreenState createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  List<PosTransactionItem> _cart = [];
  double _taxRate = 0.0;
  double _discount = 0.0;

  bool _isAddingToCart = false; // Flag to prevent rapid updates
  bool _isExporting = false;
  
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  final PosExportService _exportService = PosExportService();

  void _addToCart(Product product) {
    if (_isAddingToCart) return; // Prevent multiple rapid additions

    _isAddingToCart = true;
    if (mounted) {
      setState(() {
        _cart.add(
          PosTransactionItem(
            productId: product.id,
            productName: product.name,
            quantity: 1,
            unitPrice: product.sellingPrice,
            totalItemPrice: product.sellingPrice,
          ),
        );
      });
    }

    // Reset the flag after a short delay
    Future.delayed(Duration(milliseconds: 150), () {
      if (mounted) {
        _isAddingToCart = false;
      }
    });
  }

  void _processTransaction() async {
    if (_cart.isEmpty) return;

    // Process transaction - no inventory check now
    final transaction = PosTransaction.create(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: _cart,
      taxRate: _taxRate / 100,
      discount: _discount,
    );

    try {
      // Save transaction to database
      final posService = await _databaseService.posTransactionService;
      await posService.insertPosTransaction(transaction);

      // Optionally reduce inventory (if you want to track it)
      final provider = Provider.of<InventoryProvider>(context, listen: false);
      for (final cartItem in _cart) {
        await provider.reduceInventoryForSoldProduct(cartItem.productId);
      }

      // Clear cart
      setState(() {
        _cart.clear();
        _taxRate = 0.0;
        _discount = 0.0;
      });

      // Show success message
      final localizations = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${localizations?.transactionCompleted ?? 'Transaction completed! Total:'} ${CurrencyUtils.formatRupiah(transaction.total)}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to save transaction',
      );
    }
  }

  Future<void> _exportTransactions() async {
    if (_isExporting) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final posService = await _databaseService.posTransactionService;
      final transactions = await posService.getAllPosTransactions();

      if (transactions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No transactions to export'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Show format selection dialog
      final format = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export Format'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.table_chart),
                title: const Text('CSV'),
                subtitle: const Text('Comma-separated values'),
                onTap: () => Navigator.pop(context, 'csv'),
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('JSON'),
                subtitle: const Text('JavaScript Object Notation'),
                onTap: () => Navigator.pop(context, 'json'),
              ),
            ],
          ),
        ),
      );

      if (format == null) {
        setState(() {
          _isExporting = false;
        });
        return;
      }

      if (format == 'csv') {
        await _exportService.exportAndShareCsv(transactions);
      } else {
        await _exportService.exportAndShareJson(transactions);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Exported ${transactions.length} transaction(s) successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to export transactions',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations!.posSystem),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.upload_file),
            onPressed: _isExporting ? null : _exportTransactions,
            tooltip: 'Export Transactions',
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Main content area (products and cart)
              Expanded(
                child: Row(
                  children: [
                    // Product selection section (left side)
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: EdgeInsets.all(16),
                        // Gunakan provider dari parent Consumer untuk menghindari nested Consumer
                        child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Available Products',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Expanded(
                                  child: GridView.builder(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 5,
                                          childAspectRatio: 0.9,
                                          crossAxisSpacing: 6,
                                          mainAxisSpacing: 6,
                                        ),
                                    itemCount: provider.products.length,
                                    itemBuilder: (context, index) {
                                      final product = provider.products[index];
                                      return Card(
                                        child: InkWell(
                                          onTap: () => _addToCart(product),
                                          child: Padding(
                                            padding: EdgeInsets.all(4),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                              Icons.production_quantity_limits,
                                                  size: 24,
                                                  color: Theme.of(
                                                    context,
                                                  ).primaryColor,
                                                ),
                                                SizedBox(height: 2),
                                                Text(
                                                  product.name,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: 1),
                                                Text(
                                              CurrencyUtils.formatRupiah(product.sellingPrice),
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                        ),
                      ),
                    ),
                    // Cart section (right side)
                    POSCart(
                      cart: _cart,
                      taxRate: _taxRate,
                      discount: _discount,
                      onCartChanged: (newCart) {
                        // Prevent multiple rapid updates that can interfere with mouse tracking
                        SafeStateHelper.safeSetState(this, () {
                            _cart = newCart;
                          });
                      },
                      onTaxRateChanged: (newTaxRate) {
                        // Prevent multiple rapid updates that can interfere with mouse tracking
                        SafeStateHelper.safeSetState(this, () {
                            _taxRate = newTaxRate;
                          });
                      },
                      onDiscountChanged: (newDiscount) {
                        // Prevent multiple rapid updates that can interfere with mouse tracking
                        SafeStateHelper.safeSetState(this, () {
                            _discount = newDiscount;
                          });
                      },
                      onProcessTransaction: _processTransaction,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
