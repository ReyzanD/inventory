import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/owner_pin_service.dart';
import '../../themes/app_colors.dart';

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

/// Membuat atau mengganti PIN pemilik.
///
/// PIN dan kode pemulihannya disimpan oleh dialog ini. Mengembalikan true bila
/// PIN baru tersimpan.
Future<bool> showOwnerPinSetupDialog(
  BuildContext context, {
  bool hasPin = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OwnerPinSetupDialog(hasPin: hasPin),
  );
  return result ?? false;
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

/// Simpan PIN baru beserta hash kode pemulihannya.
///
/// Mengembalikan kode pemulihan asli (untuk ditampilkan sekali) atau null bila
/// penyimpanan gagal.
Future<String?> saveOwnerPinWithRecovery(WidgetRef ref, String pin) async {
  final settings = ref.read(settingsProvider);
  final recoveryCode = OwnerPinService.generateRecoveryCode();
  final saved = await ref
      .read(settingsProvider.notifier)
      .saveAllSettings(
        settings.copyWith(
          ownerPin: OwnerPinService.hashPin(pin),
          ownerPinRecoveryHash: OwnerPinService.hashPin(
            OwnerPinService.normalizeRecoveryCode(recoveryCode),
          ),
        ),
      );
  return saved ? recoveryCode : null;
}

/// Tampilkan kode pemulihan sekali saja, dengan tombol salin.
Future<void> showRecoveryCodeDialog(BuildContext context, String code) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        title: Text(l10n?.ownerPinRecoveryTitle ?? 'Kode Pemulihan PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.ownerPinRecoveryBody ??
                  'Simpan kode ini di tempat aman. Kode hanya ditampilkan '
                      'sekali.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.6,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                code,
                key: const Key('owner-pin-recovery-code'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                SnackBar(
                  content: Text(
                    l10n?.ownerPinRecoveryCopied ?? 'Kode pemulihan disalin.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: Text(l10n?.copyCode ?? 'Salin kode'),
          ),
          FilledButton(
            key: const Key('owner-pin-recovery-done'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n?.closeAction ?? 'Tutup'),
          ),
        ],
      );
    },
  );
}

/// Atur ulang PIN memakai kode pemulihan. Mengembalikan true bila PIN baru
/// sudah tersimpan, sehingga aksi yang butuh PIN bisa dilanjutkan.
Future<bool> showPinRecoveryResetDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _RecoveryResetDialog(),
  );
  return result ?? false;
}

class _RecoveryResetDialog extends ConsumerStatefulWidget {
  const _RecoveryResetDialog();

  @override
  ConsumerState<_RecoveryResetDialog> createState() =>
      _RecoveryResetDialogState();
}

