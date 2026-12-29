part of 'pos_screen.dart';

extension _PosOpenBillsOps on _POSScreenState {
  Future<void> _refreshOpenBills() async {
    try {
      final service = await _databaseService.openBillService;
      final bills = await service.getOpenBills();
      if (!mounted) return;
      _updateState(() {
        _openBills = bills;
      });
    } catch (e) {
      // Daftar bill bersifat tambahan; kegagalan membaca tidak boleh
      // menghentikan kasir memproses transaksi biasa.
      debugPrint('POS: gagal memuat open bill: $e');
    }
  }

  Future<String?> _askBillLabel(int nextNumber) async {
    final controller = TextEditingController(text: 'Bill #$nextNumber');
    final l10n = AppLocalizations.of(context);
    final label = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-hold-bill-dialog'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(l10n?.holdBillTitle ?? 'Tahan Bill'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n?.billNameLabel ?? 'Nama bill',
              labelStyle: const TextStyle(fontSize: 13),
              hintText: l10n?.billNameHint ?? 'Mis. Meja 3',
              helperText:
                  l10n?.billNameHelper ??
                  'Nama ini akan tampil di daftar Bill Terbuka.',
              helperMaxLines: 2,
            ),
            onSubmitted: (value) =>
                Navigator.of(dialogContext).pop(value.trim()),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            key: const Key('pos-hold-bill-confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (label == null || label.isEmpty) return null;
    return label;
  }

  /// Simpan keranjang saat ini sebagai open bill lalu kosongkan keranjang.
  Future<void> _holdCurrentBill() async {
    if (_cart.isEmpty) return;

    final label = await _askBillLabel(_openBills.length + 1);
    if (label == null || !mounted) return;

    final now = DateTime.now();
    final bill = OpenBill(
      id: now.microsecondsSinceEpoch.toString(),
      label: label,
      items: List<PosTransactionItem>.from(_cart),
      taxRate: _taxRate,
      discount: _discount,
      createdAt: now,
      updatedAt: now,
    );

    try {
      final service = await _databaseService.openBillService;
      await service.saveOpenBill(bill);
      if (!mounted) return;

      _updateState(() {
        _cart = [];
        _taxRate = 0.0;
        _discount = 0.0;
      });
      await _refreshOpenBills();
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)?.billHeldMessage(label) ??
            'Bill "$label" ditahan. Buka lagi dari tombol Bill Terbuka.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.billHoldFailed ??
            'Gagal menyimpan bill',
      );
    }
  }

  Future<void> _resumeOpenBill(OpenBill bill) async {
    if (_cart.isNotEmpty) {
      final l10n = AppLocalizations.of(context);
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n?.replaceCartTitle ?? 'Ganti keranjang?'),
          content: Text(
            l10n?.replaceCartBody(_cart.length.toString(), bill.label) ??
                'Keranjang saat ini berisi ${_cart.length} item. '
                    'Membuka "${bill.label}" akan menggantinya.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n?.cancel ?? 'Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n?.replaceAction ?? 'Ganti'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    try {
      final service = await _databaseService.openBillService;
      await service.deleteOpenBill(bill.id);
      if (!mounted) return;

      _updateState(() {
        _cart = List<PosTransactionItem>.from(bill.items);
        _taxRate = bill.taxRate;
        _discount = bill.discount;
      });
      await _refreshOpenBills();
      if (!mounted) return;
      ErrorHandler.showInfoToast(
        context,
        AppLocalizations.of(context)?.billOpenedMessage(bill.label) ??
            'Bill "${bill.label}" dibuka',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.billOpenFailed ??
            'Gagal membuka bill',
      );
    }
  }

  Future<void> _showOpenBills() async {
    await _refreshOpenBills();
    if (!mounted) return;

    final selected = await showDialog<OpenBill>(
      context: context,
      builder: (dialogContext) {
        final bills = List<OpenBill>.from(_openBills);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final l10n = AppLocalizations.of(context);
            final muted = Theme.of(context).colorScheme.onSurfaceVariant;
            return AlertDialog(
              key: const Key('pos-open-bills-dialog'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                l10n?.openBillsTitle(bills.length.toString()) ??
                    'Bill Terbuka (${bills.length})',
              ),
              content: SizedBox(
                width: 380,
                child: bills.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 44,
                              color: muted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n?.openBillsEmptyTitle ??
                                  'Belum ada bill ditahan',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n?.openBillsEmpty ??
                                  'Belum ada bill yang ditahan. Keranjang yang '
                                      'ditahan akan muncul di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: bills.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final bill = bills[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              bill.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${l10n?.posItemsCount(bill.unitCount.toString()) ?? '${bill.unitCount} item'} • '
                              '${CurrencyUtils.formatRupiah(bill.total)}',
                            ),
                            trailing: IconButton(
                              tooltip: l10n?.deleteBillTooltip ?? 'Hapus bill',
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () async {
                                final service =
                                    await _databaseService.openBillService;
                                await service.deleteOpenBill(bill.id);
                                if (!mounted) return;
                                setDialogState(() => bills.removeAt(index));
                                await _refreshOpenBills();
                              },
                            ),
                            onTap: () => Navigator.of(dialogContext).pop(bill),
                          );
                        },
                      ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n?.closeAction ?? 'Tutup'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selected != null) {
      await _resumeOpenBill(selected);
    }
  }
}
