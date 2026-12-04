import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:inventory/services/backup_restore_service.dart';
import 'package:inventory/providers/inventory_provider.dart';
import '../utils/error_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../services/pos_import_service.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import 'pos_transaction_import_preview_screen.dart';
import '../models/pos_transaction.dart';
import '../utils/app_icons.dart';
import '../l10n/generated/app_localizations.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final BackupRestoreService _backupService = BackupRestoreService();
  final PosImportService _posImportService = PosImportService();
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  bool _isExporting = false;
  bool _isImporting = false;
  bool _isImportingPos = false;
  String _statusMessage = '';
  Color _statusColor = Colors.grey;

  Future<void> _exportData() async {
    final localizations = AppLocalizations.of(context);
    setState(() {
      _isExporting = true;
      _statusMessage = localizations?.exportingData ?? 'Exporting data...';
      _statusColor = Colors.blue;
    });

    try {
      final provider = context.read<InventoryProvider>();

      // Get current data using export methods
      final items = provider.getExportableInventoryItems();
      final products = provider.getExportableProducts();

      // Create CSV content
      final inventoryCsv = await _backupService.exportInventoryToCsv(items);
      final productsCsv = await _backupService.exportProductsToCsv(products);

      // In a real app, you would save these to files and possibly zip them
      // For now, let's just show a simple dialog with the CSV content
      await _showExportResult(inventoryCsv, productsCsv);

      setState(() {
        _statusMessage = localizations?.exportCompletedSuccessfully ?? 'Export completed successfully!';
        _statusColor = Colors.green;
      });
    } catch (e) {
      if (!mounted) return;
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      setState(() {
        _statusMessage = '${localizations?.exportFailed ?? 'Export failed:'} $errorMessage';
        _statusColor = Colors.red;
      });
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: localizations?.failedToExportData ?? 'Failed to export data',
      );
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  Future<void> _showExportResult(
    String inventoryCsv,
    String productsCsv,
  ) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final localizations = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(localizations?.exportData ?? 'Export Data'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: Column(
              children: [
                Text(localizations?.inventoryData ?? 'Inventory Data:'),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      inventoryCsv,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(localizations?.productsData ?? 'Products Data:'),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      productsCsv,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text(localizations?.close ?? 'Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _importData() async {
    final localizations = AppLocalizations.of(context);
    setState(() {
      _isImporting = true;
      _statusMessage = localizations?.pleaseSelectCsvFile ?? 'Please select a CSV file to import...';
      _statusColor = Colors.blue;
    });

    try {
      // In a real implementation, you would open a file picker dialog
      // For now, simulate with sample CSV data
      final sampleInventoryCsv =
          '''ID,Name,Description,Quantity,Unit,Cost Per Unit,Selling Price Per Unit,Date Added,Category,Low Stock Threshold,Expiry Date
1,Sample Item,Test item,10.0,pcs,2.0,3.0,1697000000000,Test Category,5.0,
2,Another Item,Another test,5.0,kg,1.5,2.5,1697000000000,Test Category,3.0,''';

      final sampleProductsCsv =
          '''Product ID,Name,Description,Selling Price,Date Created,Category,Components
1,Sample Product,Test product,15.0,1697000000000,Test Category,1:2.0:kg''';

      // Validate CSV
      if (!_backupService.validateInventoryCsv(sampleInventoryCsv)) {
        throw Exception('Invalid inventory CSV format');
      }

      if (!_backupService.validateProductCsv(sampleProductsCsv)) {
        throw Exception('Invalid products CSV format');
      }

      // Parse CSV
      final importedItems = _backupService.importInventoryFromCsv(
        sampleInventoryCsv,
      );
      final importedProducts = _backupService.importProductsFromCsv(
        sampleProductsCsv,
      );

      // Add to provider (this would need update methods in the provider)
      // For now, just showing the imported data
      final provider = context.read<InventoryProvider>();

      // Import items and products using the new provider methods
      await provider.importInventoryItems(importedItems);
      await provider.importProducts(importedProducts);

      setState(() {
        _statusMessage =
            'Import completed successfully! Added ${importedItems.length} items and ${importedProducts.length} products.';
        _statusColor = Colors.green;
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Import failed: $e';
        _statusColor = Colors.red;
      });
    } finally {
      setState(() {
        _isImporting = false;
      });
    }
  }

  Future<void> _importPosTransactions() async {
    setState(() {
      _isImportingPos = true;
      _statusMessage = 'Please select a POS transaction file...';
      _statusColor = Colors.blue;
    });

    try {
      // Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        dialogTitle: 'Select POS Transaction File',
      );

      if (files.isEmpty || files.single.path == null) {
        setState(() {
          _statusMessage = 'No file selected';
          _statusColor = Colors.orange;
          _isImportingPos = false;
        });
        return;
      }

      final filePath = files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();
      final fileName = files.single.name.toLowerCase();

      // Determine file type and import
      List<PosTransaction> transactions;
      if (fileName.endsWith('.json')) {
        if (!_posImportService.validateJson(fileContent)) {
          throw Exception('Invalid JSON format');
        }
        transactions = _posImportService.importTransactionsFromJson(
          fileContent,
        );
      } else if (fileName.endsWith('.csv')) {
        if (!_posImportService.validateCsv(fileContent)) {
          throw Exception('Invalid CSV format');
        }
        transactions = _posImportService.importTransactionsFromCsv(fileContent);
      } else {
        throw Exception('Unsupported file format. Please use CSV or JSON.');
      }

      if (transactions.isEmpty) {
        setState(() {
          _statusMessage = 'No valid transactions found in file';
          _statusColor = Colors.orange;
          _isImportingPos = false;
        });
        return;
      }

      if (!mounted) return;

      // Show preview and edit screen
      final editedTransactions = await Navigator.push<List<PosTransaction>>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PosTransactionImportPreviewScreen(transactions: transactions),
        ),
      );

      if (editedTransactions == null || editedTransactions.isEmpty) {
        setState(() {
          _statusMessage = 'Import cancelled or no transactions to import';
          _statusColor = Colors.grey;
          _isImportingPos = false;
        });
        return;
      }

      if (!mounted) return;

      // Show final confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Import'),
          content: Text(
            'Ready to import ${editedTransactions.length} transaction(s).\n\n'
            'This will update inventory by reducing stock for sold products.\n\n'
            'Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Import'),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        setState(() {
          _statusMessage = 'Import cancelled';
          _statusColor = Colors.grey;
          _isImportingPos = false;
        });
        return;
      }

      // Save transactions to database and process
      final posService = await _databaseService.posTransactionService;
      if (!mounted) return;
      final provider = context.read<InventoryProvider>();

      int savedCount = 0;
      int skippedCount = 0;
      int processedCount = 0;
      final List<String> skippedTransactionIds = [];

      for (final transaction in editedTransactions) {
        // Check if transaction already exists
        final exists = await posService.transactionExists(transaction.id);
        if (exists) {
          skippedCount++;
          skippedTransactionIds.add(transaction.id);
          LoggingService.info(
            'Skipping transaction ${transaction.id}: already exists in database',
          );
          continue;
        }

        // Save transaction
        await posService.insertPosTransaction(transaction);
        savedCount++;

        // Process transaction to update inventory
        for (final item in transaction.items) {
          try {
            // Reduce inventory for each sold item with quantity
            await provider.reduceInventoryForSoldProductWithQuantity(
              item.productId,
              item.quantity,
            );
            processedCount++;
          } catch (e) {
            // Log error but continue with other items
            LoggingService.warning(
              'Failed to process item ${item.productId}: $e',
            );
          }
        }
      }

      // Refresh inventory
      await provider.loadInventoryItems();

      // Build detailed status message
      String statusMessage = 'Import completed! Saved: $savedCount';
      if (skippedCount > 0) {
        statusMessage += ', Skipped: $skippedCount (already exist)';
        if (skippedTransactionIds.isNotEmpty &&
            skippedTransactionIds.length <= 5) {
          statusMessage += '\nSkipped IDs: ${skippedTransactionIds.join(", ")}';
        }
      }
      statusMessage += ', Items processed: $processedCount';

      setState(() {
        _statusMessage = statusMessage;
        _statusColor = Colors.green;
      });

      if (mounted) {
        final snackBarMessage = skippedCount > 0
            ? 'Imported $savedCount transaction(s). $skippedCount skipped (already exist).'
            : 'Successfully imported $savedCount transaction(s)';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(snackBarMessage),
            backgroundColor: skippedCount > 0 ? Colors.orange : Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errorMessage = ErrorHandler.getUserFriendlyMessage(e);
      setState(() {
        _statusMessage = 'Import failed: $errorMessage';
        _statusColor = Colors.red;
      });
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to import POS transactions',
      );
    } finally {
      setState(() {
        _isImportingPos = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.backupRestore ?? 'Backup & Restore'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations?.backupData ?? 'Backup Data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations?.backupDataDescription ?? 'Export your inventory and product data to CSV files for safekeeping or transfer to another system.',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isExporting ? null : _exportData,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(AppIcons.export),
                      label: Text(localizations?.exportData ?? 'Export Data'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations?.restoreData ?? 'Restore Data',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations?.restoreDataDescription ?? 'Import data from CSV files to restore your inventory and products.',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isImporting ? null : _importData,
                      icon: _isImporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(AppIcons.import),
                      label: Text(localizations?.importData ?? 'Import Data'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations?.importPosTransactions ?? 'Import POS Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizations?.importPosTransactionsDescription ?? 'Import POS transaction files from Android POS app to update inventory.',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isImportingPos
                          ? null
                          : _importPosTransactions,
                      icon: _isImportingPos
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(AppIcons.upload),
                      label: Text(localizations?.importPosTransactions ?? 'Import POS Transactions'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations?.status ?? 'Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage,
                      style: TextStyle(color: _statusColor, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