class _RecoveryResetDialogState extends ConsumerState<_RecoveryResetDialog> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _error;
  bool _codeVerified = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _codeController.dispose();
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _verifyCode(String storedHash) {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);
    if (storedHash.isEmpty) {
      setState(() => _error = l10n.ownerPinRecoveryUnavailable);
      return;
    }
    if (!OwnerPinService.verifyRecoveryCode(_codeController.text, storedHash)) {
      setState(() => _error = l10n.ownerPinRecoveryInvalid);
      return;
    }
    setState(() => _codeVerified = true);
  }

  Future<void> _saveNewPin() async {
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

    setState(() {
      _isSaving = true;
      _error = null;
    });
    final recoveryCode = await saveOwnerPinWithRecovery(ref, pin);
    if (!mounted) return;
    if (recoveryCode == null) {
      setState(() {
        _isSaving = false;
        _error = l10n.ownerPinSaveFailed;
      });
      return;
    }

    // Spinner berhenti dulu supaya dialog kode pemulihan bisa tenang.
    setState(() => _isSaving = false);
    await showRecoveryCodeDialog(context, recoveryCode);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final storedHash = ref.watch(
      settingsProvider.select((s) => s.ownerPinRecoveryHash),
    );

    return AlertDialog(
      title: Text(l10n.ownerPinResetTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.ownerPinResetDescription, style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          if (!_codeVerified) ...[
            TextField(
              key: const Key('owner-pin-recovery-input'),
              controller: _codeController,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              enabled: !_isSaving,
              onSubmitted: (_) => _verifyCode(storedHash),
              decoration: InputDecoration(
                labelText: l10n.ownerPinRecoveryInputLabel,
                errorText: _error,
                prefixIcon: const Icon(Icons.key, size: 18),
              ),
            ),
          ] else ...[
            TextField(
              key: const Key('owner-pin-new-input'),
              controller: _pinController,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.ownerPinNewLabel,
                counterText: '',
                prefixIcon: const Icon(Icons.password, size: 18),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('owner-pin-new-confirm-input'),
              controller: _confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              enabled: !_isSaving,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _saveNewPin(),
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
          onPressed: _isSaving
              ? null
              : (_codeVerified
                    ? _saveNewPin
                    : () => _verifyCode(storedHash)),
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  _codeVerified
                      ? l10n.ownerPinSave
                      : l10n.ownerPinResetAction,
                ),
        ),
      ],
    );
  }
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
    final l10n = AppLocalizations.of(context);
    setState(() => _error = null);

    if (ownerPin.isNotEmpty) {
      if (OwnerPinService.verifyPin(_pinController.text.trim(), ownerPin)) {
        Navigator.of(context).pop(true);
      } else {
        setState(
          () => _error = l10n?.ownerPinWrong ?? 'PIN salah. Coba lagi.',
        );
        _pinController.clear();
        _pinFocus.requestFocus();
      }
      return;
    }

    // Belum ada PIN: buat sekarang, karena penghapusan wajib memakai PIN.
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(
        () => _error = l10n?.ownerPinMinLength ?? 'PIN minimal 4 angka.',
      );
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(
        () => _error = l10n?.ownerPinMismatch ?? 'Ulangi PIN tidak sama.',
      );
      _confirmController.clear();
      return;
    }

    setState(() => _isSaving = true);
    final recoveryCode = await saveOwnerPinWithRecovery(ref, pin);
    if (!mounted) return;
    if (recoveryCode == null) {
      setState(() {
        _isSaving = false;
        _error =
            l10n?.ownerPinSaveFailed ?? 'Gagal menyimpan PIN. Coba lagi.';
      });
      return;
    }
    // Spinner berhenti dulu supaya dialog kode pemulihan bisa tenang.
    setState(() => _isSaving = false);
    await showRecoveryCodeDialog(context, recoveryCode);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              hasPin
                  ? (l10n?.ownerPinRequiredTitle ?? 'PIN Pemilik diperlukan')
                  : (l10n?.ownerPinCreateTitle ?? 'Buat PIN Pemilik'),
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
            l10n?.ownerPinDeleteBody(
                  widget.transactionLabel,
                  widget.totalLabel != null ? ' (${widget.totalLabel})' : '',
                ) ??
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
          if (hasPin) ...[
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
                labelText: l10n?.ownerPinEntryLabel ?? 'PIN Pemilik',
                errorText: _error,
                counterText: '',
                isDense: true,
                prefixIcon: const Icon(Icons.password, size: 18),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('owner-pin-forgot'),
                onPressed: _isSaving
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final reset = await showPinRecoveryResetDialog(
                          context,
                        );
                        if (!mounted || !reset) return;
                        navigator.pop(true);
                      },
                child: Text(l10n?.ownerPinForgot ?? 'Lupa PIN?'),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.appColors.accentSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: context.appColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n?.ownerPinDeleteSetupHint ??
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
              decoration: InputDecoration(
                labelText:
                    l10n?.ownerPinNewLabel ?? 'PIN baru (minimal 4 angka)',
                counterText: '',
                isDense: true,
                prefixIcon: const Icon(Icons.password, size: 18),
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
                labelText: l10n?.ownerPinConfirmLabel ?? 'Ulangi PIN',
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
          child: Text(l10n?.cancel ?? 'Batal'),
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
              : Text(
                  hasPin
                      ? (l10n?.deleteTransactionAction ?? 'Hapus Transaksi')
                      : (l10n?.createPinAndDeleteAction ??
                            'Buat PIN & Hapus'),
                ),
        ),
      ],
    );
  }
}

class _OwnerPinSetupDialog extends ConsumerStatefulWidget {
  final bool hasPin;

