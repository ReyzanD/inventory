import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../widgets/pos_widgets.dart';
import '../utils/safe_state_helper.dart';
import '../utils/currency_utils.dart';
import '../l10n/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/pos_export_service.dart';
import '../utils/error_handler.dart';
import '../utils/app_icons.dart';
import '../providers/pos_product_provider.dart';
import '../services/backup_restore_service.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../widgets/pos/product_import_preview_dialog.dart';
import '../widgets/pos/transaction_receipt_dialog.dart';
import '../providers/inventory_provider.dart';
import 'pos_transaction_list_screen.dart';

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
  bool _isImporting = false;

  final LocalDatabaseService _databaseService = LocalDatabaseService();
  final PosExportService _exportService = PosExportService();
  final BackupRestoreService _backupService = BackupRestoreService();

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

  Future<void> _processTransaction() async {
    if (_cart.isEmpty) return;

    // Show payment method selection dialog
    final paymentMethod = await _showPaymentMethodDialog();
    if (paymentMethod == null) return; // User cancelled

    // Process transaction - no inventory check now
    final transaction = PosTransaction.create(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: _cart,
      taxRate: _taxRate / 100,
      discount: _discount,
      paymentMethod: paymentMethod,
    );

    try {
      // Save transaction to database
      final posService = await _databaseService.posTransactionService;
      await posService.insertPosTransaction(transaction);

      // Try to reduce inventory if InventoryProvider is available (full app mode)
      // This allows inventory reduction when using the full app
      try {
        final inventoryProvider = Provider.of<InventoryProvider>(
          context,
          listen: false,
        );
        for (final cartItem in _cart) {
          try {
            // Reduce inventory for each sold item with quantity
            await inventoryProvider.reduceInventoryForSoldProductWithQuantity(
              cartItem.productId,
              cartItem.quantity,
            );
          } catch (e) {
            // Product might not have inventory components or not found
            // This is OK for standalone POS mode - continue silently
          }
        }
      } catch (e) {
        // InventoryProvider not available - this is OK for standalone POS
        // Inventory will be reduced when transactions are imported to inventory app
      }

      // Clear cart
      setState(() {
        _cart.clear();
        _taxRate = 0.0;
        _discount = 0.0;
      });

      // Show transaction receipt dialog
      bool shouldUndo = false;
      if (mounted) {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              TransactionReceiptDialog(transaction: transaction),
        );
        shouldUndo = result ?? false;
      }

      // Handle undo if requested
      if (shouldUndo && mounted) {
        await _undoTransaction(transaction);
        return; // Exit early, don't show success message
      }

      // Show success message
      final localizations = AppLocalizations.of(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${localizations?.transactionCompleted ?? 'Transaction completed! Total:'} ${CurrencyUtils.formatRupiah(transaction.total)}',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to save transaction',
      );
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

  Future<PaymentMethod?> _showPaymentMethodDialog() async {
    final transaction = PosTransaction.create(
      id: '',
      items: _cart,
      taxRate: _taxRate / 100,
      discount: _discount,
    );

    return await showDialog<PaymentMethod>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      AppIcons.payment,
                      color: Theme.of(context).primaryColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pilih Metode Pembayaran',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total: ${CurrencyUtils.formatRupiah(transaction.total)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ...PaymentMethod.values.map((method) {
                String methodName;
                IconData icon;
                Color color;
                switch (method) {
                  case PaymentMethod.cash:
                    methodName = 'Tunai';
                    icon = AppIcons.money;
                    color = Colors.green;
                    break;
                  case PaymentMethod.card:
                    methodName = 'Kartu';
                    icon = AppIcons.payment;
                    color = Colors.blue;
                    break;
                  case PaymentMethod.transfer:
                    methodName = 'Transfer';
                    icon = AppIcons.money;
                    color = Colors.orange;
                    break;
                  case PaymentMethod.eWallet:
                    methodName = 'E-Wallet';
                    icon = AppIcons.payment;
                    color = Colors.purple;
                    break;
                  case PaymentMethod.other:
                    methodName = 'Lain-lain';
                    icon = AppIcons.money;
                    color = Colors.grey;
                    break;
                }
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.pop(context, method),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(icon, color: color, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                methodName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey[400],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    );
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

      // Show summary before export
      final totalItems = transactions.fold(0, (sum, t) => sum + t.items.length);
      final totalValue = transactions.fold(0.0, (sum, t) => sum + t.total);

      final showSummary = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export Transactions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ready to export:'),
              const SizedBox(height: 8),
              Text('• ${transactions.length} transaction(s)'),
              Text('• $totalItems item(s)'),
              Text('• Total value: ${CurrencyUtils.formatRupiah(totalValue)}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (showSummary != true) {
        setState(() {
          _isExporting = false;
        });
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
                leading: Icon(AppIcons.csv),
                title: const Text('CSV'),
                subtitle: const Text('Comma-separated values'),
                onTap: () => Navigator.pop(context, 'csv'),
              ),
              ListTile(
                leading: Icon(AppIcons.json),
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

      // Ask user: Save or Share
      final action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export Transactions'),
          content: const Text('Choose how you want to export the file:'),
          actions: [
            TextButton.icon(
              icon: Icon(Icons.save),
              label: const Text('Save File'),
              onPressed: () => Navigator.pop(context, 'save'),
            ),
            TextButton.icon(
              icon: Icon(Icons.share),
              label: const Text('Share'),
              onPressed: () => Navigator.pop(context, 'share'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (action == null) {
        setState(() {
          _isExporting = false;
        });
        return;
      }

      String content;
      String filename;
      String fileExtension;

      if (format == 'csv') {
        content = await _exportService.exportTransactionsToCsv(transactions);
        filename =
            'pos_transactions_${DateTime.now().millisecondsSinceEpoch}.csv';
        fileExtension = 'csv';
      } else {
        content = await _exportService.exportTransactionsToJson(transactions);
        filename =
            'pos_transactions_${DateTime.now().millisecondsSinceEpoch}.json';
        fileExtension = 'json';
      }

      if (action == 'save') {
        // Save file directly using file picker
        final savedPath = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Transactions Export',
          fileName: filename,
          type: FileType.custom,
          allowedExtensions: [fileExtension],
        );

        if (savedPath != null) {
          final file = File(savedPath);
          await file.writeAsString(content);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('File saved to: $savedPath'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else if (action == 'share') {
        // Use existing share functionality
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

  Future<void> _importProducts() async {
    if (_isImporting) return;

    setState(() {
      _isImporting = true;
    });

    try {
      // Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        dialogTitle: 'Select Products File',
      );

      if (result == null || result.files.single.path == null) {
        setState(() {
          _isImporting = false;
        });
        return;
      }

      final filePath = result.files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();
      final extension = filePath.split('.').last.toLowerCase();

      List<Product> products;

      if (extension == 'json') {
        // Parse JSON
        final jsonData = jsonDecode(fileContent);
        if (jsonData is! List) {
          throw Exception(
            'Invalid JSON format. Expected an array of products.',
          );
        }
        products = jsonData
            .map<Product>(
              (json) => Product.fromMap(json as Map<String, dynamic>),
            )
            .toList();
      } else if (extension == 'csv') {
        // Validate and parse CSV
        if (!_backupService.validateProductCsv(fileContent)) {
          throw Exception('Invalid CSV format');
        }
        products = _backupService.importProductsFromCsv(fileContent);
      } else {
        throw Exception('Unsupported file format. Please use CSV or JSON.');
      }

      if (products.isEmpty) {
        throw Exception('No valid products found in file');
      }

      // Show preview dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ProductImportPreviewDialog(products: products),
      );

      if (confirmed != true) {
        setState(() {
          _isImporting = false;
        });
        return;
      }

      // Import products using PosProductProvider
      final posProvider = Provider.of<PosProductProvider>(
        context,
        listen: false,
      );
      await posProvider.importProducts(products);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully imported ${products.length} product(s)',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to import products',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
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
            icon: Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PosTransactionListScreen(),
                ),
              );
            },
            tooltip: 'Daftar Transaksi',
          ),
          IconButton(
            icon: _isImporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(Icons.download),
            onPressed: _isImporting ? null : _importProducts,
            tooltip: 'Import Products',
          ),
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
                : Icon(AppIcons.export),
            onPressed: _isExporting ? null : _exportTransactions,
            tooltip: 'Export Transactions',
          ),
        ],
      ),
      body: Consumer<PosProductProvider>(
        builder: (context, posProvider, child) {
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
                        padding: const EdgeInsets.all(20),
                        child: POSProductGrid(onProductTap: _addToCart),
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
