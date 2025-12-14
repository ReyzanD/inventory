import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';

class TransactionImportSummaryCard extends StatelessWidget {
  final List<PosTransaction> transactions;

  const TransactionImportSummaryCard({
    Key? key,
    required this.transactions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final totalItems = transactions.fold(
      0,
      (sum, t) => sum + t.items.length,
    );
    final totalValue = transactions.fold(
      0.0,
      (sum, t) => sum + t.total,
    );

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Transactions: ${transactions.length}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Total Items: $totalItems',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              'Total Value: ${CurrencyUtils.formatRupiah(totalValue)}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

