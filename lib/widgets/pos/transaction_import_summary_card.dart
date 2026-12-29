import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';
import '../../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Ringkasan transaksi yang akan diimpor dalam satu strip horizontal.
class TransactionImportSummaryCard extends StatelessWidget {
  final List<PosTransaction> transactions;

  const TransactionImportSummaryCard({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final totalItems = transactions.fold(0, (sum, t) => sum + t.items.length);
    final totalValue = transactions.fold(0.0, (sum, t) => sum + t.total);

    return Card(
      key: const Key('import-summary-card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.summaryTitle ?? 'Ringkasan',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                _stat(
                  context,
                  l10n?.transactionsLabel ?? 'Transaksi',
                  '${transactions.length}',
                  muted,
                ),
                _stat(
                  context,
                  l10n?.totalItems ?? 'Total Item',
                  '$totalItems',
                  muted,
                ),
                _stat(
                  context,
                  l10n?.totalValue ?? 'Total Nilai',
                  CurrencyUtils.formatRupiah(totalValue),
                  context.appColors.accent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    String label,
    String value,
    Color labelColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: labelColor),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }
}
