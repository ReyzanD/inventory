import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/pos_transaction.dart';
import '../services/local_database_service.dart';
import '../utils/currency_utils.dart';
import '../widgets/currency_widgets.dart';
import '../providers/inventory_provider.dart';
import '../utils/error_handler.dart';
import '../utils/unit_converter.dart';
import 'package:intl/intl.dart';
import '../widgets/shell/shell_models.dart';
import '../widgets/security/owner_pin_dialog.dart';
import '../widgets/transaction_history/transaction_adjustment_actions.dart';
import '../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class PosTransactionListScreen extends StatefulWidget {
  const PosTransactionListScreen({super.key});

  @override
  State<PosTransactionListScreen> createState() =>
      _PosTransactionListScreenState();
}

class _PosTransactionListScreenState extends State<PosTransactionListScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;
  List<PosTransaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final posService = await _databaseService.posTransactionService;
      final transactions = await posService.getAllPosTransactions();
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = ErrorHandler.getUserFriendlyMessage(e);
        _isLoading = false;
      });
    }
  }

  Future<void> _undoTransaction(PosTransaction transaction) async {
    // Penghapusan transaksi mengembalikan stok, jadi hanya pemilik yang boleh
    // melakukannya. PIN diminta lewat dialog yang sama di semua tempat.
    final confirmed = await confirmTransactionDeletion(
      context,
      transactionLabel: _transactionLabel(transaction),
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

      // Reload transactions
      await _loadTransactions();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.transactionCancelled ??
                  'Transaksi berhasil dibatalkan',
            ),
            backgroundColor: context.appColors.warning,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.failedCancelTransaction ??
            'Gagal membatalkan transaksi',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageHeader(
        title: l10n?.posTransactionListTitle ?? 'Daftar Transaksi POS',
        subtitle:
            l10n?.posTransactionListSubtitle ??
            'Penjualan yang tercatat di perangkat ini.',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTransactions,
            tooltip: l10n?.reloadTooltip ?? 'Muat ulang',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: context.appColors.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: TextStyle(color: context.appColors.danger),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadTransactions,
                    child: Text(l10n?.tryAgain ?? 'Coba Lagi'),
                  ),
                ],
              ),
            )
          : _transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.noTransactionsYet ?? 'Belum ada transaksi',
                    style: TextStyle(
                      fontSize: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadTransactions,
              child: ListView.builder(
                itemCount: _transactions.length,
                padding: const EdgeInsets.all(20),
                itemBuilder: (context, index) {
                  final transaction = _transactions[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: _buildTransactionCard(
                        context,
                        transaction,
                        index,
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  /// Nomor urut yang dilihat pengguna: transaksi terlama = #1.
  /// Daftar dari database diurutkan tanggal terbaru lebih dulu.
  String _transactionLabel(PosTransaction transaction) {
    final index = _transactions.indexOf(transaction);
    if (index < 0) {
      return AppLocalizations.of(context)?.thisTransactionLabel ?? 'ini';
    }
    return '#${_transactions.length - index}';
  }

  String _transactionSummary(PosTransaction transaction) {
    final l10n = AppLocalizations.of(context);
    if (transaction.items.isEmpty) {
      return l10n?.transactionSummaryEmpty ?? 'Tanpa barang';
    }
    final shown = transaction.items.take(2).map((item) {
      return item.quantity > 1
          ? '${item.productName} ×${item.quantity}'
          : item.productName;
    });
    final remaining = transaction.items.length - 2;
    final suffix = remaining > 0
        ? ' ${l10n?.transactionSummaryOtherItems('$remaining') ?? '+$remaining barang lain'}'
        : '';
    return shown.join(', ') + suffix;
  }

  /// "Lain-lain" too vague in a payment column, so spell out what it means.
  String _paymentLabel(PosTransaction transaction) {
    return transaction.paymentMethod == PaymentMethod.other
        ? (AppLocalizations.of(context)?.otherPaymentLabel ??
              'Pembayaran lain')
        : transaction.paymentMethodName;
  }

  Widget _buildTransactionCard(
    BuildContext context,
    PosTransaction transaction,
    int index,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final number = _transactions.length - index;
    final date = DateFormat(
      'dd/MM/yyyy · HH:mm',
    ).format(transaction.transactionDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: isDark ? theme.colorScheme.surface : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: InkWell(
        onTap: () => _showTransactionDetails(transaction),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appColors.accentSurface,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.receipt_long,
                  size: 19,
                  color: context.appColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#$number',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.appColors.accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _transactionSummary(transaction),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$date · ${_paymentLabel(transaction)} · '
                      '${AppLocalizations.of(context)?.transactionItemsCount('${transaction.items.length}') ?? '${transaction.items.length} barang'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: _tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  RupiahText(
                    amount: transaction.total,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      decoration: transaction.isVoided
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (transaction.status != TransactionStatus.completed)
                    Text(
                      transaction.isVoided ? 'VOID' : 'REFUND',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
              PopupMenuButton<String>(
                tooltip:
                    AppLocalizations.of(context)?.transactionMenuTooltip ??
                    'Aksi transaksi',
                onSelected: (value) async {
                  if (value == 'void' || value == 'refund') {
                    final changed = await showVoidRefundFlow(
                      context,
                      transaction,
                    );
                    if (changed) await _loadTransactions();
                  } else if (value == 'delete') {
                    await _undoTransaction(transaction);
                  }
                },
                itemBuilder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return [
                    PopupMenuItem(
                      value: 'void',
                      child: Text(l10n?.voidLabel ?? 'Void'),
                    ),
                    PopupMenuItem(
                      value: 'refund',
                      child: Text(l10n?.refundLabel ?? 'Refund'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        l10n?.deletePermanentlyMenuItem ??
                            'Hapus permanen (perlu PIN)',
                      ),
                    ),
                  ];
                },
                icon: const Icon(Icons.more_vert, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(PosTransaction transaction) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
    showDialog(
      context: context,
      builder: (context) => Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          // Get inventory items used in this transaction
          final Map<String, Map<String, dynamic>> inventoryChanges = {};

          for (final item in transaction.items) {
            try {
              // Find product to get components
              final product = inventoryProvider.products.firstWhere(
                (p) => p.id == item.productId,
              );

              // For each component, calculate how much was used
              for (final component in product.components) {
                try {
                  final inventoryItem = inventoryProvider.getInventoryItemById(
                    component.inventoryItemId,
                  );

                  if (inventoryItem == null) {
                    // Inventory item not found, skip this component
                    continue;
                  }

                  // Validate component quantity
                  if (component.quantityNeeded <= 0) {
                    continue;
                  }

                  // Calculate total quantity needed for all units sold
                  final totalQuantityNeeded =
                      component.quantityNeeded * item.quantity;

                  // Calculate amount in inventory unit using proper unit conversion
                  final conversionFactor = UnitConverter.getConversionFactor(
                    inventoryItem.unit,
                    component.unit,
                  );

                  // Validate conversion factor
                  if (conversionFactor <= 0) {
                    // Invalid conversion, skip this component
                    continue;
                  }

                  final amountInInventoryUnit =
                      totalQuantityNeeded / conversionFactor;

                  // Validate calculated amount
                  if (amountInInventoryUnit.isNaN ||
                      amountInInventoryUnit.isInfinite) {
                    continue;
                  }

                  // Add to inventory changes map (group by inventoryItemId)
                  if (inventoryChanges.containsKey(component.inventoryItemId)) {
                    inventoryChanges[component.inventoryItemId]!['amount'] +=
                        amountInInventoryUnit;
                  } else {
                    inventoryChanges[component.inventoryItemId] = {
                      'name': inventoryItem.name,
                      'unit': inventoryItem.unit,
                      'amount': amountInInventoryUnit,
                    };
                  }
                } catch (e) {
                  // Error processing component, skip and continue
                  continue;
                }
              }
            } catch (e) {
              // Product not found, skip this transaction item
              continue;
            }
          }

          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              constraints: const BoxConstraints(maxWidth: 560, maxHeight: 700),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)?.transactionDetailTitle(
                              _transactionLabel(transaction),
                            ) ??
                            'Detail Transaksi ${_transactionLabel(transaction)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    AppLocalizations.of(context)?.transactionNoLabel ??
                        'No. Transaksi',
                    _transactionLabel(transaction),
                  ),
                  _buildDetailRow(
                    AppLocalizations.of(context)?.dateLabel ?? 'Tanggal',
                    dateFormat.format(transaction.transactionDate),
                  ),
                  _buildDetailRow(
                    AppLocalizations.of(context)?.paymentMethodLabel ??
                        'Metode Pembayaran',
                    _paymentLabel(transaction),
                  ),
                  const Divider(),
                  const SizedBox(height: 8),
                  // Products sold section
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.appColors.infoSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.appColors.info),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shopping_cart,
                              size: 18,
                              color: context.appColors.info,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)?.productsSoldLabel ??
                                  'Produk yang Dijual:',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: context.appColors.info,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 150),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: transaction.items.length,
                            itemBuilder: (context, index) {
                              final item = transaction.items[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${item.quantity}x @ ${CurrencyUtils.formatRupiah(item.unitPrice)}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                              fontFeatures: _tabularFigures,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      CurrencyUtils.formatRupiah(
                                        item.totalItemPrice,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: _tabularFigures,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Inventory items used section
                  if (inventoryChanges.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.appColors.warningSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.appColors.warning),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.inventory_2,
                                size: 18,
                                color: context.appColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${AppLocalizations.of(context)?.inventoryItemsUsed ?? 'Item Inventory yang Digunakan'}:',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: context.appColors.warning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 150),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: inventoryChanges.length,
                              itemBuilder: (context, index) {
                                final entry = inventoryChanges.entries
                                    .elementAt(index);
                                final change = entry.value;
                                final amount = change['amount'] as double;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.remove_circle_outline,
                                        size: 18,
                                        color: context.appColors.danger,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              change['name'] as String,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              AppLocalizations.of(context)
                                                      ?.usedFromInventoryLabel ??
                                                  'Digunakan dari inventory',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '-${CurrencyUtils.formatQuantity(amount)} ${change['unit']}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: context.appColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    AppLocalizations.of(context)?.subtotal ?? 'Subtotal',
                    CurrencyUtils.formatRupiah(transaction.subtotal),
                  ),
                  if (transaction.tax > 0)
                    _buildDetailRow(
                      AppLocalizations.of(context)?.tax ?? 'Pajak',
                      CurrencyUtils.formatRupiah(transaction.tax),
                    ),
                  if (transaction.discount > 0)
                    _buildDetailRow(
                      AppLocalizations.of(context)?.discount ?? 'Diskon',
                      '-${CurrencyUtils.formatRupiah(transaction.discount)}',
                    ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    (AppLocalizations.of(context)?.total ?? 'Total')
                        .toUpperCase(),
                    CurrencyUtils.formatRupiah(transaction.total),
                    isTotal: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 40,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            AppLocalizations.of(context)?.close ?? 'Tutup',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 40,
                        child: TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _undoTransaction(transaction);
                          },
                          icon: const Icon(Icons.undo, size: 18),
                          label: Text(
                            AppLocalizations.of(context)
                                    ?.deleteTransactionAction ??
                                'Hapus Transaksi',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: context.appColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isTotal ? 18 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                color: isTotal
                    ? context.appColors.accent
                    : theme.colorScheme.onSurface,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
