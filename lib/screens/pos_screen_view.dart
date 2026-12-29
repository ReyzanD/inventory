part of 'pos_screen.dart';

extension _PosViewOps on _POSScreenState {
  Widget _buildActionGroup(bool showLabels) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeaderAction(
            key: const Key('pos-manual-sale-button'),
            icon: Icons.add_shopping_cart_outlined,
            label: l10n.posActionManualSale,
            tooltip: l10n.manualSaleTooltip,
            showLabel: showLabels,
            onPressed: _addManualSaleItem,
          ),
          const SizedBox(width: 3),
          _buildHeaderAction(
            key: const Key('pos-manual-expense-button'),
            icon: Icons.price_change_outlined,
            label: l10n.posActionExpense,
            tooltip: l10n.manualExpenseTooltip,
            showLabel: showLabels,
            onPressed: _addManualExpense,
          ),
          const SizedBox(width: 3),
          _buildHeaderAction(
            key: const Key('pos-transaction-list-button'),
            icon: Icons.receipt_long,
            label: l10n.posActionHistory,
            tooltip: l10n.transactionList,
            showLabel: showLabels,
            onPressed: _openTransactionList,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAction({
    required Key key,
    required IconData icon,
    required String label,
    required String tooltip,
    required bool showLabel,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    final iconWidget = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon, size: 18);
    if (showLabel) {
      return Tooltip(
        message: tooltip,
        child: TextButton.icon(
          key: key,
          onPressed: onPressed,
          icon: iconWidget,
          label: Text(label),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      );
    }
    return Tooltip(
      message: tooltip,
      child: IconButton(
        key: key,
        onPressed: onPressed,
        icon: iconWidget,
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
    );
  }

  Widget _buildShiftNotStartedBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF3B2F12)
        : const Color(0xFFFFF8E1);
    final borderColor = isDark
        ? const Color(0xFF8C6D1F)
        : const Color(0xFFFFD54F);
    final foreground = isDark
        ? const Color(0xFFFFE082)
        : const Color(0xFF795500);

    return Container(
      key: const Key('pos-shift-not-started-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  l10n.shiftNotStartedBannerTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.shiftNotStartedBannerBody,
                  style: theme.textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonalIcon(
            key: const Key('pos-banner-start-shift-button'),
            onPressed: _startShift,
            icon: const Icon(Icons.lock_open, size: 16),
            label: Text(l10n.startShiftNowAction),
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              backgroundColor: isDark
                  ? const Color(0xFF5C4716)
                  : const Color(0xFFFFECB3),
              foregroundColor: foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartPanel({
    required bool checkoutEnabled,
    double? width,
    VoidCallback? onCheckout,
    StateSetter? setSheetState,
  }) {
    void refreshSheet() => setSheetState?.call(() {});
    final settings = ref.read(settingsProvider);
    final discountPresets = DiscountPreset.decode(settings.discountPresets);

    return POSCart(
      discountPresets: discountPresets,
      onDiscountPreset: (preset, amount) async {
        if (preset.requiresPin) {
          final approved = await confirmOwnerPin(
            context,
            title: AppLocalizations.of(context)!.discountPresetsTitle,
            description: preset.label,
          );
          if (!approved) return;
        }
        _updateState(() {
          _discount = amount;
        });
        refreshSheet();
      },
      width: width,
      checkoutEnabled: checkoutEnabled,
      onShiftRequired: onCheckout ?? _processTransaction,
      onAddManualItem: () async {
        await _addManualSaleItem();
        refreshSheet();
      },
      cart: _cart,
      taxRate: _taxRate,
      discount: _discount,
      onCartChanged: (newCart) {
        _updateState(() {
          _cart = newCart;
        });
        refreshSheet();
      },
      onTaxRateChanged: (newTaxRate) async {
        _updateState(() {
          _taxRate = newTaxRate;
        });
        refreshSheet();
        await _posPreferences.saveLastTaxRate(newTaxRate);
      },
      onDiscountChanged: (newDiscount) {
        _updateState(() {
          _discount = newDiscount;
        });
        refreshSheet();
      },
      onProcessTransaction: onCheckout ?? _processTransaction,
      onHoldBill: () async {
        await _holdCurrentBill();
        refreshSheet();
      },
      onOpenBills: () async {
        await _showOpenBills();
        refreshSheet();
      },
      openBillCount: _openBills.length,
    );
  }

  Widget _buildMobileCartBar(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final subtotal = _cart.fold(0.0, (sum, item) => sum + item.totalItemPrice);
    final total = subtotal + subtotal * (_taxRate / 100) - _discount;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.posItemsCount(_cart.length.toString()),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    CurrencyUtils.formatRupiah(total),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.appColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('pos-mobile-open-bills'),
              tooltip: _openBills.isEmpty
                  ? localizations.openBillsLabel
                  : localizations.billsOpenCount(_openBills.length.toString()),
              onPressed: _showOpenBills,
              icon: Badge(
                isLabelVisible: _openBills.isNotEmpty,
                label: Text('${_openBills.length}'),
                child: const Icon(Icons.receipt_long),
              ),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              onPressed: _showCartSheet,
              icon: Icon(AppIcons.cart),
              label: Text(localizations.cart),
            ),
          ],
        ),
      ),
    );
  }

  void _showCartSheet() {
    final checkoutEnabled = ref.read(settingsProvider).shiftStartedAtMillis > 0;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.9,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: ScaffoldMessenger(
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    resizeToAvoidBottomInset: false,
                    body: _buildCartPanel(
                      checkoutEnabled: checkoutEnabled,
                      width: double.infinity,
                      setSheetState: setSheetState,
                      onCheckout: () {
                        Navigator.of(context).pop();
                        _processTransaction();
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
