import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../models/supplier.dart';
import '../services/pos_export_service.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../services/restock_suggestion_service.dart';
import '../services/shopping_list_service.dart';
import '../services/supplier_restock_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';

/// Daftar belanja per supplier, dibuat dari saran restock.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<ShoppingListGroup> _groups = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final db = LocalDatabaseService();
      final suppliers = await db.getAllSuppliers();
      final service = ShoppingListService(
        suggestions: RestockSuggestionService(
          transactionLoader: () => _transactions(),
          productLoader: () => db.getAllProducts(),
          inventoryLoader: () => db.getAllInventoryItems(),
        ),
        supplierLoader: () async => suppliers,
      );
      final groups = await service.build();
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _loading = false;
        _suppliers = suppliers;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ErrorHandler.showErrorSnackBar(context, e);
    }
  }

  List<Supplier> _suppliers = const [];

  Future<List<PosTransaction>> _transactions() async {
    final service = await LocalDatabaseService().posTransactionService;
    return service.getAllPosTransactions();
  }

  ShoppingListService get _service => ShoppingListService(
    suggestions: RestockSuggestionService(
      transactionLoader: () => _transactions(),
      productLoader: () => LocalDatabaseService().getAllProducts(),
      inventoryLoader: () => LocalDatabaseService().getAllInventoryItems(),
    ),
    supplierLoader: () async => _suppliers,
  );

  Future<void> _receive(ShoppingListGroup group, ShoppingListLine line) async {
    final provider = context.read<InventoryProvider>();
    final item = ShoppingListService.findItem(provider.inventoryItems, line);
    if (item == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(dialogContext)!.stockReceivedAction),
        content: Text(
          '${line.name}: '
          '${line.quantity.toStringAsFixed(line.quantity.roundToDouble() == line.quantity ? 0 : 1)} '
          '${line.unit}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(dialogContext)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(dialogContext)!.save),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      Supplier? supplier;
      for (final entry in _suppliers) {
        if (entry.id == group.supplierId) supplier = entry;
      }
      await SupplierRestockService().restock(
        item: item,
        supplier: supplier,
        quantity: line.quantity,
        unitCost: item.costPerUnit,
      );
      await provider.loadInventoryItems(forceRefresh: true);
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)!.stockReceivedAction,
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: PageHeader(title: l10n.shoppingListTitle),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _groups.isEmpty
          ? Center(child: Text(l10n.shoppingListEmpty))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final group in _groups)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  group.supplierName,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text(
                                CurrencyUtils.formatRupiah(
                                  group.estimatedTotal,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const Divider(),
                          for (final line in group.lines)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(line.name),
                              subtitle: Text(
                                '${line.quantity.toStringAsFixed(line.quantity.roundToDouble() == line.quantity ? 0 : 1)} '
                                '${line.unit}',
                              ),
                              trailing: TextButton(
                                onPressed: () => _receive(group, line),
                                child: Text(l10n.stockReceivedAction),
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _share(group),
                              icon: const Icon(Icons.ios_share, size: 16),
                              label: Text(l10n.shareShoppingList),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _share(ShoppingListGroup group) async {
    final text = _service.buildText(group);
    await _exportText(text);
  }

  Future<void> _exportText(String text) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(dialogContext)!.shoppingListTitle),
        content: SingleChildScrollView(child: SelectableText(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(dialogContext)!.ok),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await PosExportService().shareText(text);
            },
            icon: const Icon(Icons.ios_share, size: 16),
            label: Text(AppLocalizations.of(dialogContext)!.shareShoppingList),
          ),
        ],
      ),
    );
  }
}
