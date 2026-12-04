import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/inventory_item.dart';
import 'add_inventory_item_screen.dart';
import '../widgets/inventory_item_card.dart';
import '../widgets/search_and_filter_bar.dart';
import '../widgets/add_stock_dialog.dart';
import '../utils/debouncer.dart';
import '../widgets/loading_widgets.dart';
import '../utils/error_handler.dart';
import '../utils/provider_extensions.dart';
import '../utils/filter_helper.dart';
import '../utils/sort_helper.dart';
import '../utils/list_extensions.dart';
import '../utils/safe_state_helper.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:flutter/scheduler.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../services/backup_restore_service.dart';
import '../utils/app_icons.dart';
import '../widgets/inventory_item_detail_sheet.dart';
import '../models/expense.dart';
import '../services/local_database_service.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  double _minStock = 0.0;
  double _maxStock = 10000.0;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _showLowStockOnly = false;
  bool _isInitialized = false;
  bool _isImporting = false;
  bool _hasCheckedRouteArgs = false;

  final Debouncer _debouncer = Debouncer();
  final BackupRestoreService _backupService = BackupRestoreService();

  @override
  void initState() {
    super.initState();
    // Load data after first frame to avoid semantics conflicts
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isInitialized) {
        _isInitialized = true;
        Future.delayed(Duration(milliseconds: 100), () {
          if (mounted) {
            context.inventoryProvider.loadInventoryItems();
          }
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check for route arguments only once
    if (!_hasCheckedRouteArgs) {
      _hasCheckedRouteArgs = true;
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic> && args['showLowStockOnly'] == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _showLowStockOnly = true;
            });
          }
        });
      }
    }
  }

  Future<void> _importInventoryItems() async {
    if (_isImporting) return;

    setState(() {
      _isImporting = true;
    });

    try {
      // Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        dialogTitle: 'Select Inventory CSV File',
      );

      if (files.isEmpty || files.single.path == null) {
        setState(() {
          _isImporting = false;
        });
        return;
      }

      final filePath = files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();

      // Validate CSV
      if (!_backupService.validateInventoryCsv(fileContent)) {
        throw Exception('Invalid CSV format');
      }

      // Parse CSV
      final importedItems = _backupService.importInventoryFromCsv(fileContent);

      if (importedItems.isEmpty) {
        if (mounted) {
          ErrorHandler.showWarningToast(
            context,
            'No valid items found in file',
          );
        }
        return;
      }

      if (!mounted) return;

      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Import Inventory Items'),
          content: Text(
            'Found ${importedItems.length} item(s) in the file.\n\n'
            'Items with existing IDs will be updated, new items will be added.\n\n'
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
          _isImporting = false;
        });
        return;
      }

      if (!mounted) return;

      // Import items
      final provider = Provider.of<InventoryProvider>(context, listen: false);
      await provider.importInventoryItems(importedItems);

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          'Successfully imported ${importedItems.length} item(s)',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: 'Failed to import inventory items',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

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
        title: Text(localizations!.inventory),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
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
                : Icon(AppIcons.import),
            onPressed: _isImporting ? null : _importInventoryItems,
            tooltip: 'Import Inventory Items',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddInventoryItemScreen()),
          ).then((_) {
            if (!context.mounted) return;
            context.inventoryProvider.loadInventoryItems();
          });
        },
        child: Icon(AppIcons.add),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          // Prevent rebuilds during layout
          if (!mounted) return SizedBox.shrink();

          // Show loading indicator when loading
          if (provider.isLoadingInventory) {
            return LoadingIndicator(
              message: localizations.loadingInventoryItems,
            );
          }

          // Error banner if load failed
          if (provider.inventoryError != null) {
            return Column(
              children: [
                Container(
                  width: double.infinity,
                  color: Colors.red.withValues(alpha: 0.1),
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(AppIcons.error, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ErrorHandler.getUserFriendlyMessage(
                            provider.inventoryError,
                          ),
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          context.inventoryProvider.loadInventoryItems();
                        },
                        child: Text(localizations.retry),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      localizations.unableToLoadInventory,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
              ],
            );
          }

          // Get unique categories for the filter dropdown
          // Use memoization to avoid recalculating on every rebuild
          final categories = provider.inventoryItems.isEmpty
              ? <String>[]
              : provider.inventoryItems.extractUniqueCategories();

          if (provider.inventoryItems.isEmpty) {
            return EmptyStateWidget(
              icon: AppIcons.inventory,
              title: localizations.noItemsFound,
              subtitle: localizations.tapToCreateFirstItem,
            );
          }

          // Apply all filters and sorting using helper utilities
          // Cache filtered items to avoid recalculating during layout
          List<InventoryItem> filteredItems;
          try {
            filteredItems = FilterHelper.applyInventoryFilters(
              items: provider.inventoryItems,
              searchQuery: _searchQuery,
              category: _selectedCategory,
              minStock: _minStock,
              maxStock: _maxStock,
              startDate: _startDate,
              endDate: _endDate,
              lowStockOnly: _showLowStockOnly,
            );

            // Apply sorting
            filteredItems = SortHelper.sortInventoryItems(
              filteredItems,
              _selectedSort,
            );
          } catch (e) {
            // If error during filtering, return empty list to prevent crash
            filteredItems = [];
          }

          return Column(
            children: [
              // Search and filter bar
              SearchAndFilterBar(
                hintText: 'Search inventory items...',
                categories: categories,
                sortOptions: [
                  'Name A-Z',
                  'Name Z-A',
                  'Quantity High-Low',
                  'Quantity Low-High',
                  'Date Added (Newest)',
                  'Price High-Low',
                ],
                onSearchChanged: (query) {
                  // Use debounced search
                  _debouncer.call(() {
                    if (mounted) {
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
                  SafeStateHelper.safeSetState(this, () {
                    _minStock = min;
                    _maxStock = max;
                  });
                },
                onDateRangeChanged: (start, end) {
                  SafeStateHelper.safeSetState(this, () {
                    _startDate = start;
                    _endDate = end;
                  });
                },
              ),
              // Low stock filter indicator
              if (_showLowStockOnly)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.lowStock,
                        size: 18,
                        color: Colors.orange[700],
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Showing low stock items only',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.orange[700],
                        ),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        onPressed: () {
                          SafeStateHelper.safeSetState(this, () {
                            _showLowStockOnly = false;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              // Inventory list
              Expanded(
                child: filteredItems.isEmpty
                    ? EmptySearchStateWidget()
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isVeryWideScreen = constraints.maxWidth > 600;
                          final columnCount = _getColumnCount(context);

                          return GridView.builder(
                            scrollCacheExtent: const ScrollCacheExtent.pixels(
                              1000,
                            ),
                            key: ValueKey(
                              'inventory_grid_${filteredItems.length}_${_searchQuery}_$_selectedCategory',
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columnCount,
                                  // Tinggi tetap: rasio aspek lama membuat kartu
                                  // jauh lebih tinggi dari isinya di ponsel.
                                  mainAxisExtent: isVeryWideScreen ? 210 : 196,
                                  crossAxisSpacing: 6,
                                  mainAxisSpacing: 6,
                                ),
                            padding: EdgeInsets.all(4),
                            itemCount: filteredItems.length,
                            addAutomaticKeepAlives: true,
                            physics: AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return InventoryItemCard(
                                name: item.name,
                                description: item.description,
                                quantity: item.quantity,
                                unit: item.unit,
                                costPerUnit: item.costPerUnit,
                                sellingPricePerUnit: item.sellingPricePerUnit,
                                category: item.category,
                                dateAdded: item.dateAdded,
                                lowStockThreshold: item.lowStockThreshold,
                                onLowStockTap: () {
                                  SafeStateHelper.safeSetState(this, () {
                                    _showLowStockOnly = true;
                                  });
                                },
                                onCardTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        InventoryItemDetailSheet(item: item),
                                  );
                                },
                                onAddStock: () async {
                                  final result =
                                      await showDialog<Map<String, dynamic>>(
                                        context: context,
                                        builder: (context) => AddStockDialog(
                                          itemName: item.name,
                                          unit: item.unit,
                                          currentQuantity: item.quantity,
                                        ),
                                      );

                                  if (result != null && context.mounted) {
                                    try {
                                      final quantityToAdd =
                                          result['quantity'] as double;
                                      final reason =
                                          result['reason'] as String?;
                                      final recordAsExpense =
                                          result['recordAsExpense'] as bool? ??
                                          false;

                                      await Provider.of<InventoryProvider>(
                                        context,
                                        listen: false,
                                      ).addStockToItem(
                                        item.id,
                                        quantityToAdd,
                                        reason: reason,
                                      );

                                      // Create expense if checkbox is checked
                                      if (recordAsExpense) {
                                        try {
                                          final databaseService =
                                              LocalDatabaseService();
                                          final expenseService =
                                              await databaseService
                                                  .expenseService;
                                          final expense = Expense(
                                            id: DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString(),
                                            description:
                                                'Stock Restock: ${item.name}',
                                            amount:
                                                quantityToAdd *
                                                item.costPerUnit,
                                            category: ExpenseCategory.supplies,
                                            expenseDate: DateTime.now(),
                                            notes:
                                                'Restocked $quantityToAdd ${item.unit}',
                                            dateCreated: DateTime.now(),
                                          );
                                          await expenseService.insertExpense(
                                            expense,
                                          );
                                        } catch (e) {
                                          // Log error but don't fail the operation
                                          debugPrint(
                                            'Failed to create expense: $e',
                                          );
                                        }
                                      }

                                      if (context.mounted) {
                                        ErrorHandler.showSuccessSnackBar(
                                          context,
                                          'Stok berhasil ditambahkan: +${quantityToAdd.toStringAsFixed(2)} ${item.unit}',
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ErrorHandler.showErrorSnackBar(
                                          context,
                                          e,
                                        );
                                      }
                                    }
                                  }
                                },
                                onEdit: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AddInventoryItemScreen(
                                            inventoryItem: item,
                                          ),
                                    ),
                                  ).then((_) {
                                    if (!context.mounted) return;
                                    Provider.of<InventoryProvider>(
                                      context,
                                      listen: false,
                                    ).loadInventoryItems();
                                  });
                                },
                                onDelete: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text(localizations.deleteItem),
                                        content: Text(
                                          '${localizations.areYouSure} ${localizations.thisActionCannotBeUndone}\n\n${item.name}?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(),
                                            child: Text(localizations.cancel),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              final deletedItem = item;
                                              try {
                                                await provider
                                                    .deleteInventoryItem(
                                                      item.id,
                                                    );
                                                if (!context.mounted) return;
                                                Navigator.of(context).pop();
                                                // Show undoable delete message
                                                ScaffoldMessenger.of(context)
                                                  ..hideCurrentSnackBar()
                                                  ..showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        localizations
                                                            .itemDeleted,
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
                                                              .addInventoryItem(
                                                                deletedItem,
                                                              );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                              } catch (e) {
                                                if (!context.mounted) return;
                                                Navigator.of(context).pop();
                                                // Show user-friendly error message
                                                ErrorHandler.showErrorSnackBar(
                                                  context,
                                                  e,
                                                  customMessage:
                                                      'Failed to delete item',
                                                  onRetry: () async {
                                                    try {
                                                      await provider
                                                          .deleteInventoryItem(
                                                            item.id,
                                                          );
                                                      if (!context.mounted) {
                                                        return;
                                                      }
                                                      Navigator.of(
                                                        context,
                                                      ).pop();
                                                      ErrorHandler.showSuccessSnackBar(
                                                        context,
                                                        'Item deleted successfully',
                                                      );
                                                    } catch (retryError) {
                                                      if (!context.mounted) {
                                                        return;
                                                      }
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
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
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

  int _getColumnCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) {
      return 2; // Small screens: 2 columns
    } else if (width < 1200) {
      return 3; // Medium screens: 3 columns
    } else {
      return 4; // Large screens: 4 columns
    }
  }
}
