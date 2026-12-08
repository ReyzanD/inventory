import 'package:flutter/rendering.dart';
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
import '../utils/currency_utils.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/backup_restore_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../widgets/shell/shell_models.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  bool _isExporting = false;
  bool _showArchived = false;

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
      appBar: PageHeader(
        title: localizations!.products,
        subtitle: 'Menu jual, komponen resep, dan margin keuntungan.',
        actions: [
          TextButton.icon(
            onPressed: () => SafeStateHelper.safeSetState(this, () {
              _showArchived = !_showArchived;
            }),
            icon: Icon(
              _showArchived
                  ? Icons.storefront_outlined
                  : Icons.archive_outlined,
              size: 18,
            ),
            label: Text(
              _showArchived
                  ? 'Kembali ke produk'
                  : 'Arsip (${context.watch<InventoryProvider>().archivedProducts.length})',
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _isExporting ? null : _exportProducts,
            icon: _isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file, size: 18),
            label: const Text('Ekspor ke POS'),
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
            if (!context.mounted) return;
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
                  color: Colors.red.withValues(alpha: 0.1),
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

          if (_showArchived) {
            return _buildArchivedList(context, provider, localizations);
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
                        scrollCacheExtent: const ScrollCacheExtent.pixels(1000), key: ValueKey(
                          'product_list_${filteredProducts.length}',
                        ),
                        itemCount: filteredProducts.length,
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
                                  builder: (context) => AddProductScreen(
                                    product: product,
                                    fromPosApp: false,
                                  ),
                                ),
                              ).then((_) {
                                if (!context.mounted) return;
                                Provider.of<InventoryProvider>(
                                  context,
                                  listen: false,
                                ).loadProducts();
                                // Refresh POS products if available
                                try {
                                  final posProvider =
                                      Provider.of<PosProductProvider>(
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
                              _confirmArchiveProduct(
                                context,
                                provider,
                                product,
                                localizations,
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

  Future<void> _confirmArchiveProduct(
    BuildContext context,
    InventoryProvider provider,
    Product product,
    AppLocalizations localizations,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Arsipkan ${product.name}?'),
        content: const Text(
          'Produk ini akan disembunyikan dari daftar produk dan POS, tetapi '
          'resep dan riwayat penjualannya tetap tersimpan.\n\n'
          'Anda bisa memulihkannya kapan saja dari daftar Arsip.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await provider.archiveProduct(product.id);
      if (!context.mounted) return;
      await _refreshPosProducts(context);
      if (!context.mounted) return;
      ErrorHandler.showInfoToast(
        context,
        '${product.name} dipindahkan ke Arsip',
        title: 'Produk diarsipkan',
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal mengarsipkan produk',
      );
    }
  }

  Future<void> _restoreProduct(
    BuildContext context,
    InventoryProvider provider,
    Product product,
  ) async {
    try {
      await provider.restoreProduct(product.id);
      if (!context.mounted) return;
      await _refreshPosProducts(context);
      if (!context.mounted) return;
      ErrorHandler.showInfoToast(
        context,
        '${product.name} kembali ke daftar produk dan POS',
        title: 'Produk dipulihkan',
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal memulihkan produk',
      );
    }
  }

  Future<void> _confirmPermanentDelete(
    BuildContext context,
    InventoryProvider provider,
    Product product,
    AppLocalizations localizations,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Hapus permanen?'),
        content: Text(
          'Resep ${product.name} akan dihapus dan tidak bisa dipulihkan. '
          'Riwayat penjualan yang sudah tercatat tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await provider.deleteProduct(product.id);
      if (!context.mounted) return;
      await _refreshPosProducts(context);
      if (!context.mounted) return;
      ErrorHandler.showInfoToast(
        context,
        '${product.name} dihapus permanen',
        title: 'Dihapus',
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal menghapus produk',
      );
    }
  }

  Future<void> _refreshPosProducts(BuildContext context) async {
    try {
      final posProvider = Provider.of<PosProductProvider>(
        context,
        listen: false,
      );
      await posProvider.loadImportedProducts(forceRefresh: true);
    } catch (_) {
      // PosProductProvider might not be available, ignore.
    }
  }

  Widget _buildArchivedList(
    BuildContext context,
    InventoryProvider provider,
    AppLocalizations localizations,
  ) {
    final theme = Theme.of(context);
    final archived = [...provider.archivedProducts]
      ..sort((a, b) => a.name.compareTo(b.name));

    if (archived.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.archive_outlined,
        title: 'Belum ada produk diarsipkan',
        subtitle:
            'Produk yang diarsipkan menyimpan resep dan riwayat penjualannya.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      itemCount: archived.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${archived.length} produk diarsipkan. Resep dan riwayat '
              'penjualannya tetap tersimpan.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        final product = archived[index - 1];
        final archivedDate = product.archivedAt;

        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: ListTile(
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${product.category} · '
              '${CurrencyUtils.formatRupiah(product.sellingPrice)}'
              '${archivedDate != null ? ' · diarsipkan ${archivedDate.day}/${archivedDate.month}/${archivedDate.year}' : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => _restoreProduct(context, provider, product),
                  child: const Text('Pulihkan'),
                ),
                IconButton(
                  tooltip: 'Hapus permanen',
                  onPressed: () => _confirmPermanentDelete(
                    context,
                    provider,
                    product,
                    localizations,
                  ),
                  icon: const Icon(Icons.delete_forever_outlined, size: 20),
                ),
              ],
            ),
          ),
        );
      },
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
        filename =
            'products_export_${DateTime.now().millisecondsSinceEpoch}.csv';
        mimeType = 'text/csv';
        fileExtension = 'csv';
      } else {
        // JSON export
        final jsonList = products.map((p) => p.toMap()).toList();
        content = const JsonEncoder.withIndent('  ').convert(jsonList);
        filename =
            'products_export_${DateTime.now().millisecondsSinceEpoch}.json';
        mimeType = 'application/json';
        fileExtension = 'json';
      }

      if (!mounted) return;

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
        final savedUri = await FilePicker.saveFile(
          dialogTitle: 'Save Products Export',
          fileName: filename,
          bytes: utf8.encode(content),
          mimeType: fileExtension == 'csv' ? 'text/csv' : 'application/json',
        );

        if (savedUri != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('File saved to: ${savedUri.path}'),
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

        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: mimeType)],
            text: 'Products Export for POS',
          ),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Exported ${products.length} product(s) successfully',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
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
