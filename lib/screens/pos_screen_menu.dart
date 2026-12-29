part of 'pos_screen.dart';

extension _PosMenuOps on _POSScreenState {
  void _openTransactionList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PosTransactionListScreen()),
    );
  }

  /// Isi keranjang dari transaksi terakhir supaya pesanan rutin tidak perlu
  /// dimasukkan ulang. Kasir tetap bisa mengubah item sebelum membayar.
  Future<void> _repeatLastTransaction() async {
    final l10n = AppLocalizations.of(context)!;
    PosTransaction? last;
    try {
      final service = await _databaseService.posTransactionService;
      last = await service.getLastPosTransaction();
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
      return;
    }
    if (!mounted) return;
    if (last == null || last.items.isEmpty) {
      ErrorHandler.showInfoToast(context, l10n.noPreviousTransaction);
      return;
    }
    final repeated = last;

    if (_cart.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.replaceCartTitle),
          content: Text(
            l10n.replaceCartBody(
              _cart.length.toString(),
              l10n.repeatLastTransaction,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.replaceAction),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    _updateState(() {
      _cart = List<PosTransactionItem>.from(repeated.items);
      // Transaksi menyimpan nominal pajak, bukan persentasenya.
      _taxRate = repeated.subtotal > 0
          ? (repeated.tax / repeated.subtotal) * 100
          : 0.0;
      _discount = repeated.discount;
    });
    ErrorHandler.showInfoToast(
      context,
      l10n.lastTransactionRepeated(
        (repeated.orderNumber ?? repeated.id).toString(),
      ),
    );
  }

  Widget _buildOverflowMenu(
    AppLocalizations l10n, {
    required bool hasScanner,
    required bool compactHeader,
  }) {
    final colors = context.appColors;
    return PopupMenuButton<String>(
      key: const Key('pos-overflow-menu'),
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.moreOptions,
      onSelected: _handleOverflowAction,
      itemBuilder: (context) => [
        if (compactHeader) ...[
          PopupMenuItem(
            value: 'manualSale',
            child: _menuRow(
              Icons.add_shopping_cart_outlined,
              l10n.manualSaleTooltip,
            ),
          ),
          PopupMenuItem(
            value: 'manualExpense',
            child: _menuRow(
              Icons.price_change_outlined,
              l10n.manualExpenseTooltip,
            ),
          ),
          PopupMenuItem(
            value: 'history',
            child: _menuRow(Icons.receipt_long, l10n.transactionList),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          key: const Key('pos-menu-repeat-last'),
          value: 'repeatLast',
          child: _menuRow(Icons.replay, l10n.repeatLastTransaction),
        ),
        if (hasScanner)
          PopupMenuItem(
            value: 'scan',
            child: _menuRow(Icons.qr_code_scanner, l10n.scanBarcode),
          ),
        // Impor dan ekspor adalah aksi sekunder: selalu di menu overflow.
        PopupMenuItem(
          key: const Key('pos-menu-import'),
          value: 'import',
          enabled: !_isImporting,
          child: _menuRow(Icons.download, l10n.importProducts),
        ),
        PopupMenuItem(
          key: const Key('pos-menu-export'),
          value: 'export',
          enabled: !_isExporting,
          child: _menuRow(AppIcons.export, l10n.exportTransactionsTooltip),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'refresh',
          child: _menuRow(Icons.refresh, l10n.refreshProducts),
        ),
        PopupMenuItem(
          value: 'sync',
          child: _menuRow(Icons.sync, l10n.syncWithInventory),
        ),
        PopupMenuItem(
          value: 'clear',
          child: _menuRow(
            Icons.delete_sweep,
            l10n.clearAllProductsMenu,
            color: colors.danger,
          ),
        ),
      ],
    );
  }

  Widget _menuRow(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(text, style: color == null ? null : TextStyle(color: color)),
      ],
    );
  }

  Future<void> _handleOverflowAction(String value) async {
    final l10n = AppLocalizations.of(context)!;
    if (value == 'manualSale') {
      await _addManualSaleItem();
      return;
    }
    if (value == 'manualExpense') {
      await _addManualExpense();
      return;
    }
    if (value == 'history') {
      _openTransactionList();
      return;
    }
    if (value == 'repeatLast') {
      await _repeatLastTransaction();
      return;
    }
    if (value == 'import') {
      if (!_isImporting) await _importProducts();
      return;
    }
    if (value == 'export') {
      if (!_isExporting) await _exportTransactions();
      return;
    }
    if (value == 'scan') {
      await _handleBarcodeScan();
      return;
    }

    final posProvider = Provider.of<PosProductProvider>(context, listen: false);

    if (value == 'refresh') {
      _refreshProducts();
      ErrorHandler.showInfoToast(context, l10n.posProductsRefreshed);
    } else if (value == 'sync') {
      try {
        await posProvider.syncWithInventory();
        if (!mounted) return;
        ErrorHandler.showSuccessSnackBar(context, l10n.posProductsSynced);
      } catch (e) {
        if (!mounted) return;
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: '${l10n.failedToSync} $e',
        );
      }
    } else if (value == 'clear') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.clearAllProducts),
          content: Text(
            '${l10n.clearAllProductsConfirmation} ${l10n.clearAllProductsDescription}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.clearAll,
                style: TextStyle(color: context.appColors.danger),
              ),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        try {
          await posProvider.clearProducts();
          if (!mounted) return;
          ErrorHandler.showSuccessSnackBar(context, l10n.allPosProductsCleared);
        } catch (e) {
          if (!mounted) return;
          ErrorHandler.showErrorSnackBar(
            context,
            e,
            customMessage: '${l10n.failedToClear} $e',
          );
        }
      }
    }
  }
}
