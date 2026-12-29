import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

class TransactionItemEditor extends StatelessWidget {
  final PosTransactionItem item;
  final int itemIndex;
  final Function(int itemIndex, PosTransactionItem item) onEditQuantity;
  final Function(int itemIndex, PosTransactionItem item) onSelectProduct;
  final Function(int itemIndex) onRemoveItem;

  const TransactionItemEditor({
    super.key,
    required this.item,
    required this.itemIndex,
    required this.onEditQuantity,
    required this.onSelectProduct,
    required this.onRemoveItem,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final unitPrice = CurrencyUtils.formatRupiah(item.unitPrice);
    final totalPrice = CurrencyUtils.formatRupiah(item.totalItemPrice);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        title: Text(
          item.productName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.productIdLabel(item.productId) ?? 'ID Produk: ${item.productId}',
              style: TextStyle(fontSize: 13, color: muted),
            ),
            if (item.variantName != null && item.variantName!.isNotEmpty)
              Text(
                l10n?.variantFieldLabel(item.variantName!) ??
                    'Varian: ${item.variantName}',
                style: TextStyle(fontSize: 13, color: muted),
              ),
            if (item.addOnNames.isNotEmpty)
              Text(
                l10n?.addOnsFieldLabel(item.addOnNames.join(', ')) ??
                    'Tambahan: ${item.addOnNames.join(', ')}',
                style: TextStyle(fontSize: 13, color: muted),
              ),
            Text(
              l10n?.quantityPriceSummary(
                    item.quantity.toString(),
                    unitPrice,
                    totalPrice,
                  ) ??
                  'Jml: ${item.quantity} × $unitPrice = $totalPrice',
              style: const TextStyle(
                fontSize: 13,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: Key('transaction-item-edit-$itemIndex'),
              icon: Icon(AppIcons.edit),
              onPressed: () => onEditQuantity(itemIndex, item),
              tooltip: l10n?.editQuantityTooltip ?? 'Ubah jumlah',
            ),
            IconButton(
              key: Key('transaction-item-change-$itemIndex'),
              icon: Icon(AppIcons.swap, color: context.appColors.info),
              onPressed: () => onSelectProduct(itemIndex, item),
              tooltip: l10n?.changeProductTooltip ?? 'Ganti produk',
            ),
            IconButton(
              key: Key('transaction-item-remove-$itemIndex'),
              icon: Icon(AppIcons.delete, color: context.appColors.danger),
              onPressed: () => onRemoveItem(itemIndex),
              tooltip: l10n?.deleteItem ?? 'Hapus Item',
            ),
          ],
        ),
      ),
    );
  }
}
