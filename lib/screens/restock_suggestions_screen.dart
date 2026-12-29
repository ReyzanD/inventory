import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../models/supplier.dart';
import '../services/local_database_service.dart';
import '../services/restock_suggestion_service.dart';
import '../services/supplier_restock_service.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';
import '../widgets/supplier/restock_dialog.dart';
import 'inventory_screen.dart';
import '../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Saran belanja bahan dari resep dan penjualan 30 hari terakhir.
class RestockSuggestionsScreen extends StatefulWidget {
  const RestockSuggestionsScreen({super.key});

  @override
  State<RestockSuggestionsScreen> createState() =>
      _RestockSuggestionsScreenState();
}

class _RestockSuggestionsScreenState extends State<RestockSuggestionsScreen> {
  final LocalDatabaseService _database = LocalDatabaseService.shared;
  late final SupplierRestockService _restockService = SupplierRestockService(
    database: _database,
  );
  List<RestockSuggestion> _suggestions = const [];
  Map<String, InventoryItem> _itemsById = const {};
  Map<String, Supplier> _suppliersById = const {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final posService = await _database.posTransactionService;
      final service = RestockSuggestionService(
        transactionLoader: posService.getAllPosTransactions,
        productLoader: _database.getAllProducts,
        inventoryLoader: _database.getAllInventoryItems,
      );
      final suggestions = await service.load();
      final items = await _database.getAllInventoryItems();
      final suppliers = await _database.getAllSuppliers();
      if (!mounted) return;
      setState(() {
        _suggestions = suggestions;
        _itemsById = {for (final item in items) item.id: item};
        _suppliersById = {
          for (final supplier in suppliers) supplier.id: supplier,
        };
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            AppLocalizations.of(context)?.restockCalcFailed ??
            'Gagal menghitung saran restock',
      );
    }
  }

  String _quantity(double value) {
    final formatted = NumberFormat('#,##0.##', 'id_ID').format(value);
    return formatted;
  }

  /// Catat pembelian bahan dari saran: stok bertambah dan pengeluaran ikut
  /// tercatat. Jumlah dan harga beli tetap bisa diubah sebelum disimpan.
  Future<void> _buy(RestockSuggestion suggestion) async {
    final l10n = AppLocalizations.of(context);
    final item = _itemsById[suggestion.inventoryItemId];
    if (item == null) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception(l10n?.itemNotFound ?? 'Item tidak ditemukan'),
        customMessage:
            l10n?.restockItemNotFoundInInventory(suggestion.name) ??
            'Item ${suggestion.name} tidak ditemukan di inventori',
      );
      return;
    }

    final supplier = suggestion.supplierId == null
        ? null
        : _suppliersById[suggestion.supplierId];
    final input = await RestockDialog.show(
      context,
      items: [item],
      supplierName:
          supplier?.name ?? (l10n?.generalSupplierLabel ?? 'supplier umum'),
      initialItem: item,
      initialQuantity: suggestion.suggestedQuantity,
    );
    if (input == null || !mounted) return;

    try {
      final result = await _restockService.restock(
        item: input.item,
        supplier: supplier,
        quantity: input.quantity,
        unitCost: input.unitCost,
        recordExpense: input.recordExpense,
        note: input.note,
      );
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      final expenseSuffix = result.expense != null
          ? (l10n?.supplierRestockExpenseSuffix(
                  CurrencyUtils.formatRupiah(result.expense!.amount),
                ) ??
                ', pengeluaran ${CurrencyUtils.formatRupiah(result.expense!.amount)} dicatat')
          : '';
      ErrorHandler.showSuccessSnackBar(
        context,
        l10n?.supplierRestockAdded(
              result.item.name,
              _quantity(input.quantity),
              result.item.unit,
              expenseSuffix,
            ) ??
            '${result.item.name} bertambah ${_quantity(input.quantity)} '
                '${result.item.unit}$expenseSuffix.',
      );
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            l10n?.restockPurchaseRecordFailed ??
            'Gagal mencatat pembelian stok',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final totalCost = _suggestions.fold<double>(
      0,
      (sum, suggestion) => sum + suggestion.estimatedCost,
    );

    return Scaffold(
      appBar: PageHeader(
        title: l10n.restockSuggestionsTitle,
        subtitle: l10n.restockSuggestionsSubtitle,
        actions: [
          IconButton(
            tooltip: l10n.shiftReloadTooltip,
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _suggestions.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        SizedBox(height: 24),
                        _emptyState(context, l10n),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 960),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Card(
                                  margin: EdgeInsets.zero,
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _summary(
                                            context,
                                            '${_suggestions.length}',
                                            l10n.restockItemsToBuy,
                                            context.appColors.accent,
                                          ),
                                        ),
                                        Expanded(
                                          child: _summary(
                                            context,
                                            CurrencyUtils.formatRupiah(
                                              totalCost,
                                            ),
                                            l10n.restockEstimatedSpend,
                                            theme.colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ..._suggestions.map(
                                  (suggestion) => Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: _SuggestionCard(
                                      suggestion: suggestion,
                                      quantityText: _quantity,
                                      onBuy: () => _buy(suggestion),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: SizedBox(
                                    height: 40,
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const InventoryScreen(),
                                            ),
                                          ),
                                      icon: const Icon(
                                        Icons.inventory_2_outlined,
                                        size: 18,
                                      ),
                                      label: Text(l10n.restockOpenInventory),
                                    ),
                                  ),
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

  Widget _emptyState(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_2_outlined, size: 56, color: muted),
              const SizedBox(height: 12),
              Text(
                l10n.restockSuggestionsEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.restockSuggestionsEmptyHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const InventoryScreen()),
                  ),
                  icon: const Icon(Icons.inventory_2_outlined, size: 18),
                  label: Text(l10n.restockOpenInventory),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
              fontFeatures: _tabularFigures,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final RestockSuggestion suggestion;
  final String Function(double) quantityText;
  final VoidCallback onBuy;

  const _SuggestionCard({
    required this.suggestion,
    required this.quantityText,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final warning = context.appColors.warning;
    final coverage = suggestion.coverage;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    suggestion.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${quantityText(suggestion.suggestedQuantity)} '
                  '${suggestion.unit}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: warning,
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n?.restockUsageSummary(
                    quantityText(suggestion.used),
                    suggestion.unit,
                    quantityText(suggestion.currentStock),
                  ) ??
                  'Terpakai 30 hari: ${quantityText(suggestion.used)} '
                      '${suggestion.unit} · Stok: '
                      '${quantityText(suggestion.currentStock)} '
                      '${suggestion.unit}',
              style: TextStyle(
                fontSize: 13,
                color: muted,
                fontFeatures: _tabularFigures,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: coverage,
                minHeight: 6,
                backgroundColor: theme.dividerColor.withValues(alpha: 0.4),
                valueColor: AlwaysStoppedAnimation<Color>(
                  coverage < 0.25 ? warning : context.appColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)?.restockEstimatedCost ??
                        'Perkiraan biaya',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ),
                Text(
                  CurrencyUtils.formatRupiah(suggestion.estimatedCost),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 40,
                child: OutlinedButton.icon(
                  key: Key('restock-buy-${suggestion.inventoryItemId}'),
                  onPressed: onBuy,
                  icon: const Icon(Icons.add_box_outlined, size: 16),
                  label: Text(
                    AppLocalizations.of(context)?.restockRecordPurchase ??
                        'Catat Pembelian',
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
