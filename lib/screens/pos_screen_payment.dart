part of 'pos_screen.dart';

extension _PosPaymentOps on _POSScreenState {
  Future<void> _processTransaction() async {
    if (_cart.isEmpty) return;

    // Shift harus dimulai lebih dulu supaya penjualan masuk ke rekap kasir.
    if (ref.read(settingsProvider).shiftStartedAtMillis <= 0) {
      final started = await _promptStartShift();
      if (!started || !mounted) return;
      if (ref.read(settingsProvider).shiftStartedAtMillis <= 0) return;
    }

    // Show payment method selection dialog
    final payment = await _showPaymentMethodDialog();
    if (payment == null) return; // User cancelled
    final paymentMethod = payment.method;
    if (!mounted) return;

    // QRIS ditampilkan penuh sebelum pelanggan membayar.
    if (paymentMethod == PaymentMethod.eWallet ||
        paymentMethod == PaymentMethod.transfer) {
      await _showQrisIfAvailable();
      if (!mounted) return;
    }

    // Nomor referensi opsional untuk pembayaran non-tunai.
    String? paymentReference;
    if (paymentMethod != PaymentMethod.cash) {
      final reference = await _askPaymentReference();
      if (reference == null) return; // Dibatalkan
      paymentReference = reference.trim().isEmpty ? null : reference.trim();
    }

    if (!mounted) return;
    // Ambil provider inventori lebih dulu: HPP per item disalin ke transaksi
    // agar laporan historis tidak berubah saat harga bahan berubah.
    InventoryProvider? inventoryProvider;
    try {
      inventoryProvider = Provider.of<InventoryProvider>(
        context,
        listen: false,
      );
    } catch (e) {
      // InventoryProvider tidak tersedia pada mode POS mandiri.
      LoggingService.warning('POS: InventoryProvider tidak tersedia: $e');
    }

    final items = _cart.map((cartItem) {
      return cartItem.copyWith(
        unitCogs:
            cartItem.unitCogs ??
            inventoryProvider?.calculateProductCogsForItem(
              cartItem.productId,
              variantId: cartItem.variantId,
              addOnIds: cartItem.addOnIds,
            ),
      );
    }).toList();

    // Baris yang stoknya sudah terpotong, untuk dikembalikan bila penyimpanan
    // transaksi gagal di tengah jalan.
    final deductedItems = <PosTransactionItem>[];

    try {
      final posService = await _databaseService.posTransactionService;
      final now = DateTime.now();
      final orderNumber = await posService.nextOrderNumberForDate(now);
      // Process transaction - no inventory check now
      final transaction = PosTransaction.create(
        id: now.millisecondsSinceEpoch.toString(),
        orderNumber: orderNumber,
        transactionDate: now,
        // Salin list: _cart dikosongkan setelah transaksi, dan kalau
        // referensinya ikut tersimpan, struk serta data transaksi jadi tanpa
        // item.
        items: items,
        taxRate: _taxRate / 100,
        discount: _discount,
        paymentMethod: paymentMethod,
      ).copyWith(paymentReference: paymentReference);

      // Potong stok lebih dulu. Bila salah satu baris gagal, penjualan tidak
      // disimpan sehingga tidak ada transaksi tanpa potongan stok.
      if (inventoryProvider != null) {
        for (final cartItem in _cart) {
          await inventoryProvider.reduceInventoryForSale(
            cartItem.productId,
            cartItem.quantity,
            variantId: cartItem.variantId,
            addOnIds: cartItem.addOnIds,
          );
          deductedItems.add(cartItem);
        }
      }

      await posService.insertPosTransaction(transaction);
      if (!mounted) return;

      // Clear cart
      _updateState(() {
        _cart.clear();
        _taxRate = 0.0;
        _discount = 0.0;
      });

      // Show transaction receipt dialog
      bool shouldUndo = false;
      if (mounted) {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              TransactionReceiptDialog(transaction: transaction),
        );
        shouldUndo = result ?? false;
      }

      // Handle undo if requested
      if (shouldUndo && mounted) {
        await _undoTransaction(transaction);
        return; // Exit early, don't show success message
      }

      if (!mounted) return;
      // Show success message
      final localizations = AppLocalizations.of(context);
      if (mounted) {
        toastification.show(
          context: context,
          type: ToastificationType.success,
          style: ToastificationStyle.fillColored,
          title: Text(
            localizations?.transactionCompleted ?? 'Transaction completed!',
          ),
          description: Text(
            'Total: ${CurrencyUtils.formatRupiah(transaction.total)}',
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: Duration(seconds: 3),
          showProgressBar: true,
          closeButtonShowType: CloseButtonShowType.always,
          closeOnClick: true,
          pauseOnHover: true,
          dragToClose: true,
          applyBlurEffect: true,
        );
      }
    } catch (e) {
      // Kembalikan stok yang sempat terpotong agar tidak hilang tanpa
      // transaksi yang tersimpan.
      if (inventoryProvider != null) {
        for (final item in deductedItems) {
          try {
            await inventoryProvider.restoreInventoryForCancelledTransaction(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
          } catch (restoreError) {
            LoggingService.severe(
              'POS: gagal mengembalikan stok ${item.productName}: '
              '$restoreError',
            );
          }
        }
      }

      LoggingService.severe('POS: transaksi dibatalkan: $e');
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.transactionStockFailed ??
            'Transaksi tidak disimpan karena stok gagal diproses. '
                'Periksa stok bahan lalu coba lagi.',
      );
    }
  }

