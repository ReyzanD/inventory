import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../models/discount_preset.dart';
import '../../widgets/currency_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import '../../utils/rupiah_input_formatter.dart';
import 'package:toastification/toastification.dart';

class POSCart extends StatefulWidget {
  final List<PosTransactionItem> cart;
  final double taxRate;
  final double discount;
  final Function(List<PosTransactionItem>) onCartChanged;
  final Function(double) onTaxRateChanged;
  final Function(double) onDiscountChanged;
  final Function() onProcessTransaction;

  /// Menahan keranjang saat ini sebagai open bill. Null berarti fitur tidak
  /// tersedia di layar pemanggil.
  final VoidCallback? onHoldBill;

  /// Membuka daftar open bill untuk dilanjutkan.
  final VoidCallback? onOpenBills;

  /// Jumlah open bill yang tersimpan, untuk badge di tombol.
  final int openBillCount;

  /// Lebar panel. Di ponsel panel ditampilkan penuh di bottom sheet, sehingga
  /// lebarnya null (mengikuti parent).
  final double? width;

  /// Checkout hanya aktif setelah shift dibuka, supaya penjualan selalu masuk
  /// ke rekap kasir.
  final bool checkoutEnabled;

  /// Dipanggil saat kasir menekan tombol bayar tetapi shift belum dimulai.
  /// Bila null, tombol bayar tetap nonaktif saat [checkoutEnabled] false.
  final VoidCallback? onShiftRequired;

  /// Membuka dialog input item penjualan manual/kustom.
  final VoidCallback? onAddManualItem;

  /// Preset diskon dari pengaturan pemilik.
  final List<DiscountPreset> discountPresets;

  /// Dipakai bila preset butuh PIN atau perlu dicatat. Bila null, diskon
  /// langsung dipakai.
  final Future<void> Function(DiscountPreset preset, double amount)?
  onDiscountPreset;

  const POSCart({
    super.key,
    required this.cart,
    required this.taxRate,
    required this.discount,
    required this.onCartChanged,
    required this.onTaxRateChanged,
    required this.onDiscountChanged,
    required this.onProcessTransaction,
    this.onHoldBill,
    this.onOpenBills,
    this.openBillCount = 0,
    this.width = 400,
    this.checkoutEnabled = true,
    this.onShiftRequired,
    this.onAddManualItem,
    this.discountPresets = const [],
    this.onDiscountPreset,
  });

  @override
  State<POSCart> createState() => _POSCartState();
}

