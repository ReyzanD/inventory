import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/pos_product_provider.dart';
import '../models/product.dart';
import 'add_product_screen.dart';
import '../widgets/product/product_filter_toolbar.dart';
import '../widgets/product/product_table_view.dart';
import '../themes/app_theme.dart';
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
import '../services/profit_target_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  ProductRecipeFilter _recipeFilter = ProductRecipeFilter.all;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;
  bool _showArchived = false;

  /// Sisa target keuntungan periode berjalan (target − laba periode ini).
  /// 0 berarti target belum diatur atau sudah tercapai.
  double _targetRemaining = 0;

  /// True bila target keuntungan sedang diatur, dipakai menandai produk yang
  /// marginnya tak akan pernah bisa menutup target.
  bool _hasProfitTarget = false;

  final Debouncer _debouncer = Debouncer();
  final BackupRestoreService _backupService = BackupRestoreService();

  void _openAddOrEditProduct([Product? product]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddProductScreen(product: product, fromPosApp: false),
      ),
    ).then((_) {
      if (!mounted) return;
      context.inventoryProvider.loadProducts();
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
  }

  @override
  void initState() {
    super.initState();
    _loadTargetRemaining();
  }

  /// Hitung sisa target keuntungan periode berjalan untuk kolom "Unit ke
  /// Target".
  ///
  /// Hanya dijalankan bila target diatur, dan kegagalannya tidak boleh
  /// mengganggu daftar produk (kolom cukup menampilkan "-").
  Future<void> _loadTargetRemaining() async {
    final progress = await ProfitTargetService().load();
    if (!mounted || progress == null) return;

    SafeStateHelper.safeSetState(this, () {
      _hasProfitTarget = progress.hasTarget;
      _targetRemaining = progress.hasTarget ? progress.remaining : 0;
    });
  }

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: PageHeader(
        title: localizations.products,
        subtitle:
            localizations.productsSubtitle,
        actions: [
          TextButton.icon(
            key: const Key('product-archive-button'),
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
                  ? localizations.backToProducts
                  : localizations.archiveTabWithCount(
                      '${context.watch<InventoryProvider>().archivedProducts.length}',
                    ),
            ),
          ),
          OutlinedButton.icon(
            key: const Key('product-export-button'),
            onPressed: _isExporting ? null : _exportProducts,
            icon: _isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file, size: 18),
            label: Text(
              localizations.exportToPos,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          ElevatedButton.icon(
            key: const Key('product-add-button'),
            onPressed: () => _openAddOrEditProduct(),
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              localizations.addProductAction,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: InventoryTheme.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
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
                  color: context.appColors.dangerSurface,
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: context.appColors.danger),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ErrorHandler.getUserFriendlyMessage(
                            provider.productsError,
                          ),
                          style: TextStyle(color: context.appColors.danger),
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
                      style: TextStyle(color: context.appColors.muted),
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

          // Apply filters
          List<Product> filteredProducts = FilterHelper.applyProductFilters(
            products: provider.products,
            searchQuery: _searchQuery,
            category: _selectedCategory,
          );

          if (_recipeFilter == ProductRecipeFilter.complete) {
            filteredProducts = filteredProducts
                .where((p) => p.components.isNotEmpty)
                .toList();
          } else if (_recipeFilter == ProductRecipeFilter.missing) {
            filteredProducts = filteredProducts
                .where((p) => p.components.isEmpty)
                .toList();
          }

          if (_startDate != null && _endDate != null) {
            final start = DateTime(
              _startDate!.year,
              _startDate!.month,
              _startDate!.day,
            );
            final end = DateTime(
              _endDate!.year,
              _endDate!.month,
              _endDate!.day,
              23,
              59,
              59,
            );
            filteredProducts = filteredProducts
                .where(
                  (p) =>
                      !p.dateCreated.isBefore(start) &&
                      !p.dateCreated.isAfter(end),
                )
                .toList();
          }

          // Apply sorting
          if (_selectedSort == 'Margin High-Low') {
            filteredProducts = List<Product>.from(filteredProducts)
              ..sort((a, b) {
                final aProfit =
                    a.sellingPrice - provider.calculateProductCogs(a.id);
                final bProfit =
                    b.sellingPrice - provider.calculateProductCogs(b.id);
                return bProfit.compareTo(aProfit);
              });
          } else if (_selectedSort == 'Target Units Low-High' ||
              _selectedSort == 'Target Units High-Low') {
            // Urutkan berdasarkan perkiraan unit untuk menutup sisa target.
            // Produk tanpa resep/margin positif tidak punya angka dan ditaruh
            // paling bawah.
            int? unitsFor(Product product) {
              if (_targetRemaining <= 0 || product.components.isEmpty) {
                return null;
              }
              final cogs = provider.calculateProductCogs(product.id);
              final unitProfit = product.sellingPrice - cogs;
              if (cogs <= 0 || unitProfit <= 0) return null;
              return (_targetRemaining / unitProfit).ceil();
            }

            final ascending = _selectedSort == 'Target Units Low-High';
            filteredProducts = List<Product>.from(filteredProducts)
              ..sort((a, b) {
                final aUnits = unitsFor(a);
                final bUnits = unitsFor(b);
                if (aUnits == null && bUnits == null) {
                  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                }
                if (aUnits == null) return 1;
                if (bUnits == null) return -1;
                return ascending
                    ? aUnits.compareTo(bUnits)
                    : bUnits.compareTo(aUnits);
              });
          } else {
            filteredProducts = SortHelper.sortProducts(
              filteredProducts,
              _selectedSort,
            );
          }

          final inventoryById = provider.inventoryItems.toMapById();

          return Column(
            children: [
              // Compact single-row filter & search toolbar
              ProductFilterToolbar(
                searchQuery: _searchQuery,
                onSearchChanged: (query) {
                  _debouncer.call(() {
                    if (mounted && _searchQuery != query) {
                      SafeStateHelper.safeSetState(this, () {
                        _searchQuery = query;
                      });
                    }
                  }, milliseconds: 350);
                },
                categories: categories,
                selectedCategory: _selectedCategory,
                onCategoryChanged: (category) {
                  SafeStateHelper.safeSetState(this, () {
                    _selectedCategory = category;
                  });
                },
                recipeFilter: _recipeFilter,
                onRecipeFilterChanged: (filter) {
                  SafeStateHelper.safeSetState(this, () {
                    _recipeFilter = filter;
                  });
                },
                startDate: _startDate,
                endDate: _endDate,
                onDateRangeChanged: (start, end) {
                  SafeStateHelper.safeSetState(this, () {
                    _startDate = start;
                    _endDate = end;
                  });
                },
                selectedSort: _selectedSort,
                onSortChanged: (sortOption) {
                  SafeStateHelper.safeSetState(this, () {
                    _selectedSort = sortOption;
                  });
                },
              ),
              // Expandable product table
              Expanded(
                child: filteredProducts.isEmpty
                    ? const EmptySearchStateWidget()
                    : ProductTableView(
                        products: filteredProducts,
                        inventoryById: inventoryById,
                        targetRemaining: _targetRemaining,
                        hasProfitTarget: _hasProfitTarget,
                        calculateCogs: (product) =>
                            provider.calculateProductCogs(product.id),
                        onEdit: (product) => _openAddOrEditProduct(product),
                        onArchive: (product) => _confirmArchiveProduct(
                          context,
                          provider,
                          product,
                          localizations,
                        ),
                        onDelete: (product) => _confirmPermanentDelete(
                          context,
                          provider,
                          product,
                          localizations,
                        ),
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
        title: Text(localizations.archiveProductTitle(product.name)),
        content: Text(
          localizations.archiveProductBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.archiveAction),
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
        localizations.productArchivedBody(product.name),
        title: localizations.productArchivedTitle,
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations.archiveProductFailed,
      );
    }
  }

  Future<void> _restoreProduct(
    BuildContext context,
    InventoryProvider provider,
    Product product,
  ) async {
    final localizations = AppLocalizations.of(context);
    try {
      await provider.restoreProduct(product.id);
      if (!context.mounted) return;
      await _refreshPosProducts(context);
      if (!context.mounted) return;
      ErrorHandler.showInfoToast(
        context,
        localizations?.productRestoredBody(product.name) ??
            '${product.name} kembali ke daftar produk dan POS',
        title: localizations?.productRestoredTitle ?? 'Produk dipulihkan',
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.restoreProductFailed ?? 'Gagal memulihkan produk',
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
        title: Text(
          localizations.deletePermanentlyTitle,
        ),
        content: Text(
          localizations.deleteProductBody(product.name),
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
            child: Text(
              localizations.deletePermanentlyAction,
            ),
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
        localizations.productDeletedBody(product.name),
        title: localizations.deletedTitle,
      );
    } catch (e) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations.deleteProductFailed,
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
      return EmptyStateWidget(
        icon: Icons.archive_outlined,
        title:
            localizations.noArchivedProductsTitle,
        subtitle:
            localizations.noArchivedProductsBody,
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
              localizations.archivedProductsSummary('${archived.length}'),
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
              '${archivedDate != null ? localizations.archivedOnSuffix('${archivedDate.day}/${archivedDate.month}/${archivedDate.year}') : ''}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => _restoreProduct(context, provider, product),
                  child: Text(localizations.restoreAction),
                ),
                IconButton(
                  tooltip:
                      localizations.deletePermanentlyTooltip,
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
    final localizations = AppLocalizations.of(context);

    setState(() {
      _isExporting = true;
    });

    try {
      final provider = context.read<InventoryProvider>();
      final products = provider.getExportableProducts();

      if (products.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizations?.noProductsToExport ??
                  'Tidak ada produk untuk diekspor',
            ),
            backgroundColor: context.appColors.warning,
          ),
        );
        return;
      }

      // Show format selection dialog
      final format = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(localizations?.exportFormat ?? 'Format Ekspor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.table_chart),
                title: const Text('CSV'),
                subtitle: Text(
                  localizations?.csvDescription ?? 'Nilai dipisahkan koma',
                ),
                onTap: () => Navigator.pop(context, 'csv'),
              ),
              ListTile(
                leading: const Icon(Icons.code),
                title: const Text('JSON'),
                subtitle: Text(
                  localizations?.javascriptObjectNotation ??
                      'JavaScript Object Notation',
                ),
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
          title: Text(
            localizations?.exportProductsDialogTitle ?? 'Ekspor Produk',
          ),
          content: Text(
            localizations?.chooseExportMethod ??
                'Pilih cara mengekspor file:',
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.save),
              label: Text(localizations?.saveFile ?? 'Simpan File'),
              onPressed: () => Navigator.pop(context, 'save'),
            ),
            TextButton.icon(
              icon: const Icon(Icons.share),
              label: Text(localizations?.share ?? 'Bagikan'),
              onPressed: () => Navigator.pop(context, 'share'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(localizations?.cancel ?? 'Batal'),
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
          dialogTitle:
              localizations?.saveProductExportDialogTitle ??
              'Simpan Ekspor Produk',
          fileName: filename,
          bytes: utf8.encode(content),
          mimeType: fileExtension == 'csv' ? 'text/csv' : 'application/json',
        );

        if (savedUri != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  localizations?.fileSavedToPath(savedUri.path) ??
                      'File disimpan di: ${savedUri.path}',
                ),
                backgroundColor: context.appColors.success,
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
            text:
                localizations?.exportProductsShareText ??
                'Ekspor Produk untuk POS',
          ),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizations?.productsExportedSuccess('${products.length}') ??
                    'Berhasil mengekspor ${products.length} produk',
              ),
              backgroundColor: context.appColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.exportProductsFailed ?? 'Gagal mengekspor produk',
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