  const _OwnerPinSetupDialog({required this.hasPin});

  @override
  ConsumerState<_OwnerPinSetupDialog> createState() =>
      _OwnerPinSetupDialogState();
}

class _OwnerPinSetupDialogState extends ConsumerState<_OwnerPinSetupDialog> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _pinError;
  String? _confirmError;
  bool _isSaving = false;
  bool _obscurePin = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _isValid {
    final pin = _pinController.text.trim();
    return pin.length >= 4 && pin == _confirmController.text.trim();
  }

  void _validate({bool pinChanged = false}) {
    final l10n = AppLocalizations.of(context)!;
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    setState(() {
      _pinError = pin.isEmpty
          ? null
          : (pin.length < 4 ? l10n.ownerPinMinLength : null);
      if (pinChanged && confirm.isNotEmpty) {
        _confirmError = confirm != pin ? l10n.ownerPinMismatch : null;
      } else if (!pinChanged) {
        _confirmError = confirm.isEmpty
            ? null
            : (confirm != pin ? l10n.ownerPinMismatch : null);
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final pin = _pinController.text.trim();

    if (pin.length < 4) {
      setState(() => _pinError = l10n.ownerPinMinLength);
      return;
    }
    if (pin != _confirmController.text.trim()) {
      setState(() => _confirmError = l10n.ownerPinMismatch);
      return;
    }

    setState(() => _isSaving = true);
    final recoveryCode = await saveOwnerPinWithRecovery(ref, pin);
    if (!mounted) return;
    if (recoveryCode == null) {
      setState(() {
        _isSaving = false;
        _confirmError = l10n.ownerPinSaveFailed;
      });
      return;
    }

    setState(() => _isSaving = false);
    await showRecoveryCodeDialog(context, recoveryCode);
    if (!mounted) return;
    Navigator.of(context).pop(true);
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
            key: const Key('owner-pin-new-field'),
            controller: _pinController,
            autofocus: true,
            obscureText: _obscurePin,
            keyboardType: TextInputType.number,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => _validate(pinChanged: true),
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              labelText: l10n.ownerPinNewLabel,
              errorText: _pinError,
              counterText: '',
              prefixIcon: const Icon(Icons.password, size: 18),
              suffixIcon: IconButton(
                key: const Key('owner-pin-visibility-toggle'),
                tooltip: _obscurePin
                    ? l10n.showPinTooltip
                    : l10n.hidePinTooltip,
                icon: Icon(
                  _obscurePin
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscurePin = !_obscurePin),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('owner-pin-confirm-field'),
            controller: _confirmController,
            obscureText: _obscureConfirm,
            keyboardType: TextInputType.number,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => _validate(),
            onSubmitted: (_) {
              if (_isValid && !_isSaving) _submit();
            },
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              labelText: l10n.ownerPinConfirmLabel,
              errorText: _confirmError,
              counterText: '',
              prefixIcon: const Icon(Icons.password, size: 18),
              suffixIcon: IconButton(
                key: const Key('owner-pin-confirm-visibility-toggle'),
                tooltip: _obscureConfirm
                    ? l10n.showPinTooltip
                    : l10n.hidePinTooltip,
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('owner-pin-save-button'),
          onPressed: _isSaving || !_isValid ? null : _submit,
          child: Text(l10n.ownerPinSave),
        ),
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
    final recoveryCode = await saveOwnerPinWithRecovery(ref, pin);
    if (!mounted) return;
    if (recoveryCode == null) {
      setState(() {
        _isSaving = false;
        _error = l10n.ownerPinSaveFailed;
      });
      return;
    }
    // Spinner berhenti dulu supaya dialog kode pemulihan bisa tenang.
    setState(() => _isSaving = false);
    await showRecoveryCodeDialog(context, recoveryCode);
    if (!mounted) return;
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
          ] else
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('owner-pin-gate-forgot'),
                onPressed: _isSaving
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final reset = await showPinRecoveryResetDialog(
                          context,
                        );
                        if (!mounted || !reset) return;
                        navigator.pop(true);
                      },
                child: Text(l10n.ownerPinForgot),
              ),
            ),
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