class _POSCartState extends State<POSCart> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF16211F) : Colors.white;
    final borderColor = theme.colorScheme.outlineVariant.withValues(alpha: 0.5);

    final subtotal = widget.cart.fold(
      0.0,
      (sum, item) => sum + item.totalItemPrice,
    );
    final taxAmount = subtotal * (widget.taxRate / 100);
    final total = subtotal + taxAmount - widget.discount;
    final isEmpty = widget.cart.isEmpty;

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        color: surface,
        border: Border(left: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context, borderColor),
          Expanded(
            child: isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                    itemCount: widget.cart.length,
                    itemBuilder: (context, index) {
                      return _buildCartItem(context, widget.cart[index], index);
                    },
                  ),
          ),
          _buildFooter(context, subtotal, taxAmount, total, borderColor),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color borderColor) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final count = widget.cart.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              AppIcons.cart,
              size: 18,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.cart ?? 'Cart',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$count ${l10n?.items ?? 'item'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onAddManualItem != null)
            Tooltip(
              message: l10n?.manualSaleTooltip ?? 'Item manual / kustom',
              child: IconButton(
                key: const Key('pos-cart-manual-sale-button'),
                onPressed: widget.onAddManualItem,
                icon: const Icon(Icons.add_circle_outline, size: 19),
                color: theme.colorScheme.primary,
                visualDensity: VisualDensity.compact,
              ),
            ),
          if (count > 0)
            Tooltip(
              message: l10n?.cartCleared ?? 'Kosongkan keranjang',
              child: IconButton(
                onPressed: () {
                  widget.onCartChanged([]);
                  toastification.show(
                    context: context,
                    type: ToastificationType.info,
                    style: ToastificationStyle.fillColored,
                    title: Text(l10n?.cartCleared ?? 'Cart cleared'),
                    alignment: Alignment.topRight,
                    autoCloseDuration: const Duration(seconds: 3),
                    showProgressBar: true,
                    closeButtonShowType: CloseButtonShowType.always,
                    closeOnClick: true,
                    pauseOnHover: true,
                    dragToClose: true,
                    applyBlurEffect: true,
                  );
                },
                icon: const Icon(Icons.delete_outline, size: 19),
                color: theme.colorScheme.onSurfaceVariant,
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              AppIcons.emptyCart,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 14),
            Text(
              l10n?.emptyCart ?? 'Empty Cart',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n?.addProductsToStartTransaction ??
                  'Add products to start transaction',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Totals and the pay button are always docked to the bottom of the pane so
  /// they never move or disappear while items are added.
  Widget _buildFooter(
    BuildContext context,
    double subtotal,
    double taxAmount,
    double total,
    Color borderColor,
  ) {
    final l10n = AppLocalizations.of(context);
    final isEmpty = widget.cart.isEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isEmpty) ...[
            _buildSummaryRow(context, l10n?.subtotal ?? 'Subtotal', subtotal),
            if (widget.taxRate > 0) ...[
              const SizedBox(height: 6),
              _buildSummaryRow(
                context,
                '${l10n?.tax ?? 'Tax'} (${widget.taxRate.toStringAsFixed(1)}%)',
                taxAmount,
                isSecondary: true,
              ),
            ],
            if (widget.discount > 0) ...[
              const SizedBox(height: 6),
              _buildSummaryRow(
                context,
                l10n?.discount ?? 'Discount',
                -widget.discount,
                isSecondary: true,
                isDiscount: true,
              ),
            ],
            const SizedBox(height: 10),
            _buildTaxDiscountFields(),
            const SizedBox(height: 12),
          ],
          if (widget.onHoldBill != null || widget.onOpenBills != null) ...[
            _buildBillActions(context, isEmpty),
            const SizedBox(height: 12),
          ],
          _buildSummaryRow(
            context,
            l10n?.total ?? 'TOTAL',
            isEmpty ? 0 : total,
            isTotal: true,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: isEmpty
                  ? null
                  : (widget.checkoutEnabled
                        ? widget.onProcessTransaction
                        : widget.onShiftRequired),
              icon: Icon(AppIcons.processTransaction, size: 20),
              label: Text(
                l10n?.processTransactionButton ?? 'PROCESS TRANSACTION',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          if (!widget.checkoutEnabled) ...[
            const SizedBox(height: 8),
            Text(
              l10n?.shiftRequiredBeforeSale ??
                  'Start a shift before completing a transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Tombol tahan keranjang (open bill) dan buka daftar bill yang ditahan.
  Widget _buildBillActions(BuildContext context, bool isEmpty) {
    final hasHold = widget.onHoldBill != null;
    final hasOpen = widget.onOpenBills != null;
    final openLabel = widget.openBillCount > 0
        ? 'Bill (${widget.openBillCount})'
        : 'Bill Terbuka';

    return Row(
      children: [
        if (hasHold)
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('pos-hold-bill'),
              onPressed: isEmpty ? null : widget.onHoldBill,
              icon: const Icon(Icons.pause_circle_outline, size: 18),
              label: const Text(
                'Tahan Bill',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        if (hasHold && hasOpen) const SizedBox(width: 8),
        if (hasOpen)
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('pos-open-bills'),
              onPressed: widget.onOpenBills,
              icon: const Icon(Icons.receipt_long, size: 18),
              label: Text(
                openLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    double amount, {
    bool isSecondary = false,
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        RupiahText(
          amount: amount,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: isTotal ? 20 : 13.5,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isDiscount
                ? const Color(0xFFEF4444)
                : isTotal
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildTaxDiscountFields() {
    final theme = Theme.of(context);
    final subtotal = widget.cart.fold(
      0.0,
      (sum, item) => sum + item.totalItemPrice,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
      children: [
        Expanded(
          child: TextField(
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              labelText: AppLocalizations.of(context)?.taxPercent ?? 'Tax (%)',
              hintText: '0',
              prefixIcon: Icon(AppIcons.money, size: 16),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
              widget.onTaxRateChanged(parsed ?? 0.0);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              labelText:
                  AppLocalizations.of(context)?.discountRupiah ??
                  'Discount (Rp)',
              hintText: '0',
              prefixIcon: Icon(AppIcons.money, size: 16),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 32,
                minHeight: 32,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: const [RupiahInputFormatter()],
            onChanged: (value) {
              final parsed = CurrencyUtils.tryParseRupiah(value);
              widget.onDiscountChanged(parsed ?? 0.0);
            },
          ),
        ),
        ],
      ),
      if (widget.discountPresets.isNotEmpty) ...[
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final preset in widget.discountPresets)
              ActionChip(
                label: Text(
                  preset.label,
                  style: const TextStyle(fontSize: 11.5),
                ),
                onPressed: () async {
                  final amount = preset.amountFor(subtotal);
                  final handler = widget.onDiscountPreset;
                  if (handler != null) {
                    await handler(preset, amount);
                  } else {
                    widget.onDiscountChanged(amount);
                  }
                },
              ),
          ],
        ),
      ],
    ]);
  }

  Widget _buildCartItem(
    BuildContext context,
    PosTransactionItem item,
    int index,
  ) {
    return Dismissible(
      key: Key(item.productId + index.toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) async {
        await Future.delayed(const Duration(milliseconds: 50));
        if (!context.mounted) return;
        final newCart = List<PosTransactionItem>.from(widget.cart);
        final removed = newCart.removeAt(index);
        widget.onCartChanged(newCart);
        final localizations = AppLocalizations.of(context);
        toastification.show(
          context: context,
          type: ToastificationType.info,
          style: ToastificationStyle.fillColored,
          title: Text(localizations?.remove ?? 'Removed'),
          description: Text(
            '${removed.productName} ${localizations?.remove ?? 'removed'}',
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: const Duration(seconds: 3),
          showProgressBar: true,
          closeButtonShowType: CloseButtonShowType.always,
          closeOnClick: true,
          pauseOnHover: true,
          dragToClose: true,
          applyBlurEffect: true,
        );
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(AppIcons.delete, color: Colors.white, size: 24),
      ),
      child: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final theme = Theme.of(context);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F2F2C) : const Color(0xFFF7F9F8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
            child: ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  AppIcons.product,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.productName,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (item.productId.startsWith('manual_')) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppLocalizations.of(context)?.manualSaleBadge ??
                            'Manual',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${CurrencyUtils.formatRupiah(item.unitPrice)} × ${item.quantity}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                    if (item.addOnNames.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: item.addOnNames.map((addOnName) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '+ $addOnName',
                              style: TextStyle(
                                fontSize: 10,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              trailing: SizedBox(
                width: 112,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ListTile membatasi tinggi trailing (40 px saat dense),
                    // jadi harga dan tombol qty harus muat tanpa jarak ekstra;
                    // jarak 4 px membuat baris meluap di sebagian font Linux.
                    RupiahText(
                      amount: item.totalItemPrice,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        height: 1.1,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildQuantityButton(
                          context,
                          icon: Icons.remove,
                          onTap: () {
                            final newCart = List<PosTransactionItem>.from(
                              widget.cart,
                            );
                            if (item.quantity > 1) {
                              newCart[index] = PosTransactionItem(
                                productId: item.productId,
                                productName: item.productName,
                                quantity: item.quantity - 1,
                                unitPrice: item.unitPrice,
                                totalItemPrice:
                                    item.unitPrice * (item.quantity - 1),
                                variantId: item.variantId,
                                variantName: item.variantName,
                                addOnIds: item.addOnIds,
                                addOnNames: item.addOnNames,
                              );
                            } else {
                              newCart.removeAt(index);
                            }
                            widget.onCartChanged(newCart);
                          },
                        ),
                        const SizedBox(width: 4),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            '${item.quantity}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 4),
                        _buildQuantityButton(
                          context,
                          icon: Icons.add,
                          onTap: () {
                            final newCart = List<PosTransactionItem>.from(
                              widget.cart,
                            );
                            newCart[index] = PosTransactionItem(
                              productId: item.productId,
                              productName: item.productName,
                              quantity: item.quantity + 1,
                              unitPrice: item.unitPrice,
                              totalItemPrice:
                                  item.unitPrice * (item.quantity + 1),
                              variantId: item.variantId,
                              variantName: item.variantName,
                              addOnIds: item.addOnIds,
                              addOnNames: item.addOnNames,
                            );
                            widget.onCartChanged(newCart);
                          },
                        ),
                        const SizedBox(width: 2),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              final newCart = List<PosTransactionItem>.from(
                                widget.cart,
                              );
                              newCart.removeAt(index);
                              widget.onCartChanged(newCart);
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: Icon(
                                AppIcons.delete,
                                size: 14,
                                color: Colors.red[300],
                              ),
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
        },
      ),
    );
  }

  Widget _buildQuantityButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.grey.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(
            icon,
            size: 13,
            color: isDark ? Colors.white70 : Colors.grey[700],
          ),
        ),
      ),
    );
  }
}
