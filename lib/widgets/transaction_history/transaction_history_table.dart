import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/transaction_history_utils.dart';
import 'transaction_type_badge.dart';

/// Desktop stock-history table: one audit event per row, with the affected
/// item, signed quantity, local timestamp, short reference, and row actions.
class TransactionHistoryTable extends StatelessWidget {
  final List<TransactionHistoryEntry> entries;
  final Set<String> selectedReferences;
  final void Function(TransactionHistoryEntry entry, bool selected)
  onToggleSelection;
  final ValueChanged<bool> onToggleAll;
  final ValueChanged<TransactionHistoryEntry> onDetail;
  final ValueChanged<TransactionHistoryEntry> onCopy;

  static const double _minTableWidth = 956;

  const TransactionHistoryTable({
    super.key,
    required this.entries,
    required this.selectedReferences,
    required this.onToggleSelection,
    required this.onToggleAll,
    required this.onDetail,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.grey.shade200;
    final surfaceColor = isDark ? const Color(0xFF152725) : Colors.white;
    final headerBg = isDark ? const Color(0xFF1D3330) : const Color(0xFFF8FAFC);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        key: const Key('transaction-history-table'),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = constraints.maxWidth < _minTableWidth
                ? _minTableWidth
                : constraints.maxWidth;
            final content = SizedBox(
              width: tableWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  _buildHeaderRow(
                    context: context,
                    headerBg: headerBg,
                    borderColor: borderColor,
                    isDark: isDark,
                  ),
                  Expanded(
                    child: ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, thickness: 1, color: borderColor),
                      itemBuilder: (context, index) => _buildDataRow(
                        context,
                        entries[index],
                        isDark: isDark,
                        borderColor: borderColor,
                      ),
                    ),
                  ),
                ],
              ),
            );

            if (constraints.maxWidth < _minTableWidth) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: content,
              );
            }
            return content;
          },
        ),
      ),
    );
  }

  Widget _buildHeaderRow({
    required BuildContext context,
    required Color headerBg,
    required Color borderColor,
    required bool isDark,
  }) {
    final l10n = AppLocalizations.of(context);
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: isDark ? Colors.white70 : Colors.grey[700],
    );

    final allSelected =
        entries.isNotEmpty && selectedReferences.length == entries.length;
    final someSelected = selectedReferences.isNotEmpty && !allSelected;

    return Container(
      height: 44,
      color: headerBg,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Checkbox(
              key: const Key('transaction-select-all'),
              value: allSelected ? true : (someSelected ? null : false),
              tristate: true,
              onChanged: (_) => onToggleAll(!allSelected),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          SizedBox(
            width: 176,
            child: Text(l10n?.timeColumn ?? 'Waktu', style: style),
          ),
          SizedBox(
            width: 136,
            child: Text(l10n?.typeColumn ?? 'Tipe', style: style),
          ),
          Expanded(
            child: Text(l10n?.itemDetailColumn ?? 'Detail Item', style: style),
          ),
          SizedBox(
            width: 168,
            child: Text(
              l10n?.transactionIdColumn ?? 'ID Transaksi',
              style: style,
            ),
          ),
          SizedBox(
            width: 112,
            child: Text(
              l10n?.actionsColumn ?? 'Aksi',
              style: style,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(
    BuildContext context,
    TransactionHistoryEntry entry, {
    required bool isDark,
    required Color borderColor,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isSelected = selectedReferences.contains(entry.referenceId);
    final rowColor = isSelected
        ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.06)
        : Colors.transparent;
    final primaryText = isDark ? Colors.white : Colors.black87;
    final secondaryText = theme.colorScheme.onSurfaceVariant;

    String? secondaryLabel;
    if (entry.additionalItemsLabel != null) {
      secondaryLabel = entry.additionalItemsLabel;
    } else if (entry.productName != null) {
      secondaryLabel =
          l10n?.productLabel(entry.productName!) ??
          'Produk: ${entry.productName}';
    } else if (entry.productId != null) {
      secondaryLabel = l10n?.relatedProduct ?? 'Produk terkait';
    }

    return Material(
      color: rowColor,
      child: InkWell(
        key: Key('transaction-row-${entry.referenceId}'),
        onTap: () => onDetail(entry),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Checkbox(
                  key: Key('transaction-select-${entry.referenceId}'),
                  value: isSelected,
                  onChanged: (value) =>
                      onToggleSelection(entry, value ?? false),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              SizedBox(
                width: 176,
                child: Text(
                  formatTransactionTimestamp(entry.timestamp),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: primaryText,
                  ),
                ),
              ),
              SizedBox(
                width: 136,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TransactionTypeBadge(
                    type: entry.type,
                    label: transactionTypeLabel(entry.type, l10n),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.detailLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                    ),
                    if (secondaryLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        secondaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: secondaryText),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(
                width: 168,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.shortReference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: secondaryText,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key('transaction-copy-${entry.referenceId}'),
                      onPressed: () => onCopy(entry),
                      tooltip:
                          l10n?.copyTransactionId ?? 'Salin ID transaksi',
                      icon: const Icon(Icons.copy, size: 15),
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      padding: EdgeInsets.zero,
                      color: secondaryText,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 112,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    key: Key('transaction-detail-${entry.referenceId}'),
                    onPressed: () => onDetail(entry),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n?.detailAction ?? 'Detail',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Icon(Icons.chevron_right, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
