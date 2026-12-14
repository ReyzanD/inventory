import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/inventory_item.dart';
import 'add_inventory_item_screen.dart';
import '../widgets/inventory_item_card.dart';
import '../widgets/inventory/inventory_filter_toolbar.dart';
import '../widgets/inventory/inventory_table_view.dart';
import '../themes/app_theme.dart';
import '../widgets/add_stock_dialog.dart';
import '../widgets/deduct_stock_dialog.dart';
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
import '../widgets/shell/shell_models.dart';
import '../widgets/waste_log_dialog.dart';
import '../services/settings_service.dart';

class InventoryScreen extends StatefulWidget {
  /// Buka layar langsung dalam mode "hanya stok menipis". Dipakai oleh kartu
  /// KPI dan notifikasi stok agar klik selalu mendarat di daftar yang relevan.
  final bool initialShowLowStockOnly;

  const InventoryScreen({super.key, this.initialShowLowStockOnly = false});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';
  String _selectedCategory = '';
  String _selectedSort = 'Name A-Z';
  double? _minStock;
  double? _maxStock;
  DateTime? _startDate;
  DateTime? _endDate;
  late bool _showLowStockOnly;
  bool? _userSelectedTableView;
  bool _isInitialized = false;
  bool _isImporting = false;
  bool _hasCheckedRouteArgs = false;

  final Debouncer _debouncer = Debouncer();
  final BackupRestoreService _backupService = BackupRestoreService();

  /// Nama supplier per ID, dimuat sekali dan diperbarui setelah item diedit
  /// supaya tabel tidak perlu query untuk setiap baris.
  Map<String, String> _supplierNames = const {};

