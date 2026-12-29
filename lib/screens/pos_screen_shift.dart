part of 'pos_screen.dart';

extension _PosShiftOps on _POSScreenState {
  Future<bool> _startShift() async {
    final l10n = AppLocalizations.of(context)!;
    final openingCash = await StartShiftDialog.show(context);
    if (openingCash == null || !mounted) return false;

    final success = await ref
        .read(settingsProvider.notifier)
        .startShift(openingCash: openingCash);
    if (!mounted) return false;
    if (!success) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception(l10n.shiftStartFailed),
        customMessage: l10n.shiftStartFailed,
      );
      return false;
    }

    ErrorHandler.showSuccessSnackBar(
      context,
      l10n.shiftStartSuccess(CurrencyUtils.formatRupiah(openingCash)),
    );
    return true;
  }

  Future<bool> _promptStartShift() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldStart = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-start-shift-prompt-dialog'),
        icon: Icon(
          Icons.lock_clock_outlined,
          color: dialogContext.appColors.accent,
        ),
        title: Text(l10n.startShiftPromptTitle),
        content: Text(l10n.startShiftPromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton.icon(
            key: const Key('pos-prompt-start-shift-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.lock_open, size: 18),
            label: Text(l10n.startShiftNowAction),
          ),
        ],
      ),
    );
    if (shouldStart != true || !mounted) return false;
    return await _startShift();
  }

  /// Buka layar rekap shift tempat kasir bisa menutup shift dan melihat uang
  /// kas seharusnya, tanpa harus kembali ke menu Shift di sidebar.
  Future<void> _openCloseShift() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CashierClosingScreen()));
  }
}
