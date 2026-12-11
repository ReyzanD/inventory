import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/owner_pin_service.dart';

/// Meminta PIN pemilik sebelum transaksi dihapus.
///
/// Menghapus transaksi mengembalikan stok, jadi PIN wajib ada. Bila pemilik
/// belum pernah mengatur PIN, dialog meminta PIN baru dibuat lebih dulu —
/// penghapusan tidak bisa dilakukan tanpa PIN.
Future<bool> confirmTransactionDeletion(
  BuildContext context, {
  required String transactionLabel,
  String? totalLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OwnerPinDialog(
      transactionLabel: transactionLabel,
      totalLabel: totalLabel,
    ),
  );
  return result ?? false;
}

/// Membuat atau mengganti PIN pemilik. Mengembalikan hash PIN, bukan PIN asli.
Future<String?> showOwnerPinSetupDialog(
  BuildContext context, {
  bool hasPin = false,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OwnerPinSetupDialog(hasPin: hasPin),
  );
}

/// Meminta PIN pemilik sebelum melanjutkan. Bila belum ada PIN, pemilik
/// diminta membuatnya lebih dulu supaya mode kasir tidak bisa ditinggalkan
/// tanpa PIN.
Future<bool> confirmOwnerPin(
  BuildContext context, {
  String? title,
  String? description,
  String? actionLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OwnerPinGateDialog(
      title: title,
      description: description,
      actionLabel: actionLabel,
    ),
  );
  return result ?? false;
}

class _OwnerPinDialog extends ConsumerStatefulWidget {
  final String transactionLabel;
  final String? totalLabel;

  const _OwnerPinDialog({required this.transactionLabel, this.totalLabel});

  @override
  ConsumerState<_OwnerPinDialog> createState() => _OwnerPinDialogState();
}

class _OwnerPinDialogState extends ConsumerState<_OwnerPinDialog> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _submit(String ownerPin) async {
    setState(() => _error = null);

    if (ownerPin.isNotEmpty) {
      if (OwnerPinService.verifyPin(_pinController.text.trim(), ownerPin)) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _error = 'PIN salah. Coba lagi.');
        _pinController.clear();
        _pinFocus.requestFocus();
      }
      return;
    }

    // Belum ada PIN: buat sekarang, karena penghapusan wajib memakai PIN.
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _error = 'PIN minimal 4 angka.');
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(() => _error = 'Ulangi PIN tidak sama.');
      _confirmController.clear();
      return;
    }

    setState(() => _isSaving = true);
    final settings = ref.read(settingsProvider);
    final saved = await ref
        .read(settingsProvider.notifier)
        .saveAllSettings(
          settings.copyWith(ownerPin: OwnerPinService.hashPin(pin)),
        );
    if (!mounted) return;
    if (!saved) {
      setState(() {
        _isSaving = false;
        _error = 'Gagal menyimpan PIN. Coba lagi.';
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownerPin = ref.watch(settingsProvider.select((s) => s.ownerPin));
    final hasPin = ownerPin.isNotEmpty;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.lock_outline,
              size: 18,
              color: Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              hasPin ? 'PIN Pemilik diperlukan' : 'Buat PIN Pemilik',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Menghapus transaksi ${widget.transactionLabel}'
            '${widget.totalLabel != null ? ' (${widget.totalLabel})' : ''} '
            'akan mengembalikan stok yang terjual dan tidak bisa dibatalkan.',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13.5,
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          if (hasPin)
            TextField(
              controller: _pinController,
              focusNode: _pinFocus,
              obscureText: true,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _submit(ownerPin),
              decoration: InputDecoration(
                labelText: 'PIN Pemilik',
                errorText: _error,
                counterText: '',
                isDense: true,
                prefixIcon: const Icon(Icons.password, size: 18),
              ),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Belum ada PIN pemilik. Buat PIN sekarang supaya '
                      'penghapusan transaksi berikutnya juga aman.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinController,
              focusNode: _pinFocus,
              obscureText: true,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'PIN baru (minimal 4 angka)',
                counterText: '',
                isDense: true,
                prefixIcon: Icon(Icons.password, size: 18),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _submit(ownerPin),
              decoration: InputDecoration(
                labelText: 'Ulangi PIN',
                errorText: _error,
                counterText: '',
                isDense: true,
                prefixIcon: const Icon(Icons.password, size: 18),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : () => _submit(ownerPin),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(hasPin ? 'Hapus Transaksi' : 'Buat PIN & Hapus'),
        ),
      ],
    );
  }
}

