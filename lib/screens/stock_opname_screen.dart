import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../utils/provider_extensions.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

/// Hitung stok fisik semua bahan sekaligus lalu sesuaikan selisihnya.
///
/// Hanya bahan yang kolom stok fisiknya diisi yang diproses. Kolom kosong
/// berarti bahan tidak ikut dihitung, bukan berarti stoknya nol.
class StockOpnameScreen extends StatefulWidget {
  const StockOpnameScreen({super.key});

  @override
  State<StockOpnameScreen> createState() => _StockOpnameScreenState();
}

class _StockOpnameScreenState extends State<StockOpnameScreen> {
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  final Map<String, TextEditingController> _countControllers = {};
  bool _isSaving = false;
  bool _didRequestLoad = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _didRequestLoad) return;
      _didRequestLoad = true;
      context.inventoryProvider.loadInventoryItems(forceRefresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    for (final controller in _countControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String itemId) {
    return _countControllers.putIfAbsent(itemId, TextEditingController.new);
  }

  double? _parseQuantity(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null || value < 0) return null;
    return value;
  }

  Map<String, double> _collectCounts(List<InventoryItem> items) {
    final counts = <String, double>{};
    for (final item in items) {
      final controller = _countControllers[item.id];
      if (controller == null || controller.text.trim().isEmpty) continue;
      final value = _parseQuantity(controller.text);
      if (value != null) counts[item.id] = value;
    }
    return counts;
  }

  Future<void> _save(
    Map<String, double> counts,
    List<InventoryItem> changed,
    double differenceValue,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final note = _noteController.text.trim();
    final noteLine = note.isEmpty
        ? ''
        : '\n\n${l10n.stockOpnameConfirmNote(note)}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.stockOpnameConfirmTitle),
        content: Text(
          '${l10n.stockOpnameConfirmBody(changed.length, CurrencyUtils.formatRupiah(differenceValue))}'
          '$noteLine\n\n${l10n.stockOpnameConfirmHistory}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('stock-opname-confirm-save'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      final adjusted = await context.read<InventoryProvider>().applyStockOpname(
        counts,
        note: note,
      );
      if (!mounted) return;

      for (final controller in _countControllers.values) {
        controller.clear();
      }
      _noteController.clear();
      setState(() {});
      ErrorHandler.showSuccessSnackBar(
        context,
        adjusted == 0
            ? l10n.stockOpnameSavedNoDifference
            : l10n.stockOpnameSaved(adjusted),
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.stockOpnameSaveFailed,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watchInventoryProvider();
    final items = provider.inventoryItems;
    final counts = _collectCounts(items);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = items.where((item) {
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    final changed = items.where((item) {
      final counted = counts[item.id];
      return counted != null && (counted - item.quantity).abs() > 0.0000001;
    }).toList();
    final differenceValue = changed.fold<double>(
      0,
      (sum, item) =>
          sum + (counts[item.id]! - item.quantity) * item.costPerUnit,
    );
    final hasInvalidInput = _countControllers.values.any((controller) {
      final raw = controller.text.trim();
      return raw.isNotEmpty && _parseQuantity(raw) == null;
    });

    return Scaffold(
      appBar: PageHeader(
        title: 'Stock Opname',
        subtitle: l10n.stockOpnameSubtitle,
        actions: [
          FilledButton.icon(
            key: const Key('stock-opname-save-button'),
            onPressed: _isSaving || changed.isEmpty || hasInvalidInput
                ? null
                : () => _save(counts, changed, differenceValue),
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined, size: 18),
            label: Text(l10n.save),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('stock-opname-search-field'),
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.stockOpnameSearchLabel,
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SummaryCard(
                      counted: counts.length,
                      total: items.length,
                      changed: changed.length,
                      differenceValue: differenceValue,
                      hasInvalidInput: hasInvalidInput,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('stock-opname-note'),
                      controller: _noteController,
                      decoration: InputDecoration(
                        labelText: l10n.stockOpnameNoteLabel,
                        hintText: l10n.stockOpnameNoteHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildList(provider, items, filtered)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    InventoryProvider provider,
    List<InventoryItem> items,
    List<InventoryItem> filtered,
  ) {
    if (provider.isLoadingInventory && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.inventory_2_outlined,
        title: l10n.stockOpnameEmptyTitle,
        subtitle: l10n.stockOpnameEmptySubtitle,
      );
    }
    if (filtered.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off,
        title: l10n.stockOpnameNoResultsTitle,
        subtitle: l10n.stockOpnameNoResultsSubtitle,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return _StockOpnameRow(
          item: item,
          controller: _controllerFor(item.id),
          parseQuantity: _parseQuantity,
          onChanged: () => setState(() {}),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int counted;
  final int total;
  final int changed;
  final double differenceValue;
  final bool hasInvalidInput;

  const _SummaryCard({
    required this.counted,
    required this.total,
    required this.changed,
    required this.differenceValue,
    required this.hasInvalidInput,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 28,
            runSpacing: 10,
            children: [
              _SummaryMetric(
                label: l10n.stockOpnameCountedLabel,
                value: l10n.stockOpnameCountedValue(counted, total),
              ),
              _SummaryMetric(
                label: l10n.stockOpnameChangedLabel,
                value: l10n.stockOpnameChangedValue(changed),
              ),
              _SummaryMetric(
                label: l10n.stockOpnameDifferenceValueLabel,
                value: CurrencyUtils.formatRupiah(differenceValue),
              ),
            ],
          ),
          if (hasInvalidInput) ...[
            const SizedBox(height: 10),
            Text(
              l10n.stockOpnameInvalidInput,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StockOpnameRow extends StatelessWidget {
  final InventoryItem item;
  final TextEditingController controller;
  final double? Function(String) parseQuantity;
  final VoidCallback onChanged;

  const _StockOpnameRow({
    required this.item,
    required this.controller,
    required this.parseQuantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final raw = controller.text.trim();
    final counted = parseQuantity(raw);
    final hasError = raw.isNotEmpty && counted == null;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${l10n.stockOpnameSystemStock(CurrencyUtils.formatQuantity(item.quantity), item.unit)}'
          '${item.category.isEmpty ? '' : ' · ${item.category}'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    final field = TextField(
      key: Key('stock-opname-count-${item.id}'),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: l10n.stockOpnamePhysicalStock,
        suffixText: item.unit,
        isDense: true,
        border: const OutlineInputBorder(),
        errorText: hasError ? l10n.stockOpnameInvalidNumber : null,
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            final difference = _DifferenceLabel(
              difference: counted == null ? null : counted - item.quantity,
              unit: item.unit,
            );
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  const SizedBox(height: 10),
                  field,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: difference),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 16),
                SizedBox(width: 170, child: field),
                const SizedBox(width: 16),
                SizedBox(
                  width: 140,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: difference,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DifferenceLabel extends StatelessWidget {
  final double? difference;
  final String unit;

  const _DifferenceLabel({required this.difference, required this.unit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final value = difference;
    if (value == null) {
      return Text(
        l10n.stockOpnameNotCounted,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    if (value.abs() < 0.0000001) {
      return Text(
        l10n.stockOpnameMatches,
        style: theme.textTheme.bodySmall?.copyWith(
          color: context.appColors.success,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    final positive = value > 0;
    return Text(
      '${positive ? '+' : ''}${CurrencyUtils.formatQuantity(value)} $unit',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: positive
            ? context.appColors.success
            : context.appColors.danger,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
