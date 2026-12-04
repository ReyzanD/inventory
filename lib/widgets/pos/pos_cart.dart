import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../widgets/currency_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';
import 'package:toastification/toastification.dart';

class POSCart extends StatefulWidget {
  final List<PosTransactionItem> cart;
  final double taxRate;
  final double discount;
  final Function(List<PosTransactionItem>) onCartChanged;
  final Function(double) onTaxRateChanged;
  final Function(double) onDiscountChanged;
  final Function() onProcessTransaction;

  /// Lebar panel. Di ponsel panel ditampilkan penuh di bottom sheet, sehingga
  /// lebarnya null (mengikuti parent).
  final double? width;

  const POSCart({
    super.key,
    required this.cart,
    required this.taxRate,
    required this.discount,
    required this.onCartChanged,
    required this.onTaxRateChanged,
    required this.onDiscountChanged,
    required this.onProcessTransaction,
    this.width = 400,
  });

  @override
  State<POSCart> createState() => _POSCartState();
}

class _POSCartState extends State<POSCart> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtotal = widget.cart.fold(
      0.0,
      (sum, item) => sum + item.totalItemPrice,
    );
    final taxAmount = subtotal * (widget.taxRate / 100);
    final total = subtotal + taxAmount - widget.discount;

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A3F3C) : Colors.grey[50],
        border: Border(
          left: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey[300]!.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Cart header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.cart, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)?.cart ?? 'Cart',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.cart.length} ${AppLocalizations.of(context)?.items ?? 'item'}${widget.cart.length != 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (widget.cart.isNotEmpty)
                  IconButton(
                    icon: Icon(AppIcons.delete, color: Colors.white),
                    onPressed: () {
                      widget.onCartChanged([]);
                      final localizations = AppLocalizations.of(context);
                      toastification.show(
                        context: context,
                        type: ToastificationType.info,
                        style: ToastificationStyle.fillColored,
                        title: Text(
                          localizations?.cartCleared ?? 'Cart cleared',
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
                    },
                    tooltip: 'Clear Cart',
                  ),
              ],
            ),
          ),
          // Cart items
          Expanded(
            child: widget.cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.emptyCart,
                          size: 80,
                          color: isDark ? Colors.white54 : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)?.emptyCart ??
                              'Empty Cart',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(
                                context,
                              )?.addProductsToStartTransaction ??
                              'Add products to start transaction',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white60 : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.cart.length,
                    itemBuilder: (context, index) {
                      final item = widget.cart[index];
                      return _buildCartItem(context, item, index);
                    },
                  ),
          ),
          // Cart summary and checkout
          if (widget.cart.isNotEmpty) ...[
            Divider(height: 1),
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildReceiptSummary(context, subtotal, taxAmount, total),
                  const SizedBox(height: 16),
                  _buildTaxDiscountFields(),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: widget.onProcessTransaction,
                      icon: Icon(AppIcons.processTransaction, size: 24),
                      label: Text(
                        AppLocalizations.of(
                              context,
                            )?.processTransactionButton ??
                            'PROCESS TRANSACTION',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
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
          autoCloseDuration: Duration(seconds: 3),
          showProgressBar: true,
          closeButtonShowType: CloseButtonShowType.always,
          closeOnClick: true,
          pauseOnHover: true,
          dragToClose: true,
          applyBlurEffect: true,
        );
        // Store undo callback in a variable for potential future use
        // Note: toastification doesn't support actions, so we'll show a simple message
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(AppIcons.delete, color: Colors.white, size: 24),
      ),
      child: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isDark ? Color(0xFF2F4542) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.15)
                    : Colors.grey[200]!,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  AppIcons.product,
                  color: Theme.of(context).primaryColor,
                  size: 24,
                ),
              ),
              title: Text(
                item.productName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          CurrencyUtils.formatRupiah(item.unitPrice),
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                        Text(
                          ' × ${item.quantity}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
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
                width: 120,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RupiahText(
                      amount: item.totalItemPrice,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Decrement button
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                final newCart = List<PosTransactionItem>.from(
                                  widget.cart,
                                );
                                if (item.quantity > 1) {
                                  // Reduce quantity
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
                                  // Remove item if quantity would be 0
                                  newCart.removeAt(index);
                                }
                                widget.onCartChanged(newCart);
                              },
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: Icon(
                                  Icons.remove,
                                  size: 13,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Quantity display
                        Container(
                          constraints: BoxConstraints(minWidth: 24),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${item.quantity}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Increment button
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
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
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: Icon(
                                  Icons.add,
                                  size: 13,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        // Delete button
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

  Widget _buildReceiptSummary(
    BuildContext context,
    double subtotal,
    double taxAmount,
    double total,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey[300]!,
        ),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            AppLocalizations.of(context)?.subtotal ?? 'Subtotal',
            subtotal,
          ),
          if (widget.taxRate > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              '${AppLocalizations.of(context)?.tax ?? 'Tax'} (${widget.taxRate.toStringAsFixed(1)}%)',
              taxAmount,
              isSecondary: true,
            ),
          ],
          if (widget.discount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              AppLocalizations.of(context)?.discount ?? 'Discount',
              -widget.discount,
              isSecondary: true,
              isDiscount: true,
            ),
          ],
          const Divider(height: 24),
          _buildSummaryRow(
            AppLocalizations.of(context)?.total ?? 'TOTAL',
            total,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isSecondary = false,
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                color: isDark
                    ? (isSecondary ? Colors.white60 : Colors.white70)
                    : (isSecondary ? Colors.grey[600] : Colors.grey[800]),
              ),
            ),
            RupiahText(
              amount: amount,
              style: TextStyle(
                fontSize: isTotal ? 18 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                color: isDiscount
                    ? Colors.red[600]
                    : isTotal
                    ? Theme.of(context).primaryColor
                    : (isDark ? Colors.white : Colors.grey[800]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaxDiscountFields() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      labelText:
                          AppLocalizations.of(context)?.taxPercent ?? 'Tax (%)',
                      labelStyle: TextStyle(
                        color: isDark ? Colors.white70 : null,
                      ),
                      hintText: '0',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        AppIcons.money,
                        size: 20,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: isDark ? Color(0xFF2F4542) : Colors.white,
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      final parsed = double.tryParse(value);
                      widget.onTaxRateChanged(parsed ?? 0.0);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      labelText:
                          AppLocalizations.of(context)?.discountRupiah ??
                          'Discount (Rp)',
                      labelStyle: TextStyle(
                        color: isDark ? Colors.white70 : null,
                      ),
                      hintText: '0',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        AppIcons.money,
                        size: 20,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: isDark ? Color(0xFF2F4542) : Colors.white,
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) {
                      final parsed = double.tryParse(value);
                      widget.onDiscountChanged(parsed ?? 0.0);
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