class _OwnerPinSetupDialog extends StatefulWidget {
  final bool hasPin;

  const _OwnerPinSetupDialog({required this.hasPin});

  @override
  State<_OwnerPinSetupDialog> createState() => _OwnerPinSetupDialogState();
}

class _OwnerPinSetupDialogState extends State<_OwnerPinSetupDialog> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final pin = _pinController.text.trim();

    if (pin.length < 4) {
      setState(() => _error = l10n.ownerPinMinLength);
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(() => _error = l10n.ownerPinMismatch);
      return;
    }

    Navigator.of(context).pop(OwnerPinService.hashPin(pin));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        widget.hasPin ? l10n.ownerPinChangeTitle : l10n.ownerPinCreateTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.ownerPinSetupDescription, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.ownerPinNewLabel,
              counterText: '',
              prefixIcon: const Icon(Icons.password, size: 18),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.ownerPinConfirmLabel,
              errorText: _error,
              counterText: '',
              prefixIcon: const Icon(Icons.password, size: 18),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.ownerPinSave)),
      ],
    );
  }
}

class _OwnerPinGateDialog extends ConsumerStatefulWidget {
  final String? title;
  final String? description;
  final String? actionLabel;

  const _OwnerPinGateDialog({this.title, this.description, this.actionLabel});

  @override
  ConsumerState<_OwnerPinGateDialog> createState() =>
      _OwnerPinGateDialogState();
}

class _OwnerPinGateDialogState extends ConsumerState<_OwnerPinGateDialog> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  String? _error;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pinFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _submit(String ownerPin) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);

    if (ownerPin.isNotEmpty) {
      if (OwnerPinService.verifyPin(_pinController.text.trim(), ownerPin)) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _error = l10n.ownerPinWrong);
        _pinController.clear();
        _pinFocus.requestFocus();
      }
      return;
    }

    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _error = l10n.ownerPinMinLength);
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(() => _error = l10n.ownerPinMismatch);
      return;
    }

    setState(() => _isSaving = true);
    final settings = ref.read(settingsProvider);
    final saved = await ref
        .read(settingsProvider.notifier)
        .saveAllSettings(
          settings.copyWith(ownerPin: OwnerPinService.hashPin(pin)),
        );
    if (!mounted) return;
    if (!saved) {
      setState(() {
        _isSaving = false;
        _error = l10n.ownerPinSaveFailed;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ownerPin = ref.watch(settingsProvider.select((s) => s.ownerPin));
    final hasPin = ownerPin.isNotEmpty;

    return AlertDialog(
      title: Text(
        hasPin
            ? (widget.title ?? l10n.ownerPinRequiredTitle)
            : l10n.ownerPinCreateTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasPin
                ? (widget.description ?? l10n.ownerPinExitDescription)
                : l10n.ownerPinSetupDescription,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pinController,
            focusNode: _pinFocus,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 8,
            enabled: !_isSaving,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _submit(ownerPin),
            decoration: InputDecoration(
              labelText: hasPin
                  ? l10n.shiftOwnerPinLabel
                  : l10n.ownerPinNewLabel,
              errorText: hasPin ? _error : null,
              counterText: '',
              prefixIcon: const Icon(Icons.password, size: 18),
            ),
          ),
          if (!hasPin) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _submit(ownerPin),
              decoration: InputDecoration(
                labelText: l10n.ownerPinConfirmLabel,
                errorText: _error,
                counterText: '',
                prefixIcon: const Icon(Icons.password, size: 18),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : () => _submit(ownerPin),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  hasPin
                      ? (widget.actionLabel ?? l10n.ownerPinVerifyAction)
                      : l10n.ownerPinSave,
                ),
        ),
      ],
    );
  }
}