  Future<void> _undoTransaction(PosTransaction transaction) async {
    // Stok dikembalikan saat transaksi dihapus, jadi hanya pemilik yang boleh.
    final summary = transaction.items.isEmpty
        ? 'ini'
        : '(${transaction.items.first.productName}'
              '${transaction.items.length > 1 ? ' +${transaction.items.length - 1} lainnya' : ''})';
    final confirmed = await confirmTransactionDeletion(
      context,
      transactionLabel: summary,
      totalLabel: CurrencyUtils.formatRupiah(transaction.total),
    );
    if (!confirmed) return;

    try {
      final posService = await _databaseService.posTransactionService;
      if (!mounted) return;

      // Restore inventory if InventoryProvider is available
      try {
        final inventoryProvider = Provider.of<InventoryProvider>(
          context,
          listen: false,
        );
        for (final item in transaction.items) {
          try {
            // Restore inventory for each item, including its variant/add-ons
            await inventoryProvider.restoreInventoryForCancelledTransaction(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
          } catch (e) {
            // Product might not have inventory components or not found
            // Continue silently
          }
        }
      } catch (e) {
        // InventoryProvider not available - this is OK for standalone POS
      }

      // Delete transaction from database
      await posService.undoTransaction(transaction.id);
      if (!mounted) return;

      final localizations = AppLocalizations.of(context);
      if (mounted) {
        ErrorHandler.showWarningToast(
          context,
          localizations?.transactionCancelled ??
              'Transaction cancelled successfully',
        );
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToCancelTransaction ??
            'Failed to cancel transaction',
      );
    }
  }

  /// Tampilkan gambar QRIS layar penuh bila pemilik sudah mengunggahnya.
  Future<void> _showQrisIfAvailable() async {
    final settings = ref.read(settingsProvider);
    if (settings.qrisImagePath.isEmpty) return;
    final file = File(settings.qrisImagePath);
    if (!file.existsSync()) return;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              automaticallyImplyLeading: false,
              title: Text(AppLocalizations.of(dialogContext)!.qrisShowAction),
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.file(file, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Nomor referensi opsional. Mengembalikan null bila dialog dibatalkan.
  Future<String?> _askPaymentReference() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-payment-reference-dialog'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(l10n.paymentReferenceLabel),
        content: SizedBox(
          width: 360,
          child: TextField(
            key: const Key('payment-reference-field'),
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.paymentReferenceHint,
              helperText: l10n.paymentReferenceHelper,
              helperMaxLines: 2,
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<PaymentSelection?> _showPaymentMethodDialog() async {
    final transaction = PosTransaction.create(
      id: '',
      items: _cart,
      taxRate: _taxRate / 100,
      discount: _discount,
    );
    return PaymentDialog.show(context, total: transaction.total);
  }
}
