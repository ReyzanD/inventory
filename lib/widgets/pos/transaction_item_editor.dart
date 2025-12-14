import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';

class TransactionItemEditor extends StatelessWidget {
  final PosTransactionItem item;
  final int itemIndex;
  final Function(int itemIndex, PosTransactionItem item) onEditQuantity;
  final Function(int itemIndex, PosTransactionItem item) onSelectProduct;
  final Function(int itemIndex) onRemoveItem;

  const TransactionItemEditor({
    Key? key,
    required this.item,
    required this.itemIndex,
    required this.onEditQuantity,
    required this.onSelectProduct,
    required this.onRemoveItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.grey[100],
      child: ListTile(
        title: Text(
          item.productName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Product ID: ${item.productId}'),
            Text(
              'Qty: ${item.quantity} × ${CurrencyUtils.formatRupiah(item.unitPrice)} = ${CurrencyUtils.formatRupiah(item.totalItemPrice)}',
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(AppIcons.edit),
              onPressed: () => onEditQuantity(itemIndex, item),
              tooltip: 'Edit Quantity',
            ),
            IconButton(
              icon: Icon(
                AppIcons.swap,
                color: Colors.blue,
              ),
              onPressed: () => onSelectProduct(itemIndex, item),
              tooltip: 'Change Product',
            ),
            IconButton(
              icon: Icon(
                AppIcons.delete,
                color: Colors.red,
              ),
              onPressed: () => onRemoveItem(itemIndex),
              tooltip: 'Remove Item',
            ),
          ],
        ),
      ),
    );
  }
}

