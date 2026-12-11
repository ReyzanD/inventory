import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    Navigator.of(context).pop(double.parse(_cashController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Mulai Shift'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masukkan jumlah uang tunai di kasir saat shift dimulai. '
                'Angka ini dipakai untuk menghitung uang kas seharusnya saat '
                'tutup shift.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('start-shift-cash-field'),
                controller: _cashController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Modal awal (Rp)',
                  hintText: 'mis. 150000',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Masukkan modal awal';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('start-shift-confirm'),
          onPressed: _submit,
          child: const Text('Mulai Shift'),
        ),
      ],
    );
  }
}
