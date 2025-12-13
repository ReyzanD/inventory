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
import '../l10n/app_localizations.dart';
import 'package:flutter/scheduler.dart';

class InventoryScreen extends StatefulWidget {
  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  double _minStock = 0.0;
  double _maxStock = 10000.0;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isInitialized = false;

  final Debouncer _debouncer = Debouncer();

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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddInventoryItemScreen()),
          ).then((_) {
            context.inventoryProvider.loadInventoryItems();
          });
        },
        child: Icon(Icons.add),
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
                  color: Colors.red.withOpacity(0.1),
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red),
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
              icon: Icons.inventory_2_outlined,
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
              // Inventory list
              Expanded(
                child: filteredItems.isEmpty
                    ? EmptySearchStateWidget()
                    : ListView.builder(
                        key: ValueKey(
                          'inventory_list_${filteredItems.length}_${_searchQuery}_${_selectedCategory}',
                        ),
                        itemCount: filteredItems.length,
                        // Optimasi: cache lebih banyak item untuk scroll yang lebih smooth
                        cacheExtent: 1000,
                        // Optimasi: gunakan addAutomaticKeepAlives untuk menjaga state
                        addAutomaticKeepAlives: true,
                        // Hapus addRepaintBoundaries untuk menghindari layout issues
                        // Gunakan shrinkWrap untuk menghindari layout issues
                        shrinkWrap: false,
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

                              if (result != null && mounted) {
                                try {
                                  final quantityToAdd =
                                      result['quantity'] as double;
                                  final reason = result['reason'] as String?;

                                  await Provider.of<InventoryProvider>(
                                    context,
                                    listen: false,
                                  ).addStockToItem(
                                    item.id,
                                    quantityToAdd,
                                    reason: reason,
                                  );

                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Stok berhasil ditambahkan: +${quantityToAdd.toStringAsFixed(2)} ${item.unit}',
                                        ),
                                        backgroundColor: Colors.green,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                        duration: Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddInventoryItemScreen(
                                    inventoryItem: item,
                                  ),
                                ),
                              ).then((_) {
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
                                            await provider.deleteInventoryItem(
                                              item.id,
                                            );
                                            Navigator.of(context).pop();
                                            // Show undoable delete message
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    localizations.itemDeleted,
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
                                                  Navigator.of(context).pop();
                                                  ErrorHandler.showSuccessSnackBar(
                                                    context,
                                                    'Item deleted successfully',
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
}
