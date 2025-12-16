import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/pos_product_provider.dart';
import '../models/product.dart';
import 'add_product_screen.dart';
import '../widgets/product_card.dart';
import '../widgets/search_and_filter_bar.dart';
import '../widgets/loading_widgets.dart';
import '../utils/error_handler.dart';
import '../utils/provider_extensions.dart';
import '../utils/filter_helper.dart';
import '../utils/sort_helper.dart';
import '../utils/list_extensions.dart';
import '../utils/debouncer.dart';
import '../utils/safe_state_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/app_localizations.dart';
import '../services/backup_restore_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../services/logging_service.dart';

class ProductScreen extends StatefulWidget {
  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  bool _isExporting = false;

  final Debouncer _debouncer = Debouncer();
  final BackupRestoreService _backupService = BackupRestoreService();

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations!.products),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: _isExporting
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(Icons.upload_file),
            onPressed: _isExporting ? null : _exportProducts,
            tooltip: 'Export Products for POS',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddProductScreen(fromPosApp: false),
            ),
          ).then((_) {
            context.inventoryProvider.loadProducts();
            // Refresh POS products if available
            try {
              final posProvider = Provider.of<PosProductProvider>(
                context,
                listen: false,
              );
              posProvider.loadImportedProducts();
            } catch (e) {
              // PosProductProvider might not be available, ignore
            }
          });
        },
        child: Icon(Icons.add),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          // Show loading indicator when loading
          if (provider.isLoadingProducts) {
            return LoadingIndicator(message: localizations.loadingProducts);
          }

          // Error banner if load failed
          if (provider.productsError != null) {
            return Column(
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.red.withOpacity(0.1),
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ErrorHandler.getUserFriendlyMessage(
                            provider.productsError,
                          ),
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.inventoryProvider.loadProducts();
                        },
                        child: Text(localizations.retry),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      localizations.unableToLoadProducts,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            );
          }

          // Get unique categories for the filter dropdown
          final categories = provider.products.extractUniqueCategories();

          if (provider.products.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.production_quantity_limits,
              title: localizations.noProductsFound,
              subtitle: localizations.tapToCreateFirstProduct,
            );
          }

          // Apply all filters and sorting using helper utilities
          List<Product> filteredProducts = FilterHelper.applyProductFilters(
            products: provider.products,
            searchQuery: _searchQuery,
            category: _selectedCategory,
          );

          // Apply sorting
          filteredProducts = SortHelper.sortProducts(
            filteredProducts,
            _selectedSort,
          );

          return Column(
            children: [
              // Search and filter bar
              SearchAndFilterBar(
                hintText: 'Search products...',
                categories: categories,
                sortOptions: [
                  'Name A-Z',
                  'Name Z-A',
                  'Price High-Low',
                  'Price Low-High',
                  'Date Added (Newest)',
                ],
                onSearchChanged: (query) {
                  // Optimasi: gunakan debounced search untuk mengurangi rebuilds
                  _debouncer.call(() {
                    if (mounted && _searchQuery != query) {
                      SafeStateHelper.safeSetState(this, () {
                        _searchQuery = query;
                      });
                    }
                  }, milliseconds: 500);
                },
                onCategoryChanged: (category) {
                  SafeStateHelper.safeSetState(this, () {
                    _selectedCategory = category ?? '';
                  });
                },
                onSortChanged: (sortOption) {
                  SafeStateHelper.safeSetState(this, () {
                    _selectedSort = sortOption ?? 'Name A-Z';
                  });
                },
                onStockRangeChanged: (min, max) {
                  // Do nothing for product screen
                },
                onDateRangeChanged: (start, end) {
                  // Do nothing for product screen
                },
              ),
              // Products list
              Expanded(
                child: filteredProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 60,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No products match your search',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey(
                          'product_list_${filteredProducts.length}',
                        ),
                        itemCount: filteredProducts.length,
                        // Optimasi: cache lebih banyak item untuk scroll yang lebih smooth
                        cacheExtent: 1000,
                        // Optimasi: gunakan addAutomaticKeepAlives untuk menjaga state
                        addAutomaticKeepAlives: true,
                        // Hapus addRepaintBoundaries untuk menghindari layout issues
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          final cogs = provider.calculateProductCogs(
                            product.id,
                          );
                          final profit = product.sellingPrice - cogs;

                          // Create a list of component descriptions
                          List<String> componentsList = product.components.map((
                            component,
                          ) {
                            final inventoryItem = provider.getInventoryItemById(
                              component.inventoryItemId,
                            );
                            return '${inventoryItem?.name ?? 'Unknown Item'}: ${component.quantityNeeded.toStringAsFixed(2)} ${component.unit}';
                          }).toList();

                          return ProductCard(
                            name: product.name,
                            sellingPrice: product.sellingPrice,
                            cogs: cogs,
                            profit: profit,
                            componentsCount: product.components.length,
                            category: product.category,
                            componentsList: componentsList,
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddProductScreen(
                                        product: product,
                                        fromPosApp: false,
                                      ),
                                ),
                              ).then((_) {
                                Provider.of<InventoryProvider>(
                                  context,
                                  listen: false,
                                ).loadProducts();
                                // Refresh POS products if available
                                try {
                                  final posProvider = Provider.of<PosProductProvider>(
                                    context,
                                    listen: false,
                                  );
                                  posProvider.loadImportedProducts();
                                } catch (e) {
                                  // PosProductProvider might not be available, ignore
                                }
                              });
                            },
                            onDelete: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text(localizations.deleteProduct),
                                    content: Text(
                                      '${localizations.areYouSure} ${localizations.thisActionCannotBeUndone}\n\n${product.name}?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(context).pop(),
                                        child: Text(localizations.cancel),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          final deletedProduct = product;
                                          try {
                                            // Delete product first
                                            await provider.deleteProduct(
                                              product.id,
                                            );
                                            Navigator.of(context).pop();
                                            
                                            // Wait a bit to ensure database transaction completes
                                            await Future.delayed(Duration(milliseconds: 100));
                                            
                                            // Refresh POS products if available
                                            try {
                                              final posProvider = Provider.of<PosProductProvider>(
                                                context,
                                                listen: false,
                                              );
                                              await posProvider.loadImportedProducts(forceRefresh: true);
                                              LoggingService.info('POS Product Provider refreshed after deletion of ${product.name}');
                                            } catch (e) {
                                              // PosProductProvider might not be available, ignore
                                              LoggingService.warning('Failed to refresh POS provider: $e');
                                            }
                                            // Show undoable delete message
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '${localizations.products} ${localizations.delete.toLowerCase()}',
                                                  ),
                                                  action: SnackBarAction(
                                                    label: 'UNDO',
                                                    onPressed: () async {
                                                      await Provider.of<
                                                            InventoryProvider
                                                          >(
                                                            context,
                                                            listen: false,
                                                          )
                                                          .addProduct(
                                                            deletedProduct,
                                                          );
                                                      // Refresh POS products after undo
                                                      try {
                                                        final posProvider = Provider.of<PosProductProvider>(
                                                          context,
                                                          listen: false,
                                                        );
                                                        posProvider.loadImportedProducts();
                                                      } catch (e) {
                                                        // PosProductProvider might not be available, ignore
                                                      }
                                                    },
                                                  ),
                                                ),
                                              );
                                          } catch (e) {
                                            Navigator.of(context).pop();
                                            // Show user-friendly error message
                                            ErrorHandler.showErrorSnackBar(
                                              context,
                                              e,
                                              customMessage:
                                                  'Failed to delete product',
                                              onRetry: () async {
                                                try {
                                                  await provider.deleteProduct(
                                                    product.id,
                                                  );
                                                  Navigator.of(context).pop();
                                                  // Refresh POS products if available
                                                  try {
                                                    final posProvider = Provider.of<PosProductProvider>(
                                                      context,
                                                      listen: false,
                                                    );
                                                    await posProvider.loadImportedProducts(forceRefresh: true);
                                                    print('POS Product Provider refreshed after deletion (retry)');
                                                  } catch (e) {
                                                    // PosProductProvider might not be available, ignore
                                                    print('Failed to refresh POS provider (retry): $e');
                                                  }
                                                  ErrorHandler.showSuccessSnackBar(
                                                    context,
                                                    'Product deleted successfully',
                                                  );
                                                } catch (retryError) {
                                                  ErrorHandler.showErrorSnackBar(
                                                    context,
                                                    retryError,
                                                  );
                                                }
                                              },
                                            );
                                          }
                                        },
                                        child: Text(
                                          localizations.delete,
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            onExpansionChanged: () {
                              // Optional: Handle expansion changes if needed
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

  Future<void> _exportProducts() async {
    if (_isExporting) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final provider = context.read<InventoryProvider>();
      final products = provider.getExportableProducts();

      if (products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No products to export'),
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
                leading: Icon(Icons.table_chart),
                title: const Text('CSV'),
                subtitle: const Text('Comma-separated values'),
                onTap: () => Navigator.pop(context, 'csv'),
              ),
              ListTile(
                leading: Icon(Icons.code),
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

      String content;
      String filename;
      String mimeType;
      String fileExtension;

      if (format == 'csv') {
        content = await _backupService.exportProductsToCsv(products);
        filename = 'products_export_${DateTime.now().millisecondsSinceEpoch}.csv';
        mimeType = 'text/csv';
        fileExtension = 'csv';
      } else {
        // JSON export
        final jsonList = products.map((p) => p.toMap()).toList();
        content = const JsonEncoder.withIndent('  ').convert(jsonList);
        filename = 'products_export_${DateTime.now().millisecondsSinceEpoch}.json';
        mimeType = 'application/json';
        fileExtension = 'json';
      }

      // Ask user: Save or Share
      final action = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Export Products'),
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

      if (action == 'save') {
        // Save file directly using file picker
        final savedPath = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Products Export',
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
                action: SnackBarAction(
                  label: 'Open',
                  onPressed: () {
                    // On some platforms, you might want to open the file location
                  },
                ),
              ),
            );
          }
        }
      } else if (action == 'share') {
        // Save to temp location and share
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/$filename');
        await file.writeAsString(content);

        await Share.shareXFiles(
          [XFile(file.path, mimeType: mimeType)],
          text: 'Products Export for POS',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Exported ${products.length} product(s) successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to export products',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }
}
