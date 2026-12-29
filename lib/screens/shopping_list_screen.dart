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
import '../themes/app_colors.dart';
import '../utils/error_handler.dart';
import '../utils/unit_format.dart';
import '../widgets/currency_widgets.dart';
import '../widgets/shell/shell_models.dart';
import 'inventory_screen.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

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
      final db = LocalDatabaseService.shared;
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
    final service = await LocalDatabaseService.shared.posTransactionService;
    return service.getAllPosTransactions();
  }

  ShoppingListService get _service => ShoppingListService(
    suggestions: RestockSuggestionService(
      transactionLoader: () => _transactions(),
      productLoader: () => LocalDatabaseService.shared.getAllProducts(),
      inventoryLoader: () => LocalDatabaseService.shared.getAllInventoryItems(),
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
          '${line.name}: ${_formatQuantity(line.quantity)} '
          '${formatUnitLabel(line.unit)}',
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

  String _formatQuantity(double quantity) => quantity.toStringAsFixed(
    quantity.roundToDouble() == quantity ? 0 : 1,
  );

  void _openLowStockInventory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const InventoryScreen(initialShowLowStockOnly: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: PageHeader(title: l10n.shoppingListTitle),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _groups.isEmpty
          ? _buildEmptyState(context, l10n)
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final group in _groups)
                          _buildGroupCard(context, l10n, group),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.accentSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: 28,
                  color: colors.accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.shoppingListEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('shopping-list-empty-cta'),
                onPressed: _openLowStockInventory,
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: Text(l10n.shoppingListViewLowStock),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGroupCard(
    BuildContext context,
    AppLocalizations l10n,
    ShoppingListGroup group,
  ) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      key: Key('shopping-list-group-${group.supplierId}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    group.supplierName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                RupiahText(
                  amount: group.estimatedTotal,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(
              height: 1,
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            for (final line in group.lines)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  line.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  '${_formatQuantity(line.quantity)} '
                  '${formatUnitLabel(line.unit)}',
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    fontFeatures: _tabularFigures,
                  ),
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
