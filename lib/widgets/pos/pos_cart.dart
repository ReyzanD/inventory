import 'package:flutter/material.dart';
import '../../models/pos_transaction.dart';
import '../../widgets/currency_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_icons.dart';
import '../../utils/currency_utils.dart';

class POSCart extends StatefulWidget {
  final List<PosTransactionItem> cart;
  final double taxRate;
  final double discount;
  final Function(List<PosTransactionItem>) onCartChanged;
  final Function(double) onTaxRateChanged;
  final Function(double) onDiscountChanged;
  final Function() onProcessTransaction;

  const POSCart({
    required this.cart,
    required this.taxRate,
    required this.discount,
    required this.onCartChanged,
    required this.onTaxRateChanged,
    required this.onDiscountChanged,
    required this.onProcessTransaction,
  });

  @override
  _POSCartState createState() => _POSCartState();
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
      width: 400,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        border: Border(
          left: BorderSide(color: Colors.grey[300]!.withOpacity(0.5), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
                  color: Theme.of(context).primaryColor.withOpacity(0.3),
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
                          'Keranjang',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.cart.length} item${widget.cart.length != 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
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
                      final removedItems = List<PosTransactionItem>.from(
                        widget.cart,
                      );
                      widget.onCartChanged([]);
                      final localizations = AppLocalizations.of(context);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              localizations?.cartCleared ?? 'Cart cleared',
                            ),
                            action: SnackBarAction(
                              label: 'UNDO',
                              onPressed: () {
                                widget.onCartChanged(removedItems);
                              },
                            ),
                          ),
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
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Keranjang Kosong',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tambahkan produk untuk memulai transaksi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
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
                        'PROSES TRANSAKSI',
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
        final newCart = List<PosTransactionItem>.from(widget.cart);
        final removed = newCart.removeAt(index);
        widget.onCartChanged(newCart);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${removed.productName} dihapus'),
              action: SnackBarAction(
                label: 'UNDO',
                onPressed: () {
                  final restored = List<PosTransactionItem>.from(newCart);
                  restored.insert(index, removed);
                  widget.onCartChanged(restored);
                },
              ),
            ),
          );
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
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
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
              color: Theme.of(context).primaryColor.withOpacity(0.1),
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
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Text(
                  CurrencyUtils.formatRupiah(item.unitPrice),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  ' × ${item.quantity}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RupiahText(
                amount: item.totalItemPrice,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              IconButton(
                icon: Icon(AppIcons.delete, size: 18, color: Colors.red[300]),
                onPressed: () {
                  final newCart = List<PosTransactionItem>.from(widget.cart);
                  newCart.removeAt(index);
                  widget.onCartChanged(newCart);
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Hapus',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptSummary(
    BuildContext context,
    double subtotal,
    double taxAmount,
    double total,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildSummaryRow('Subtotal', subtotal),
          if (widget.taxRate > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Pajak (${widget.taxRate.toStringAsFixed(1)}%)',
              taxAmount,
              isSecondary: true,
            ),
          ],
          if (widget.discount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Diskon',
              -widget.discount,
              isSecondary: true,
              isDiscount: true,
            ),
          ],
          const Divider(height: 24),
          _buildSummaryRow('TOTAL', total, isTotal: true),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isSecondary ? Colors.grey[600] : Colors.grey[800],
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
                : Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildTaxDiscountFields() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Pajak (%)',
                  hintText: '0',
                  prefixIcon: Icon(AppIcons.money, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  widget.onTaxRateChanged(parsed ?? 0.0);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Diskon (Rp)',
                  hintText: '0',
                  prefixIcon: Icon(AppIcons.money, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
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
  }
}

