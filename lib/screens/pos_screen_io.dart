part of 'pos_screen.dart';

extension _PosIoOps on _POSScreenState {
  Future<void> _exportTransactions() async {
    if (_isExporting) return;

    _updateState(() {
      _isExporting = true;
    });

    try {
      final posService = await _databaseService.posTransactionService;
      final transactions = await posService.getAllPosTransactions();
      if (!mounted) return;

      if (transactions.isEmpty) {
        final localizations = AppLocalizations.of(context);
        ErrorHandler.showWarningToast(
          context,
          localizations?.noTransactionsToExport ?? 'No transactions to export',
        );
        return;
      }

      // Show summary before export
      final totalItems = transactions.fold(0, (sum, t) => sum + t.items.length);
      final totalValue = transactions.fold(0.0, (sum, t) => sum + t.total);

      final showSummary = await showDialog<bool>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(
              localizations?.exportTransactions ?? 'Export Transactions',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizations?.readyToExport ?? 'Ready to export:'),
                const SizedBox(height: 8),
                Text(
                  '• ${transactions.length} ${localizations?.transactions ?? 'transaction(s)'}',
                ),
                Text('• $totalItems ${localizations?.items ?? 'item(s)'}'),
                Text(
                  '• ${localizations?.totalValue ?? 'Total value'}: ${CurrencyUtils.formatRupiah(totalValue)}',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(localizations?.cancel ?? 'Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(localizations?.continueButton ?? 'Continue'),
              ),
            ],
          );
        },
      );

      if (showSummary != true) {
        _updateState(() {
          _isExporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Show format selection dialog
      final format = await showDialog<String>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(localizations?.exportFormat ?? 'Export Format'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(AppIcons.csv),
                  title: const Text('CSV'),
                  subtitle: Text(
                    localizations?.commaSeparatedValues ??
                        'Comma-separated values',
                  ),
                  onTap: () => Navigator.pop(context, 'csv'),
                ),
                ListTile(
                  leading: Icon(AppIcons.json),
                  title: const Text('JSON'),
                  subtitle: Text(
                    localizations?.javascriptObjectNotation ??
                        'JavaScript Object Notation',
                  ),
                  onTap: () => Navigator.pop(context, 'json'),
                ),
              ],
            ),
          );
        },
      );

      if (format == null) {
        _updateState(() {
          _isExporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Ask user: Save or Share
      final action = await showDialog<String>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(
              localizations?.exportTransactions ?? 'Export Transactions',
            ),
            content: Text(
              localizations?.chooseExportMethod ??
                  'Choose how you want to export the file:',
            ),
            actions: [
              TextButton.icon(
                icon: Icon(Icons.save),
                label: Text(localizations?.saveFile ?? 'Save File'),
                onPressed: () => Navigator.pop(context, 'save'),
              ),
              TextButton.icon(
                icon: Icon(Icons.share),
                label: Text(localizations?.share ?? 'Share'),
                onPressed: () => Navigator.pop(context, 'share'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(localizations?.cancel ?? 'Cancel'),
              ),
            ],
          );
        },
      );

      if (action == null) {
        _updateState(() {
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
        if (!mounted) return;
        // Save file directly using file picker
        final savedUri = await FilePicker.saveFile(
          dialogTitle:
              AppLocalizations.of(context)?.saveTransactionsExportTitle ??
              'Save Transactions Export',
          fileName: filename,
          bytes: utf8.encode(content),
          mimeType: fileExtension == 'csv' ? 'text/csv' : 'application/json',
        );

        if (savedUri != null) {
          if (mounted) {
            final localizations = AppLocalizations.of(context);
            ErrorHandler.showSuccessSnackBar(
              context,
              '${localizations?.fileSavedTo ?? 'File saved to:'} ${savedUri.path}',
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
          final localizations = AppLocalizations.of(context);
          ErrorHandler.showSuccessSnackBar(
            context,
            '${localizations?.exportedTransactionsSuccessfully ?? 'Exported'} ${transactions.length} ${localizations?.transactions ?? 'transaction(s)'} successfully',
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToExportTransactions ??
            'Failed to export transactions',
      );
    } finally {
      if (mounted) {
        _updateState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _importProducts() async {
    if (_isImporting) return;

    _updateState(() {
      _isImporting = true;
    });

    try {
      final localizations = AppLocalizations.of(context);
      // Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        dialogTitle:
            localizations?.selectProductsFile ?? 'Select Products File',
      );

      if (files.isEmpty || files.single.path == null) {
        _updateState(() {
          _isImporting = false;
        });
        return;
      }

      final filePath = files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();
      final extension = filePath.split('.').last.toLowerCase();

      List<Product> products;

      if (extension == 'json') {
        // Parse JSON
        final jsonData = jsonDecode(fileContent);
        if (jsonData is! List) {
          throw Exception(
            localizations?.invalidJsonFormat ??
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
          throw Exception(
            localizations?.invalidCsvFormat ?? 'Invalid CSV format',
          );
        }
        products = _backupService.importProductsFromCsv(fileContent);
      } else {
        throw Exception(
          localizations?.unsupportedFileFormat ??
              'Unsupported file format. Please use CSV or JSON.',
        );
      }

      if (products.isEmpty) {
        throw Exception(
          localizations?.noValidProductsFound ??
              'No valid products found in file',
        );
      }

      if (!mounted) return;
      // Show preview dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ProductImportPreviewDialog(products: products),
      );

      if (confirmed != true) {
        _updateState(() {
          _isImporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Import products using PosProductProvider
      final posProvider = Provider.of<PosProductProvider>(
        context,
        listen: false,
      );
      await posProvider.importProducts(products);

      if (mounted) {
        final localizations = AppLocalizations.of(context);
        ErrorHandler.showSuccessSnackBar(
          context,
          '${localizations?.successfullyImportedProducts ?? 'Successfully imported'} ${products.length} ${localizations?.products ?? 'product(s)'}',
        );
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToImportProducts ??
            'Failed to import products',
      );
    } finally {
      if (mounted) {
        _updateState(() {
          _isImporting = false;
        });
      }
    }
  }

  /// Item inventori yang dijual eceran bisa punya barcode sendiri. Bila
  /// ditemukan, ubah menjadi bentuk produk supaya bisa masuk keranjang POS.
  Future<Product?> _findInventoryProductByBarcode(String barcode) async {
    final itemId = await InventoryBarcodeService().itemIdForBarcode(barcode);
    if (itemId == null) return null;
    final item = await _databaseService.getInventoryItemById(itemId);
    final price = item?.sellingPricePerUnit;
    if (item == null || price == null || price <= 0) return null;
    return Product(
      id: item.id,
      name: item.name,
      description: item.description,
      sellingPrice: price,
      components: const [],
      dateCreated: item.dateAdded,
      category: item.category,
      barcode: barcode,
    );
  }

  Future<void> _handleBarcodeScan() async {
    if (!AppFlavorConfig.hasBarcodeScanner) return;

    try {
      // Open barcode scanner
      final barcode = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => BarcodeScannerScreen()),
      );

      if (barcode == null || barcode.isEmpty) return;

      // Search for product by barcode, lalu item inventori yang punya barcode.
      final product =
          await _barcodeService.findProductByBarcode(barcode) ??
          await _findInventoryProductByBarcode(barcode);
      if (!mounted) return;

      final localizations = AppLocalizations.of(context);
      if (product != null) {
        // Product found - add to cart
        _addToCart(product);
        if (mounted) {
          ErrorHandler.showSuccessSnackBar(
            context,
            '${localizations?.productAdded ?? 'Product added:'} ${product.name}',
          );
        }
      } else {
        // Product not found - show options dialog
        final action = await BarcodeNotFoundDialog.show(context, barcode);
        if (!mounted) return;

        if (action == null) return; // User cancelled

        if (action == BarcodeAction.createNew) {
          // Navigate to Add Product screen with barcode pre-filled
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddProductScreen(prefilledBarcode: barcode, fromPosApp: true),
            ),
          );

          // If product was created, refresh POS products and add to cart if possible
          if (result == true && mounted) {
            // Reload products
            final posProvider = Provider.of<PosProductProvider>(
              context,
              listen: false,
            );
            await posProvider.loadImportedProducts();

            // Try to find the newly created product and add to cart
            final newProduct = await _barcodeService.findProductByBarcode(
              barcode,
            );
            if (newProduct != null) {
              _addToCart(newProduct);
            }
          }
        } else if (action == BarcodeAction.assignExisting) {
          // Show product selection dialog
          final productsWithoutBarcode = await _barcodeService
              .getProductsWithoutBarcode();

          if (productsWithoutBarcode.isEmpty) {
            if (mounted) {
              ErrorHandler.showWarningToast(
                context,
                localizations?.noProductsWithoutBarcode ??
                    'No products without barcode found',
              );
            }
            return;
          }

          if (!mounted) return;
          final selectedProduct = await ProductAssignmentDialog.show(
            context,
            productsWithoutBarcode,
          );

          if (selectedProduct != null) {
            // Assign barcode to selected product
            try {
              await _barcodeService.assignBarcodeToProduct(
                selectedProduct.id,
                barcode,
              );

              if (!mounted) return;
              // Reload products to get updated barcode
              final posProvider = Provider.of<PosProductProvider>(
                context,
                listen: false,
              );
              await posProvider.loadImportedProducts();

              // Find the updated product and add to cart
              final updatedProduct = await _barcodeService.findProductByBarcode(
                barcode,
              );
              if (updatedProduct != null) {
                _addToCart(updatedProduct);
                if (mounted) {
                  ErrorHandler.showSuccessSnackBar(
                    context,
                    '${localizations?.barcodeAssignedAndAddedToCart ?? 'Barcode assigned to'} ${updatedProduct.name} and added to cart',
                  );
                }
              }
            } catch (e) {
              if (!mounted) return;
              ErrorHandler.showErrorSnackBar(
                context,
                e,
                customMessage:
                    localizations?.failedToAssignBarcode ??
                    'Failed to assign barcode',
              );
            }
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToScanBarcode ?? 'Failed to scan barcode',
      );
    }
  }
}
