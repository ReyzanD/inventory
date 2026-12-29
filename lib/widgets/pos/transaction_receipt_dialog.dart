import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import 'package:intl/intl.dart';
import 'receipt_actions.dart';
import '../../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class TransactionReceiptDialog extends StatelessWidget {
  final PosTransaction transaction;

  const TransactionReceiptDialog({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final paymentMethodName = _paymentMethodLabel(
      transaction.paymentMethod,
      l10n,
    );

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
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
                        Text(
                          l10n.receiptCompletedTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(transaction.transactionDate),
                          style: TextStyle(
                            fontSize: 14,
                            color: context.appColors.muted,
                            fontFeatures: _tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l10n.closeAction,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 16),
              // Transaction number
              Row(
                children: [
                  Text(
                    '${l10n.receiptNumberLabel}: ',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.appColors.muted,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      transaction.receiptNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFeatures: _tabularFigures,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Items list
              Text(
                l10n.receiptItemsTitle,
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
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${item.quantity}x ${CurrencyUtils.formatRupiah(item.unitPrice)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: context.appColors.muted,
                                    fontFeatures: _tabularFigures,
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
                              fontFeatures: _tabularFigures,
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
              _buildSummaryRow(context, l10n.subtotal, transaction.subtotal),
              if (transaction.tax > 0) ...[
                const SizedBox(height: 8),
                _buildSummaryRow(
                  context,
                  l10n.tax,
                  transaction.tax,
                  isSecondary: true,
                ),
              ],
              if (transaction.discount > 0) ...[
                const SizedBox(height: 8),
                _buildSummaryRow(
                  context,
                  l10n.discount,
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
                l10n.total,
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
                    l10n.receiptPayment(paymentMethodName),
                    style: TextStyle(
                      fontSize: 13,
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
                    child: Text(l10n.closeAction),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.undo, size: 18),
                    label: Text(l10n.receiptUndoTransaction),
                    style: TextButton.styleFrom(
                      foregroundColor: context.appColors.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _paymentMethodLabel(PaymentMethod method, AppLocalizations l10n) {
    switch (method) {
      case PaymentMethod.cash:
        return l10n.paymentMethodCash;
      case PaymentMethod.card:
        return l10n.paymentMethodCard;
      case PaymentMethod.transfer:
        return l10n.paymentMethodTransfer;
      case PaymentMethod.eWallet:
        return l10n.paymentMethodEWallet;
      case PaymentMethod.other:
        return l10n.paymentMethodOther;
    }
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
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
    );
  }
}
