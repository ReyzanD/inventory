import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../themes/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../utils/unit_format.dart' as unit_format;
import '../utils/provider_extensions.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/shell/shell_models.dart';

/// Tabular figures keep quantities and values aligned between rows.
const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

/// Column widths shared by the header row and the counting rows.
const double _systemCol = 104;
const double _physicalCol = 212;
const double _deltaCol = 92;
const double _statusCol = 118;
const double _colGap = 12;
const double _rowPadH = 20;

/// Below this width the rows switch to a stacked layout.
const double _compactBreakpoint = 820;

/// Compact unit label so system stock, physical stock, and the delta all use
/// the same short form (`kg`, `L`, `pcs`).
String _unitLabel(String raw) => unit_format.formatUnitLabel(raw);

/// Quantity without the trailing `.00` padding: `3.00` → `3`, `2.50` → `2.5`.
String _formatQty(double value) {
  final raw = CurrencyUtils.formatQuantity(value);
  if (!raw.contains('.')) return raw;
  return raw.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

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

    final counted = counts.length;
    final changed = items.where((item) {
      final countedValue = counts[item.id];
      return countedValue != null &&
          (countedValue - item.quantity).abs() > 0.0000001;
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

    final disabledReason = hasInvalidInput
        ? l10n.stockOpnameInvalidInput
        : counted == 0
        ? l10n.stockOpnameSaveNoCountTooltip
        : changed.isEmpty
        ? l10n.stockOpnameSaveNoDifferenceTooltip
        : null;
    final canSave = disabledReason == null && !_isSaving;

    Widget saveButton = FilledButton.icon(
      key: const Key('stock-opname-save-button'),
      onPressed: canSave ? () => _save(counts, changed, differenceValue) : null,
      icon: _isSaving
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.save_outlined, size: 18),
      label: Text(l10n.stockOpnameSaveCount(counted)),
    );
    if (disabledReason != null) {
      saveButton = Tooltip(message: disabledReason, child: saveButton);
    }

    return Scaffold(
      appBar: PageHeader(
        title: l10n.stockOpnameLabel,
        subtitle: l10n.stockOpnameSubtitle,
        actions: [
          if (counted == 0 && !hasInvalidInput)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Row(
                key: const Key('stock-opname-save-hint'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: context.appColors.muted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.stockOpnameSaveNoCountTooltip,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.appColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          saveButton,
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < _compactBreakpoint;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildControls(l10n, compact),
                        const SizedBox(height: 12),
                        _SummaryStrip(
                          counted: counted,
                          total: items.length,
                          changed: changed.length,
                          differenceValue: differenceValue,
                        ),
                        if (hasInvalidInput) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 16,
                                color: context.appColors.danger,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  l10n.stockOpnameInvalidInput,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: context.appColors.danger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _buildList(provider, items, filtered, compact),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildControls(AppLocalizations l10n, bool compact) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    const fieldPadding = EdgeInsets.symmetric(horizontal: 12, vertical: 12);

    final search = TextField(
      key: const Key('stock-opname-search-field'),
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: l10n.stockOpnameSearchLabel,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
        prefixIcon: const Icon(Icons.search, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                key: const Key('stock-opname-search-clear'),
                tooltip: l10n.stockOpnameClearSearch,
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close, size: 18),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
        isDense: true,
        contentPadding: fieldPadding,
      ),
    );

    final note = TextField(
      key: const Key('stock-opname-note'),
      controller: _noteController,
      decoration: InputDecoration(
        hintText: l10n.stockOpnameNoteLabel,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
        prefixIcon: const Icon(Icons.sticky_note_2_outlined, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        isDense: true,
        contentPadding: fieldPadding,
      ),
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [search, const SizedBox(height: 10), note],
      );
    }
    return Row(
      children: [
        Expanded(flex: 2, child: search),
        const SizedBox(width: _colGap),
        Expanded(flex: 3, child: note),
      ],
    );
  }

  Widget _buildList(
    InventoryProvider provider,
    List<InventoryItem> items,
    List<InventoryItem> filtered,
    bool compact,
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
    final list = ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = filtered[index];
        return _StockOpnameRow(
          item: item,
          controller: _controllerFor(item.id),
          parseQuantity: _parseQuantity,
          onChanged: () => setState(() {}),
          compact: compact,
        );
      },
    );
    if (compact) return list;
    return Column(
      children: [
        const _ColumnHeader(),
        Expanded(child: list),
      ],
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: context.appColors.muted,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20 + _rowPadH, 0, 20 + _rowPadH, 8),
      child: Row(
        children: [
          Expanded(child: Text(l10n.stockOpnameColumnItem, style: style)),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _systemCol,
            child: Text(l10n.stockOpnameColumnSystem, style: style),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _physicalCol,
            child: Text(l10n.stockOpnameColumnPhysical, style: style),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _deltaCol,
            child: Text(
              l10n.stockOpnameColumnDifference,
              style: style,
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _statusCol,
            child: Text(l10n.stockOpnameColumnStatus, style: style),
          ),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  final int counted;
  final int total;
  final int changed;
  final double differenceValue;

  const _SummaryStrip({
    required this.counted,
    required this.total,
    required this.changed,
    required this.differenceValue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final diffColor = differenceValue > 0
        ? colors.success
        : differenceValue < 0
        ? colors.danger
        : colors.onSurface;
    final divider = Container(width: 1, height: 34, color: colors.border);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: l10n.stockOpnameCountedLabel,
              value: l10n.stockOpnameCountedValue(counted, total),
            ),
          ),
          divider,
          Expanded(
            child: _SummaryMetric(
              label: l10n.stockOpnameChangedLabel,
              value: l10n.stockOpnameChangedValue(changed),
              valueColor: changed > 0 ? colors.warning : null,
            ),
          ),
          divider,
          Expanded(
            child: _SummaryMetric(
              label: l10n.stockOpnameDifferenceValueLabel,
              value: CurrencyUtils.formatRupiah(differenceValue),
              valueColor: diffColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryMetric({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: colors.muted)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: valueColor ?? colors.onSurface,
              fontFeatures: _tabular,
            ),
          ),
        ],
      ),
    );
  }
}

enum _RowStatus { notCounted, match, different }

class _StockOpnameRow extends StatelessWidget {
  final InventoryItem item;
  final TextEditingController controller;
  final double? Function(String) parseQuantity;
  final VoidCallback onChanged;
  final bool compact;

  const _StockOpnameRow({
    required this.item,
    required this.controller,
    required this.parseQuantity,
    required this.onChanged,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final raw = controller.text.trim();
    final counted = parseQuantity(raw);
    final hasError = raw.isNotEmpty && counted == null;
    final unit = _unitLabel(item.unit);
    final systemQty = item.quantity;
    final difference = counted == null ? null : counted - systemQty;
    final matches = difference != null && difference.abs() < 0.0000001;
    final status = counted == null
        ? _RowStatus.notCounted
        : matches
        ? _RowStatus.match
        : _RowStatus.different;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.category.isEmpty ? '—' : item.category,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, color: colors.muted),
        ),
      ],
    );

    final systemValue = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: _formatQty(systemQty),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
              fontFeatures: _tabular,
            ),
          ),
          TextSpan(
            text: ' $unit',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    final input = TextField(
      key: Key('stock-opname-count-${item.id}'),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      onChanged: (_) => onChanged(),
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
        fontFeatures: _tabular,
      ),
      decoration: InputDecoration(
        hintText: l10n.stockOpnamePhysicalStock,
        hintStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: colors.muted,
        ),
        // suffixIcon (not suffixText) stays visible while the field is empty.
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            unit,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 0,
          minHeight: 0,
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        errorText: hasError ? l10n.stockOpnameInvalidNumber : null,
        errorStyle: TextStyle(fontSize: 12, color: colors.danger),
      ),
    );

    final matchButton = TextButton(
      key: Key('stock-opname-match-${item.id}'),
      onPressed: () {
        controller.text = _formatQty(systemQty);
        controller.selection = TextSelection.collapsed(
          offset: controller.text.length,
        );
        onChanged();
      },
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(0, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
      child: Text(
        l10n.stockOpnameMatch,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );

    final delta = _DeltaText(difference: difference, unit: unit);
    final pill = _StatusPill(status: status, l10n: l10n);

    final Widget content;
    if (compact) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: info),
              const SizedBox(width: 10),
              pill,
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stockOpnameColumnSystem,
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                    const SizedBox(height: 2),
                    systemValue,
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.stockOpnameColumnDifference,
                    style: TextStyle(fontSize: 13, color: colors.muted),
                  ),
                  const SizedBox(height: 2),
                  delta,
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: input),
              const SizedBox(width: 6),
              matchButton,
            ],
          ),
        ],
      );
    } else {
      content = Row(
        children: [
          Expanded(child: info),
          const SizedBox(width: _colGap),
          SizedBox(width: _systemCol, child: systemValue),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _physicalCol,
            child: Row(
              children: [
                Expanded(child: input),
                const SizedBox(width: 4),
                matchButton,
              ],
            ),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _deltaCol,
            child: Align(alignment: Alignment.centerRight, child: delta),
          ),
          const SizedBox(width: _colGap),
          SizedBox(
            width: _statusCol,
            child: Align(alignment: Alignment.centerLeft, child: pill),
          ),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: _rowPadH, vertical: 12),
      child: content,
    );
  }
}

class _DeltaText extends StatelessWidget {
  final double? difference;
  final String unit;

  const _DeltaText({required this.difference, required this.unit});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final value = difference;
    if (value == null) {
      return Text(
        '—',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colors.muted,
        ),
      );
    }
    final isZero = value.abs() < 0.0000001;
    final color = isZero
        ? colors.muted
        : value > 0
        ? colors.success
        : colors.danger;
    final sign = isZero ? '' : (value > 0 ? '+' : '−');
    return Text(
      '$sign${_formatQty(value.abs())} $unit',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: _tabular,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final _RowStatus status;
  final AppLocalizations l10n;

  const _StatusPill({required this.status, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (label, background, foreground) = switch (status) {
      _RowStatus.notCounted => (
        l10n.stockOpnameNotCounted,
        colors.disabledSurface,
        colors.disabledForeground,
      ),
      _RowStatus.match => (
        l10n.stockOpnameMatches,
        colors.successSurface,
        colors.success,
      ),
      _RowStatus.different => (
        l10n.stockOpnameDifferent,
        colors.warningSurface,
        colors.warning,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
