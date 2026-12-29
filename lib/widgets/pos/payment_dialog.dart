import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../themes/app_colors.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Hasil dialog pembayaran: metode yang dipilih dan uang tunai yang diterima.
class PaymentSelection {
  final PaymentMethod method;
  final double? cashReceived;

  const PaymentSelection({required this.method, this.cashReceived});
}

class PaymentDialog extends StatefulWidget {
  final double total;

  const PaymentDialog({super.key, required this.total});

  static Future<PaymentSelection?> show(
    BuildContext context, {
    required double total,
  }) {
    return showDialog<PaymentSelection>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PaymentDialog(total: total),
    );
  }

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  PaymentMethod _method = PaymentMethod.cash;
  late final TextEditingController _cashController;
  double _cashReceived = 0;

  @override
  void initState() {
    super.initState();
    _cashReceived = widget.total;
    _cashController = TextEditingController(
      text: editableRupiah(widget.total, allowDecimal: false),
    );
  }

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  bool get _isCash => _method == PaymentMethod.cash;
  double get _change => _cashReceived - widget.total;
  bool get _canConfirm => !_isCash || _change >= -0.001;

  void _setCash(double amount) {
    final text = editableRupiah(amount, allowDecimal: false);
    _cashController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _cashReceived = amount);
  }

  void _confirm() {
    Navigator.pop(
      context,
      PaymentSelection(
        method: _method,
        cashReceived: _isCash ? _cashReceived : null,
      ),
    );
  }

  String _methodLabel(AppLocalizations? l10n, PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return l10n?.paymentMethodCash ?? 'Tunai';
      case PaymentMethod.card:
        return l10n?.paymentMethodCard ?? 'Kartu';
      case PaymentMethod.transfer:
        return l10n?.paymentMethodTransfer ?? 'Transfer';
      case PaymentMethod.eWallet:
        return l10n?.paymentMethodEWallet ?? 'E-Wallet';
      case PaymentMethod.other:
        return l10n?.paymentMethodOther ?? 'Lain-lain';
    }
  }

  IconData _methodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return AppIcons.money;
      case PaymentMethod.card:
        return AppIcons.payment;
      case PaymentMethod.transfer:
        return Icons.account_balance;
      case PaymentMethod.eWallet:
        return Icons.account_balance_wallet;
      case PaymentMethod.other:
        return Icons.more_horiz;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.accentSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      AppIcons.payment,
                      color: colors.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n?.selectPaymentMethod ??
                          'Pilih Metode Pembayaran',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n?.cancel ?? 'Batal',
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: colors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.accentSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.total ?? 'Total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyUtils.formatRupiah(widget.total),
                      key: const Key('pos-payment-total'),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        color: colors.accent,
                        fontFeatures: _tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildMethodSelector(l10n, colors),
              const SizedBox(height: 16),
              if (_isCash)
                ..._buildCashSection(context, l10n, colors)
              else
                _buildNonCashHint(l10n, colors),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('pos-payment-cancel'),
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                      child: Text(l10n?.cancel ?? 'Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      key: const Key('pos-payment-confirm'),
                      onPressed: _canConfirm ? _confirm : null,
                      icon: Icon(AppIcons.check, size: 18),
                      label: Text(
                        l10n?.posConfirmPayment ?? 'Konfirmasi Pembayaran',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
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

  Widget _buildMethodSelector(AppLocalizations? l10n, AppColors colors) {
    // Equal-width 3-column grid keeps all five methods tidy (3 + 2) and
    // avoids the orphaned chip on the second row.
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 8.0;
        final itemWidth = (constraints.maxWidth - gap * 2) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: PaymentMethod.values.map((method) {
            final selected = _method == method;
            return SizedBox(
              width: itemWidth,
              child: OutlinedButton.icon(
                key: Key('pos-payment-method-${method.name}'),
                onPressed: () => setState(() => _method = method),
                icon: Icon(_methodIcon(method), size: 18),
                label: Text(
                  _methodLabel(l10n, method),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  backgroundColor: selected
                      ? colors.accentSurface
                      : colors.surface,
                  foregroundColor: selected
                      ? colors.accent
                      : colors.onSurface,
                  side: BorderSide(
                    color: selected ? colors.accent : colors.border,
                    width: selected ? 1.5 : 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  List<Widget> _buildCashSection(
    BuildContext context,
    AppLocalizations? l10n,
    AppColors colors,
  ) {
    final change = _change;
    final isShort = change < -0.001;
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _quickCashChip(
            context,
            key: 'pos-cash-quick-exact',
            label: l10n?.posExactAmount ?? 'Uang pas',
            amount: widget.total,
          ),
          _quickCashChip(
            context,
            key: 'pos-cash-quick-20000',
            label: '20.000',
            amount: 20000,
          ),
          _quickCashChip(
            context,
            key: 'pos-cash-quick-50000',
            label: '50.000',
            amount: 50000,
          ),
          _quickCashChip(
            context,
            key: 'pos-cash-quick-100000',
            label: '100.000',
            amount: 100000,
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('pos-cash-received-field'),
        controller: _cashController,
        keyboardType: TextInputType.number,
        inputFormatters: const [RupiahInputFormatter()],
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
        decoration: InputDecoration(
          labelText: l10n?.posCashReceived ?? 'Uang diterima',
          labelStyle: const TextStyle(fontSize: 13),
          prefixText: 'Rp ',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onChanged: (value) {
          final parsed = CurrencyUtils.tryParseRupiah(value);
          setState(() => _cashReceived = parsed ?? 0);
        },
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isShort ? colors.dangerSurface : colors.successSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isShort
                  ? (l10n?.posShortfall ?? 'Kurang')
                  : (l10n?.posChange ?? 'Kembalian'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isShort ? colors.danger : colors.success,
              ),
            ),
            Text(
              CurrencyUtils.formatRupiah(change.abs()),
              key: const Key('pos-payment-change'),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isShort ? colors.danger : colors.success,
                fontFeatures: _tabularFigures,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _quickCashChip(
    BuildContext context, {
    required String key,
    required String label,
    required double amount,
  }) {
    final colors = context.appColors;
    final selected = (_cashReceived - amount).abs() < 0.001;
    return OutlinedButton(
      key: Key(key),
      onPressed: () => _setCash(amount),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: selected ? colors.accentSurface : null,
        foregroundColor: selected ? colors.accent : colors.onSurface,
        side: BorderSide(color: selected ? colors.accent : colors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label),
    );
  }

  Widget _buildNonCashHint(AppLocalizations? l10n, AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.infoSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: colors.info),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n?.posNonCashHint ??
                  'Nomor referensi dapat diisi setelah konfirmasi.',
              style: TextStyle(fontSize: 13, color: colors.info),
            ),
          ),
        ],
      ),
    );
  }
}