  @override
  void initState() {
    super.initState();
    _showLowStockOnly = widget.initialShowLowStockOnly;
    // Load data after first frame to avoid semantics conflicts
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isInitialized) {
        _isInitialized = true;
        Future.delayed(Duration(milliseconds: 100), () {
          if (mounted) {
            context.inventoryProvider.loadInventoryItems();
            _loadSupplierNames();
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
        dialogTitle:
            AppLocalizations.of(context)?.inventoryCsvDialogTitle ??
            'Pilih File CSV Inventori',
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
        throw Exception('Format CSV tidak valid');
      }

      // Parse CSV
      final importedItems = _backupService.importInventoryFromCsv(fileContent);

      if (importedItems.isEmpty) {
        if (mounted) {
          ErrorHandler.showWarningToast(
            context,
            AppLocalizations.of(context)?.noValidItemsInFile ??
                'Tidak ada bahan valid yang ditemukan dalam file',
          );
        }
        return;
      }

      if (!mounted) return;

      // Show confirmation dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          return AlertDialog(
            title: Text(l10n?.importInventoryTitle ?? 'Impor Data Inventori'),
            content: Text(
              l10n?.importInventoryBody(importedItems.length.toString()) ??
                  'Ditemukan ${importedItems.length} bahan dalam file.\n\n'
                      'Bahan dengan ID yang sudah ada akan diperbarui, dan bahan baru akan ditambahkan.\n\n'
                      'Lanjutkan?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n?.cancel ?? 'Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n?.importLabel ?? 'Impor'),
              ),
            ],
          );
        },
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
          AppLocalizations.of(
                context,
              )?.importedItemsSuccess(importedItems.length.toString()) ??
              'Berhasil mengimpor ${importedItems.length} bahan',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage:
              AppLocalizations.of(context)?.importInventoryFailed ??
              'Gagal mengimpor data inventori',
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

  void _openAddOrEditItem([InventoryItem? item]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddInventoryItemScreen(inventoryItem: item),
      ),
    ).then((_) {
      if (!mounted) return;
      context.inventoryProvider.loadInventoryItems();
      // Supplier bisa berubah dari form, jadi nama yang ditampilkan di tabel
      // dan detail harus dimuat ulang.
      _loadSupplierNames();
    });
  }

  void _openItemDetail(InventoryItem item) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: InventoryItemDetailSheet(
            item: item,
            supplierName: item.supplierId == null
                ? null
                : _supplierNames[item.supplierId],
          ),
        ),
      ),
    );
  }

  /// Muat peta ID supplier → nama. Kegagalan hanya membuat nama supplier
  /// tidak tampil, bukan menggagalkan layar inventori.
  Future<void> _loadSupplierNames() async {
    try {
      final suppliers = await LocalDatabaseService().getAllSuppliers();
      if (!mounted) return;
      setState(() {
        _supplierNames = {
          for (final supplier in suppliers) supplier.id: supplier.name,
        };
      });
    } catch (e) {
      debugPrint('Gagal memuat nama supplier: $e');
    }
  }

  Future<void> _handleAddStock(InventoryItem item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddStockDialog(
        itemName: item.name,
        unit: item.unit,
        currentQuantity: item.quantity,
      ),
    );

    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context);

    try {
      final quantityToAdd = result['quantity'] as double;
      final reason = result['reason'] as String?;
      final recordAsExpense = result['recordAsExpense'] as bool? ?? false;

      await Provider.of<InventoryProvider>(
        context,
        listen: false,
      ).addStockToItem(item.id, quantityToAdd, reason: reason);

      if (recordAsExpense) {
        try {
          final databaseService = LocalDatabaseService();
          final expenseService = await databaseService.expenseService;
          final expense = Expense(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            description:
                l10n?.stockAdditionExpense(item.name) ??
                'Penambahan Stok: ${item.name}',
            amount: quantityToAdd * item.costPerUnit,
            category: ExpenseCategory.supplies,
            expenseDate: DateTime.now(),
            notes:
                l10n?.stockRestockNote(
                  quantityToAdd.toString(),
                  item.unit,
                ) ??
                'Restok $quantityToAdd ${item.unit}',
            dateCreated: DateTime.now(),
          );
          await expenseService.insertExpense(expense);
        } catch (e) {
          debugPrint('Failed to create expense: $e');
        }
      }

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          AppLocalizations.of(context)?.stockAdded(
                quantityToAdd.toStringAsFixed(2),
                item.unit,
              ) ??
              'Stok berhasil ditambahkan: +${quantityToAdd.toStringAsFixed(2)} ${item.unit}',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  Future<void> _handleDeductStock(InventoryItem item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => DeductStockDialog(
        itemName: item.name,
        unit: item.unit,
        currentQuantity: item.quantity,
      ),
    );

    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context);

    try {
      final quantityToDeduct = result['quantity'] as double;
      final reason = result['reason'] as String;
      final recordAsExpense = result['recordAsExpense'] as bool? ?? false;

      await Provider.of<InventoryProvider>(
        context,
        listen: false,
      ).deductStockFromItem(item.id, quantityToDeduct, reason: reason);

      if (recordAsExpense) {
        try {
          final databaseService = LocalDatabaseService();
          final expenseService = await databaseService.expenseService;
          final expense = Expense(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            description:
                l10n?.stockDeductionExpense(item.name, reason) ??
                'Pengurangan Stok ($reason): ${item.name}',
            amount: quantityToDeduct * item.costPerUnit,
            category: ExpenseCategory.supplies,
            expenseDate: DateTime.now(),
            notes:
                l10n?.stockDeductionNote(
                  quantityToDeduct.toString(),
                  reason,
                  item.unit,
                ) ??
                'Pengurangan $quantityToDeduct ${item.unit}: $reason',
            dateCreated: DateTime.now(),
          );
          await expenseService.insertExpense(expense);
        } catch (e) {
          debugPrint('Failed to create deduction expense: $e');
        }
      }

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          AppLocalizations.of(context)?.stockDeducted(
                quantityToDeduct.toStringAsFixed(2),
                reason,
                item.unit,
              ) ??
              'Stok berhasil dikurangi: -${quantityToDeduct.toStringAsFixed(2)} ${item.unit} ($reason)',
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showErrorSnackBar(context, e);
      }
    }
  }

  void _handleDeleteItem(
    InventoryItem item,
    InventoryProvider provider,
    AppLocalizations localizations,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(localizations.deleteItem),
          content: Text(
            '${localizations.areYouSure} ${localizations.thisActionCannotBeUndone}\n\n${item.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.cancel),
            ),
            TextButton(
              onPressed: () async {
                final deletedItem = item;
                try {
                  await provider.deleteInventoryItem(item.id);
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(localizations.itemDeleted),
                        action: SnackBarAction(
                          label:
                              AppLocalizations.of(
                                context,
                              )?.undoAction ??
                              'Urungkan',
                          onPressed: () async {
                            await Provider.of<InventoryProvider>(
                              context,
                              listen: false,
                            ).addInventoryItem(deletedItem);
                          },
                        ),
                      ),
                    );
                } catch (e) {
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop();
                  if (!mounted) return;
                  ErrorHandler.showErrorSnackBar(
                    context,
                    e,
                    customMessage:
                        AppLocalizations.of(context)?.deleteItemFailed ??
                        'Gagal menghapus bahan',
                    onRetry: () async {
                      try {
                        await provider.deleteInventoryItem(item.id);
                        if (!mounted) return;
                        ErrorHandler.showSuccessSnackBar(
                          context,
                          AppLocalizations.of(context)?.itemDeletedSuccess ??
                              'Bahan berhasil dihapus',
                        );
                      } catch (retryError) {
                        if (!mounted) return;
                        ErrorHandler.showErrorSnackBar(context, retryError);
                      }
                    },
                  );
                }
              },
              child: Text(
                localizations.delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Catat limbah. Perangkat kasir hanya boleh bila pemilik mengizinkan.
  Future<void> _logWaste() async {
    final settings = await SettingsService().loadSettings();
    if (!mounted) return;
    if (settings.isCashier && !settings.allowCashierWaste) {
      ErrorHandler.showWarningToast(
        context,
        AppLocalizations.of(context)!.wasteAction,
      );
      return;
    }

    final provider = Provider.of<InventoryProvider>(context, listen: false);
    final items = provider.inventoryItems;
    if (items.isEmpty) return;

    final input = await WasteLogDialog.show(context, items: items);
    if (input == null || !mounted) return;

    try {
      await provider.logWaste(
        inventoryItemId: input.item.id,
        quantity: input.quantity,
        reason: input.reason,
        note: input.note,
        recordedBy: settings.cashierName,
      );
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)!.wasteSaved,
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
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
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final showTableView = _userSelectedTableView ?? isDesktop;

    return Scaffold(
      appBar: PageHeader(
        title: localizations!.inventory,
        subtitle: localizations.inventorySubtitle,
        actions: [
          // Di layar sempit cukup ikon supaya app bar tidak meluap.
          if (MediaQuery.sizeOf(context).width < 700)
            IconButton(
              key: const Key('inventory-waste-button'),
              onPressed: _logWaste,
              tooltip: localizations.wasteAction,
              icon: Icon(AppIcons.lowStock, size: 20),
            )
          else
            OutlinedButton.icon(
              key: const Key('inventory-waste-button'),
              onPressed: _logWaste,
              icon: Icon(AppIcons.lowStock, size: 18),
              label: Text(localizations.wasteAction),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          OutlinedButton.icon(
            key: const Key('inventory-import-button'),
            onPressed: _isImporting ? null : _importInventoryItems,
            icon: _isImporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(AppIcons.import, size: 18),
            label: Text(localizations.importLabel),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          ElevatedButton.icon(
            key: const Key('inventory-add-button'),
            onPressed: () => _openAddOrEditItem(),
            icon: Icon(AppIcons.add, size: 18),
            label: Text(localizations.addMaterial),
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
              // Compact single-row search and filter toolbar
              InventoryFilterToolbar(
                searchQuery: _searchQuery,
                onSearchChanged: (query) {
                  _debouncer.call(() {
                    if (mounted) {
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
                minStock: _minStock,
                maxStock: _maxStock,
                onStockRangeChanged: (min, max) {
                  SafeStateHelper.safeSetState(this, () {
                    _minStock = min;
                    _maxStock = max;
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
                isTableView: showTableView,
                onViewModeChanged: (isTable) {
                  SafeStateHelper.safeSetState(this, () {
                    _userSelectedTableView = isTable;
                  });
                },
              ),
              // Low stock filter indicator
              if (_showLowStockOnly)
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        AppIcons.lowStock,
                        size: 18,
                        color: Colors.amber[800],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          localizations.lowStockFilterActive,
                          style: TextStyle(
                            fontSize: 12,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFFFDE68A)
                                : Colors.amber[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFFFDE68A)
                              : Colors.amber[800],
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          SafeStateHelper.safeSetState(this, () {
                            _showLowStockOnly = false;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              // Inventory list / table
              Expanded(
                child: filteredItems.isEmpty
                    ? const EmptySearchStateWidget()
                    : showTableView
                    ? InventoryTableView(
                        items: filteredItems,
                        supplierNames: _supplierNames,
                        onRowTap: _openItemDetail,
                        onAddStock: _handleAddStock,
                        onDeductStock: _handleDeductStock,
                        onEdit: _openAddOrEditItem,
                        onDelete: (item) =>
                            _handleDeleteItem(item, provider, localizations),
                      )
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
                                  mainAxisExtent: isVeryWideScreen ? 204 : 190,
                                  crossAxisSpacing: 6,
                                  mainAxisSpacing: 6,
                                ),
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                            itemCount: filteredItems.length,
                            addAutomaticKeepAlives: true,
                            physics: const AlwaysScrollableScrollPhysics(),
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
                                onCardTap: () => _openItemDetail(item),
                                onAddStock: () => _handleAddStock(item),
                                onDeductStock: () => _handleDeductStock(item),
                                onEdit: () => _openAddOrEditItem(item),
                                onDelete: () => _handleDeleteItem(
                                  item,
                                  provider,
                                  localizations,
                                ),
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
