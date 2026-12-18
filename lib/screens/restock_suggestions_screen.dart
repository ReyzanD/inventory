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

/// Saran belanja bahan dari resep dan penjualan 30 hari terakhir.
class RestockSuggestionsScreen extends StatefulWidget {
  const RestockSuggestionsScreen({super.key});

  @override
  State<RestockSuggestionsScreen> createState() =>
      _RestockSuggestionsScreenState();
}

class _RestockSuggestionsScreenState extends State<RestockSuggestionsScreen> {
  final LocalDatabaseService _database = LocalDatabaseService();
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
        _suppliersById = {for (final supplier in suppliers) supplier.id: supplier};
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage: 'Gagal menghitung saran restock',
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
    final item = _itemsById[suggestion.inventoryItemId];
    if (item == null) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception('Item tidak ditemukan'),
        customMessage: 'Item ${suggestion.name} tidak ditemukan di inventori',
      );
      return;
    }

    final supplier = suggestion.supplierId == null
        ? null
        : _suppliersById[suggestion.supplierId];
    final input = await RestockDialog.show(
      context,
      items: [item],
      supplierName: supplier?.name ?? 'supplier umum',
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
      ErrorHandler.showSuccessSnackBar(
        context,
        '${result.item.name} bertambah ${_quantity(input.quantity)} '
        '${result.item.unit}'
        '${result.expense != null ? ', pengeluaran ${CurrencyUtils.formatRupiah(result.expense!.amount)} dicatat' : ''}.',
      );
    } catch (error) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage: 'Gagal mencatat pembelian stok',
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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_suggestions.isNotEmpty)
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _summary(
                                context,
                                '${_suggestions.length}',
                                'Bahan perlu dibeli',
                                context.appColors.accent,
                              ),
                            ),
                            Expanded(
                              child: _summary(
                                context,
                                CurrencyUtils.formatRupiah(totalCost),
                                'Perkiraan belanja',
                                theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_suggestions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.restockSuggestionsEmpty,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.restockSuggestionsEmptyHint,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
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
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InventoryScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(l10n.restockOpenInventory),
                  ),
                ],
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
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;
    final warning = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    final coverage = suggestion.coverage;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    suggestion.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${quantityText(suggestion.suggestedQuantity)} '
                  '${suggestion.unit}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Terpakai 30 hari: ${quantityText(suggestion.used)} '
              '${suggestion.unit} · Stok: '
              '${quantityText(suggestion.currentStock)} ${suggestion.unit}',
              style: TextStyle(fontSize: 12, color: muted),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: coverage,
                minHeight: 5,
                backgroundColor: theme.dividerColor.withValues(alpha: 0.4),
                valueColor: AlwaysStoppedAnimation<Color>(
                  coverage < 0.25 ? warning : context.appColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Perkiraan biaya',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),
                Text(
                  CurrencyUtils.formatRupiah(suggestion.estimatedCost),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                key: Key('restock-buy-${suggestion.inventoryItemId}'),
                onPressed: onBuy,
                icon: const Icon(Icons.add_box_outlined, size: 16),
                label: const Text('Catat Pembelian'),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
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
