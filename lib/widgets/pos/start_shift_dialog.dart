import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

/// Dialog untuk memulai shift kasir langsung dari POS.
///
/// Mengembalikan modal awal tunai yang diisi kasir, atau null bila dibatalkan.
class StartShiftDialog extends StatefulWidget {
  const StartShiftDialog({super.key});

  static Future<double?> show(BuildContext context) {
    return showDialog<double>(
      context: context,
      builder: (context) => const StartShiftDialog(),
    );
  }

  @override
  State<StartShiftDialog> createState() => _StartShiftDialogState();
}

class _StartShiftDialogState extends State<StartShiftDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cashController = TextEditingController();

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(
      context,
    ).pop(CurrencyUtils.tryParseRupiah(_cashController.text) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      title: Text(
        l10n.startShiftTitle,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.startShiftDescription,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('start-shift-cash-field'),
                controller: _cashController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: const [RupiahInputFormatter()],
                decoration: InputDecoration(
                  labelText: l10n.startShiftOpeningCashLabel,
                  hintText: l10n.startShiftOpeningCashHint,
                  prefixText: 'Rp ',
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.startShiftOpeningCashRequired;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          height: 40,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        ),
        SizedBox(
          height: 40,
          child: FilledButton(
            key: const Key('start-shift-confirm'),
            onPressed: _submit,
            child: Text(l10n.startShiftTitle),
          ),
        ),
      ],
    );
  }
}
