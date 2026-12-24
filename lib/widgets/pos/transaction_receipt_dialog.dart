import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import 'package:intl/intl.dart';
import 'receipt_actions.dart';
import '../../themes/app_colors.dart';

class TransactionReceiptDialog extends StatelessWidget {
  final PosTransaction transaction;

  const TransactionReceiptDialog({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    final paymentMethodNames = {
      PaymentMethod.cash: 'Tunai',
      PaymentMethod.card: 'Kartu',
      PaymentMethod.transfer: 'Transfer',
      PaymentMethod.eWallet: 'E-Wallet',
      PaymentMethod.other: 'Lain-lain',
    };

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appColors.successSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppIcons.success,
                    color: context.appColors.success,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Transaction Completed',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(transaction.transactionDate),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.appColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            // Transaction number
            Row(
              children: [
                Text(
                  '${l10n.receiptNumberLabel}: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appColors.muted,
                  ),
                ),
                Expanded(
                  child: Text(
                    transaction.receiptNumber,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Items list
            Text(
              'Items:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.appColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: transaction.items.length,
                itemBuilder: (context, index) {
                  final item = transaction.items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${item.quantity}x ${CurrencyUtils.formatRupiah(item.unitPrice)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.appColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyUtils.formatRupiah(item.totalItemPrice),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            // Summary
            _buildSummaryRow(context, 'Subtotal', transaction.subtotal),
            if (transaction.tax > 0) ...[
              const SizedBox(height: 8),
              _buildSummaryRow(
                context,
                'Tax',
                transaction.tax,
                isSecondary: true,
              ),
            ],
            if (transaction.discount > 0) ...[
              const SizedBox(height: 8),
              _buildSummaryRow(
                context,
                'Discount',
                -transaction.discount,
                isSecondary: true,
                isDiscount: true,
              ),
            ],
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            _buildSummaryRow(
              context,
              'TOTAL',
              transaction.total,
              isTotal: true,
            ),
            const SizedBox(height: 16),
            // Payment method
            Row(
              children: [
                Icon(Icons.payment, size: 16, color: context.appColors.muted),
                const SizedBox(width: 8),
                Text(
                  'Payment: ${paymentMethodNames[transaction.paymentMethod] ?? 'Unknown'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.appColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ReceiptActions(transaction: transaction),
            ),
            const SizedBox(height: 8),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Close'),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.undo, size: 18),
                  label: const Text('Undo Transaction'),
                  style: TextButton.styleFrom(
                    foregroundColor: context.appColors.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    double amount, {
    bool isSecondary = false,
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isSecondary
                ? context.appColors.muted
                : context.appColors.onSurface,
          ),
        ),
        Text(
          CurrencyUtils.formatRupiah(amount),
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isDiscount
                ? context.appColors.danger
                : isTotal
                ? context.appColors.accent
                : context.appColors.onSurface,
          ),
        ),
      ],
    );
  }
}
