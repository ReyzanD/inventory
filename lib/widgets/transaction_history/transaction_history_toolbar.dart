import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_transaction.dart';
import '../../themes/app_theme.dart';
import '../../utils/transaction_history_utils.dart';

/// Compact single-row search/filter toolbar for the stock history screen.
///
/// Mirrors the inventory toolbar: one 48 px row with a flexible search field,
/// a type dropdown, a date-range picker, and a reset action. On narrow windows
/// it falls back to two rows without hiding any control.
class TransactionHistoryToolbar extends StatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final TransactionType? selectedType;
  final ValueChanged<TransactionType?> onTypeChanged;
  final DateTimeRange? dateRange;
  final ValueChanged<DateTimeRange?> onDateRangeChanged;

  const TransactionHistoryToolbar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.selectedType,
    required this.onTypeChanged,
    required this.dateRange,
    required this.onDateRangeChanged,
  });

  @override
  State<TransactionHistoryToolbar> createState() =>
      _TransactionHistoryToolbarState();
}

class _TransactionHistoryToolbarState extends State<TransactionHistoryToolbar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant TransactionHistoryToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery &&
        widget.searchQuery != _searchController.text) {
      _searchController.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      widget.searchQuery.isNotEmpty ||
      widget.selectedType != null ||
      widget.dateRange != null;

  void _resetFilters() {
    _searchController.clear();
    widget.onSearchChanged('');
    widget.onTypeChanged(null);
    widget.onDateRangeChanged(null);
  }

  Future<void> _pickDateRange() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: widget.dateRange,
      helpText: l10n?.pickDateRange ?? 'Pilih Rentang Tanggal',
      cancelText: l10n?.cancel ?? 'Batal',
      confirmText: l10n?.applyFilter ?? 'Terapkan',
      saveText: l10n?.save ?? 'Simpan',
      fieldStartLabelText: l10n?.startDate ?? 'Tanggal Mulai',
      fieldEndLabelText: l10n?.endDate ?? 'Tanggal Akhir',
    );
    if (picked != null) {
      widget.onDateRangeChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.grey.shade300;
    final surfaceColor = isDark ? const Color(0xFF1A2E2B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSingleRow = constraints.maxWidth >= 860;
          if (isSingleRow) {
            return SizedBox(
              key: const Key('transaction-history-toolbar'),
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 280),
                      child: _buildSearchField(
                        isDark: isDark,
                        surfaceColor: surfaceColor,
                        borderColor: borderColor,
                        textColor: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildTypeFilter(
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    textColor: textColor,
                  ),
                  const SizedBox(width: 8),
                  _buildDateFilter(
                    isDark: isDark,
                    surfaceColor: surfaceColor,
                    borderColor: borderColor,
                    textColor: textColor,
                  ),
                  if (_hasFilters) ...[
                    const SizedBox(width: 4),
                    TextButton.icon(
                      key: const Key('transaction-reset-filters'),
                      onPressed: _resetFilters,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: Text(l10n?.reset ?? 'Reset'),
                      style: TextButton.styleFrom(
                        foregroundColor: textColor,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          return Column(
            key: const Key('transaction-history-toolbar'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 44,
                child: _buildSearchField(
                  isDark: isDark,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  textColor: textColor,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildTypeFilter(
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              textColor: textColor,
                            ),
                            const SizedBox(width: 8),
                            _buildDateFilter(
                              isDark: isDark,
                              surfaceColor: surfaceColor,
                              borderColor: borderColor,
                              textColor: textColor,
                            ),
                            if (_hasFilters) ...[
                              const SizedBox(width: 4),
                              TextButton.icon(
                                key: const Key('transaction-reset-filters'),
                                onPressed: _resetFilters,
                                icon: const Icon(Icons.refresh, size: 16),
                                label: Text(l10n?.reset ?? 'Reset'),
                                style: TextButton.styleFrom(
                                  foregroundColor: textColor,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchField({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textColor,
  }) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: TextField(
        key: const Key('transaction-search-input'),
        controller: _searchController,
        onChanged: widget.onSearchChanged,
        style: TextStyle(fontSize: 13.5, color: textColor),
        decoration: InputDecoration(
          hintText:
              l10n?.txnSearchHint ??
              'Cari ID transaksi, nama bahan, atau produk...',
          hintStyle: TextStyle(
            fontSize: 13.5,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 18,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    size: 16,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                  tooltip: l10n?.clearSearch ?? 'Hapus pencarian',
                  onPressed: () {
                    _searchController.clear();
                    widget.onSearchChanged('');
                    setState(() {});
                  },
                )
              : null,
          isDense: true,
          filled: true,
          fillColor: surfaceColor,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: InventoryTheme.primaryGreen,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeFilter({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textColor,
  }) {
    final l10n = AppLocalizations.of(context);
    final selected = widget.selectedType;
    final label = selected == null
        ? (l10n?.allTypes ?? 'Semua Tipe')
        : transactionTypeFilterLabel(selected, l10n);

    return PopupMenuButton<String>(
      tooltip: l10n?.typeFilterTooltip ?? 'Filter tipe transaksi',
      color: isDark ? const Color(0xFF233B38) : Colors.white,
      onSelected: (value) {
        widget.onTypeChanged(
          value == 'all' ? null : TransactionType.values.byName(value),
        );
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'all',
          child: Text(l10n?.allTypes ?? 'Semua Tipe'),
        ),
        for (final type in TransactionType.values)
          PopupMenuItem<String>(
            value: type.name,
            child: Text(transactionTypeFilterLabel(type, l10n)),
          ),
      ],
      child: _chipShell(
        keyName: 'transaction-type-filter',
        isDark: isDark,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        textColor: textColor,
        isActive: selected != null,
        width: 196,
        child: Row(
          children: [
            Icon(
              Icons.filter_list,
              size: 16,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateFilter({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textColor,
  }) {
    final l10n = AppLocalizations.of(context);
    final range = widget.dateRange;
    final label = range == null
        ? (l10n?.dateRange ?? 'Rentang Tanggal')
        : '${_formatDate(range.start)} - ${_formatDate(range.end)}';

    return InkWell(
      key: const Key('transaction-date-filter'),
      onTap: _pickDateRange,
      borderRadius: BorderRadius.circular(10),
      child: _chipShell(
        isDark: isDark,
        surfaceColor: surfaceColor,
        borderColor: borderColor,
        textColor: textColor,
        isActive: range != null,
        width: 190,
        child: Row(
          children: [
            Icon(
              Icons.calendar_month,
              size: 16,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (range != null)
              IconButton(
                key: const Key('transaction-date-clear'),
                icon: const Icon(Icons.close, size: 14),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                tooltip: l10n?.clearDateRange ?? 'Hapus rentang tanggal',
                onPressed: () => widget.onDateRangeChanged(null),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chipShell({
    required bool isDark,
    required Color surfaceColor,
    required Color borderColor,
    required Color textColor,
    required bool isActive,
    required double width,
    String? keyName,
    required Widget child,
  }) {
    final activeBorder = const Color(0xFF10B981);
    final activeBackground = isDark
        ? const Color(0x2E10B981)
        : const Color(0xFFECFDF5);

    return Container(
      key: keyName == null ? null : Key(keyName),
      width: width,
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? activeBackground : surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isActive ? activeBorder : borderColor),
      ),
      child: child,
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
