import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/inventory_transaction.dart';
import '../../providers/inventory_provider.dart';
import '../../utils/currency_utils.dart';
import '../../utils/transaction_history_utils.dart';
import 'transaction_type_badge.dart';

void showTransactionDetailDialog(
  BuildContext context,
  TransactionHistoryEntry entry,
) {
  showDialog<void>(
    context: context,
    builder: (context) => TransactionDetailDialog(entry: entry),
  );
}

/// Full audit detail for one grouped stock movement.
class TransactionDetailDialog extends StatelessWidget {
  final TransactionHistoryEntry entry;

  const TransactionDetailDialog({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Consumer<InventoryProvider>(
            builder: (context, inventoryProvider, _) {
              final l10n = AppLocalizations.of(context);
              final relatedProduct = _resolveProductName(
                inventoryProvider,
                l10n,
              );

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TypeIcon(type: entry.type),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.detailDialogTitle ?? 'Detail Transaksi',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TransactionTypeBadge(
                              type: entry.type,
                              label: transactionTypeLabel(entry.type, l10n),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: l10n?.closeAction ?? 'Tutup',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _DetailRow(
                    label: l10n?.transactionIdColumn ?? 'ID Transaksi',
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            entry.referenceId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip:
                              l10n?.copyTransactionId ?? 'Salin ID transaksi',
                          icon: const Icon(Icons.copy, size: 16),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _copyReference(context),
                        ),
                      ],
                    ),
                  ),
                  _DetailRow(
                    label: l10n?.timeColumn ?? 'Waktu',
                    child: Text(
                      formatTransactionTimestamp(entry.timestamp),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _DetailRow(
                    label: l10n?.itemCountLabel ?? 'Jumlah Item',
                    child: Text(
                      l10n?.inventoryItemsCount(entry.itemCount.toString()) ??
                          '${entry.itemCount} item inventory',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (relatedProduct != null) ...[
                    const SizedBox(height: 8),
                    _Panel(
                      icon: Icons.shopping_cart_outlined,
                      title: l10n?.relatedProducts ?? 'Produk Terkait',
                      color: isDark
                          ? const Color(0xFF1D3330)
                          : const Color(0xFFEFF6FF),
                      borderColor: isDark
                          ? const Color(0xFF1E40AF)
                          : const Color(0xFFBFDBFE),
                      titleColor: isDark
                          ? const Color(0xFFBFDBFE)
                          : const Color(0xFF1D4ED8),
                      child: Text(
                        relatedProduct,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _Panel(
                    icon: Icons.inventory_2_outlined,
                    title:
                        l10n?.inventoryItemsUsed ??
                        'Item Inventory yang Digunakan',
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: isDark ? 0.35 : 0.5,
                    ),
                    borderColor: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                    titleColor: theme.colorScheme.onSurfaceVariant,
                    child: Column(
                      children: [
                        for (final transaction in entry.transactions)
                          _TransactionItemRow(
                            transaction: transaction,
                            inventoryProvider: inventoryProvider,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n?.closeAction ?? 'Tutup'),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String? _resolveProductName(
    InventoryProvider provider,
    AppLocalizations? l10n,
  ) {
    if (entry.productName != null) return entry.productName;
    if (entry.productId == null) return null;
    try {
      return provider.products
          .firstWhere((product) => product.id == entry.productId)
          .name;
    } catch (_) {
      return l10n?.relatedProduct ?? 'Produk terkait';
    }
  }

  Future<void> _copyReference(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: entry.referenceId));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)?.transactionIdCopied ??
              'ID transaksi disalin',
        ),
      ),
    );
  }
}

class _TypeIcon extends StatelessWidget {
  final TransactionType type;

  const _TypeIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = TransactionTypeColors.of(type, isDark: isDark);
    final icon = switch (type) {
      TransactionType.addition => Icons.add,
      TransactionType.deduction => Icons.remove,
      TransactionType.transfer => Icons.swap_horiz,
    };

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Icon(icon, color: colors.foreground, size: 22),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _DetailRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final Color borderColor;
  final Color titleColor;
  final Widget child;

  const _Panel({
    required this.icon,
    required this.title,
    required this.color,
    required this.borderColor,
    required this.titleColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: titleColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _TransactionItemRow extends StatelessWidget {
  final InventoryTransaction transaction;
  final InventoryProvider inventoryProvider;

  const _TransactionItemRow({
    required this.transaction,
    required this.inventoryProvider,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = TransactionTypeColors.of(transaction.type, isDark: isDark);
    final inventoryItem = inventoryProvider.getInventoryItemById(
      transaction.inventoryItemId,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            transaction.type == TransactionType.deduction
                ? Icons.remove_circle_outline
                : Icons.add_circle_outline,
            size: 17,
            color: colors.foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.itemName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (inventoryItem != null)
                  Text(
                    AppLocalizations.of(context)?.currentQuantity(
                          CurrencyUtils.formatQuantity(
                            inventoryItem.quantity,
                          ),
                          inventoryItem.unit,
                        ) ??
                        'Saat ini: '
                        '${CurrencyUtils.formatQuantity(inventoryItem.quantity)} '
                        '${inventoryItem.unit}',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            formatSignedQuantity(
              transaction.type,
              transaction.quantity,
              transaction.unit,
            ),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: colors.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
