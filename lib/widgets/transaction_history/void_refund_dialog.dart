import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../services/transaction_adjustment_service.dart';
import '../../utils/currency_utils.dart';

enum TransactionAdjustmentType { voidSale, refund }

/// Permintaan void/refund dari pengguna: jenis, alasan, dan baris refund.
class TransactionAdjustmentRequest {
  final TransactionAdjustmentType type;
  final String reason;
  final List<RefundLine> lines;

  const TransactionAdjustmentRequest({
    required this.type,
    required this.reason,
    this.lines = const [],
  });
}

/// Dialog alasan void/refund. Void membatalkan seluruh transaksi; refund
/// memilih barang dan jumlah yang dikembalikan.
Future<TransactionAdjustmentRequest?> showVoidRefundDialog(
  BuildContext context,
  PosTransaction transaction,
) {
  return showDialog<TransactionAdjustmentRequest>(
    context: context,
    builder: (_) => _VoidRefundDialog(transaction: transaction),
  );
}

class _VoidRefundDialog extends StatefulWidget {
  final PosTransaction transaction;

  const _VoidRefundDialog({required this.transaction});

  @override
  State<_VoidRefundDialog> createState() => _VoidRefundDialogState();
}

class _VoidRefundDialogState extends State<_VoidRefundDialog> {
  late TransactionAdjustmentType _type = TransactionAdjustmentType.voidSale;
  final TextEditingController _reasonController = TextEditingController();
  final Map<String, int> _selected = {};
  String? _presetReason;
  String? _error;

  @override
  void initState() {
    super.initState();
    final remaining = TransactionAdjustmentService.remainingQuantities(
      widget.transaction,
    );
    if (remaining.isEmpty) {
      _type = TransactionAdjustmentType.voidSale;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  List<String> get _presets {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.reasonWrongItem,
      l10n.reasonCustomerCancel,
      l10n.reasonDamagedItem,
      l10n.reasonDuplicate,
      l10n.reasonOther,
    ];
  }

  String get _reason =>
      (_reasonController.text.trim().isNotEmpty)
      ? _reasonController.text.trim()
      : (_presetReason ?? '');

  List<RefundLine> _buildRefundLines() {
    final remaining = TransactionAdjustmentService.remainingQuantities(
      widget.transaction,
    );
    final lines = <RefundLine>[];
    for (final entry in _selected.entries) {
      if (entry.value <= 0) continue;
      final available = remaining[entry.key] ?? 0;
      final quantity = entry.value > available ? available : entry.value;
      PosTransactionItem? source;
      for (final item in widget.transaction.effectiveItems) {
        final key = '${item.productId}|${item.variantId ?? ''}';
        if (key == entry.key) {
          source = item;
          break;
        }
      }
      if (source == null) continue;
      lines.add(
        RefundLine(
          productId: source.productId,
          productName: source.productName,
          quantity: quantity,
          amount: source.unitPrice * quantity,
          variantId: source.variantId,
          variantName: source.variantName,
        ),
      );
    }
    return lines;
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    if (_reason.isEmpty) {
      setState(() => _error = l10n.voidReasonRequired);
      return;
    }
    final lines = _buildRefundLines();
    if (_type == TransactionAdjustmentType.refund && lines.isEmpty) {
      setState(() => _error = l10n.refundSaleTitle);
      return;
    }
    Navigator.pop(
      context,
      TransactionAdjustmentRequest(
        type: _type,
        reason: _reason,
        lines: lines,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final remaining = TransactionAdjustmentService.remainingQuantities(
      widget.transaction,
    );

    return AlertDialog(
      title: Text(
        _type == TransactionAdjustmentType.voidSale
            ? l10n.voidSaleTitle
            : l10n.refundSaleTitle,
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<TransactionAdjustmentType>(
                segments: [
                  ButtonSegment(
                    value: TransactionAdjustmentType.voidSale,
                    label: Text(l10n.voidAction),
                    icon: const Icon(Icons.block),
                  ),
                  ButtonSegment(
                    value: TransactionAdjustmentType.refund,
                    label: Text(l10n.refundAction),
                    icon: const Icon(Icons.assignment_return),
                    enabled: remaining.isNotEmpty,
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (values) {
                  setState(() {
                    _type = values.first;
                    _error = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              if (_type == TransactionAdjustmentType.refund) ...[
                Text(
                  '${l10n.refundAction} • '
                  '${CurrencyUtils.formatRupiah(widget.transaction.total)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                for (final item in widget.transaction.effectiveItems)
                  _refundRow(item, remaining),
                const SizedBox(height: 8),
              ],
              Text(l10n.voidReasonLabel, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final preset in _presets)
                    ChoiceChip(
                      label: Text(preset),
                      selected: _presetReason == preset,
                      onSelected: (_) =>
                          setState(() => _presetReason = preset),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('void-refund-reason-field'),
                controller: _reasonController,
                decoration: InputDecoration(
                  hintText: l10n.voidReasonLabel,
                  border: const OutlineInputBorder(),
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(200)],
                onChanged: (_) => setState(() => _error = null),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('void-refund-confirm-button'),
          onPressed: _submit,
          child: Text(
            _type == TransactionAdjustmentType.voidSale
                ? l10n.voidConfirm
                : l10n.refundConfirm,
          ),
        ),
      ],
    );
  }

  Widget _refundRow(PosTransactionItem item, Map<String, int> remaining) {
    final key = '${item.productId}|${item.variantId ?? ''}';
    final available = remaining[key] ?? 0;
    final selected = _selected[key] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${item.productName}'
              '${item.variantName == null ? '' : ' (${item.variantName})'}'
              ' × ${item.quantity}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: selected <= 0
                ? null
                : () => setState(() => _selected[key] = selected - 1),
            icon: const Icon(Icons.remove_circle_outline, size: 20),
          ),
          Text('$selected'),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: selected >= available
                ? null
                : () => setState(() => _selected[key] = selected + 1),
            icon: const Icon(Icons.add_circle_outline, size: 20),
          ),
        ],
      ),
    );
  }
}
