import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../models/inventory_transaction.dart';
import '../services/audit_service.dart';
import '../services/cost_history_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';
import '../utils/unit_format.dart';
import 'package:intl/intl.dart';
import '../themes/app_colors.dart';
import '../screens/pos_screen.dart';
import '../services/barcode_service.dart';
import '../services/inventory_barcode_service.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

class InventoryItemDetailSheet extends StatefulWidget {
  final InventoryItem item;

  /// Nama supplier item ini, bila sudah dikaitkan ke salah satu supplier.
  final String? supplierName;

  const InventoryItemDetailSheet({
    super.key,
    required this.item,
    this.supplierName,
  });

  @override
  State<InventoryItemDetailSheet> createState() =>
      _InventoryItemDetailSheetState();
}

class _UsageSummary {
  final String label;
  final double totalQuantity;
  final double totalValue;
  final bool isAddition;

  _UsageSummary({
    required this.label,
    required this.totalQuantity,
    required this.totalValue,
    required this.isAddition,
  });
}

class _InventoryItemDetailSheetState extends State<InventoryItemDetailSheet> {
  final AuditService _auditService = AuditService();
  List<InventoryTransaction> _allTransactions = [];
  List<InventoryTransaction> _filteredTransactions = [];
  List<_UsageSummary> _usageSummary = [];
  bool _isLoading = true;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _hasDateFilter = false;
  late InventoryItem _item;
  String? _barcode;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _loadTransactions();
    _loadBarcode();
  }

  Future<void> _loadBarcode() async {
    try {
      final barcode = await InventoryBarcodeService().barcodeFor(_item.id);
      if (!mounted) return;
      setState(() => _barcode = barcode);
    } catch (e) {
      debugPrint('Detail item: gagal memuat barcode: $e');
    }
  }

  /// Tutup detail lalu buka POS dengan item ini di keranjang.
  void _sellNow() {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute(
        builder: (_) => POSScreen(initialInventoryItem: _item),
      ),
    );
  }

  Future<void> _editBarcode() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: _barcode ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.inventorySetBarcodeAction ?? 'Atur barcode'),
        content: TextField(
          key: const Key('inventory-barcode-field'),
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText:
                l10n?.inventoryBarcodeHint ?? 'Masukkan atau pindai barcode',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            key: const Key('inventory-barcode-save'),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || !mounted) return;

    final barcode = result.trim();
    final service = InventoryBarcodeService();
    String? conflictName;
    try {
      if (barcode.isNotEmpty) {
        final product = await BarcodeService().findProductByBarcode(barcode);
        if (product != null && product.id != _item.id) {
          conflictName = product.name;
        } else {
          final otherId = await service.itemIdForBarcode(barcode);
          if (otherId != null && otherId != _item.id) {
            if (!mounted) return;
            conflictName =
                Provider.of<InventoryProvider>(
                  context,
                  listen: false,
                ).getInventoryItemById(otherId)?.name ??
                otherId;
          }
        }
      }
      if (conflictName != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.inventoryBarcodeInUse(conflictName) ??
                  'Barcode sudah dipakai: $conflictName',
            ),
            backgroundColor: context.appColors.danger,
          ),
        );
        return;
      }
      await service.setBarcode(_item.id, barcode);
      if (!mounted) return;
      setState(() => _barcode = barcode.isEmpty ? null : barcode);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.inventoryBarcodeSaved ?? 'Barcode disimpan'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: context.appColors.danger,
        ),
      );
    }
  }

  /// Ambil angka stok terbaru dari provider supaya jumlah dan nilai di sheet
  /// sama dengan baris di tabel Inventori.
  void _refreshItem() {
    try {
      final live = Provider.of<InventoryProvider>(
        context,
        listen: false,
      ).getInventoryItemById(_item.id);
      if (live != null) _item = live;
    } catch (_) {
      // Provider tidak tersedia (mis. pratinjau): pakai item yang diberikan.
    }
  }

  Future<void> _loadTransactions() async {
    _refreshItem();
    setState(() {
      _isLoading = true;
    });

    try {
      final transactions = await _auditService.getTransactionsByItemId(
        _item.id,
      );
      if (!mounted) return;
      setState(() {
        _allTransactions = transactions;
        _filteredTransactions = transactions;
        _isLoading = false;
      });
      _calculateUsageSummary();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.historyLoadError(e.toString()) ??
                'Gagal memuat riwayat: ${e.toString()}',
          ),
          backgroundColor: context.appColors.danger,
        ),
      );
    }
  }

  void _applyDateFilter() {
    if (_startDate == null || _endDate == null) {
      setState(() {
        _filteredTransactions = _allTransactions;
        _hasDateFilter = false;
      });
      _calculateUsageSummary();
      return;
    }

    setState(() {
      _filteredTransactions = _allTransactions.where((transaction) {
        return transaction.timestamp.isAfter(
              _startDate!.subtract(const Duration(days: 1)),
            ) &&
            transaction.timestamp.isBefore(
              _endDate!.add(const Duration(days: 1)),
            );
      }).toList();
      _hasDateFilter = true;
    });
    _calculateUsageSummary();
  }

  void _calculateUsageSummary() {
    final Map<String, _UsageSummary> summary = {};

    for (final transaction in _filteredTransactions) {
      if (transaction.type == TransactionType.transfer) continue;
      final isAddition = transaction.type == TransactionType.addition;
      final label = _localizedReason(transaction.reason);
      final key = '$label|$isAddition';

      final quantity = transaction.quantity;
      final value = quantity * _item.costPerUnit;
      final existing = summary[key];

      summary[key] = existing == null
          ? _UsageSummary(
              label: label,
              totalQuantity: quantity,
              totalValue: value,
              isAddition: isAddition,
            )
          : _UsageSummary(
              label: label,
              totalQuantity: existing.totalQuantity + quantity,
              totalValue: existing.totalValue + value,
              isAddition: isAddition,
            );
    }

    // Item lama bisa saja tidak memiliki transaksi stok awal. Tampilkan stok
    // awal yang tersisa di riwayat agar nilai inventori tidak terlihat seperti
    // berasal dari nol.
    if (!_hasDateFilter) {
      final initialStock = _initialStockQuantity();
      if (initialStock > 0) {
        summary['Stok awal|true'] = _UsageSummary(
          label: AppLocalizations.of(context)?.initialStockLabel ?? 'Stok awal',
          totalQuantity: initialStock,
          totalValue: initialStock * _item.costPerUnit,
          isAddition: true,
        );
      }
    }

    _usageSummary = summary.values.toList()
      ..sort((a, b) => b.totalValue.compareTo(a.totalValue));
  }

  String _localizedReason(String? reason) {
    final l10n = AppLocalizations.of(context);
    if (reason == null || reason.trim().isEmpty) {
      return l10n?.stockAdjustmentReason ?? 'Penyesuaian stok';
    }
    if (reason.startsWith('Used in product: ')) {
      return reason.substring('Used in product: '.length).trim();
    }
    switch (reason) {
      case 'Item added to inventory':
        return l10n?.initialStockAddedReason ?? 'Stok awal ditambahkan';
      case 'Item updated':
        return l10n?.stockUpdatedReason ?? 'Stok diperbarui';
      case 'Item deleted from inventory':
        return l10n?.itemDeletedFromInventoryReason ?? 'Bahan dihapus';
      default:
        return reason;
    }
  }

  /// Perkiraan stok awal untuk item yang dibuat sebelum audit trail aktif.
  ///
  /// Hanya dipakai bila tidak ada satu pun transaksi penambahan, sehingga item
  /// baru yang sudah tercatat tidak dihitung dua kali.
  double _initialStockQuantity() {
    final hasAddition = _allTransactions.any(
      (t) => t.type == TransactionType.addition,
    );
    if (hasAddition) return 0;

    final totalReduced = _allTransactions
        .where((t) => t.type == TransactionType.deduction)
        .fold(0.0, (sum, t) => sum + t.quantity);
    final initial = _item.quantity + totalReduced;
    return initial > 0 ? initial : 0;
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _hasDateFilter = false;
      _filteredTransactions = _allTransactions;
    });
    _calculateUsageSummary();
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _applyDateFilter();
    }
  }

  double _calculateTotalAdded() {
    final fromTransactions = _filteredTransactions
        .where((t) => t.type == TransactionType.addition)
        .fold(0.0, (sum, t) => sum + t.quantity);
    return fromTransactions + (_hasDateFilter ? 0 : _initialStockQuantity());
  }

  double _calculateTotalReduced() {
    return _filteredTransactions
        .where((t) => t.type == TransactionType.deduction)
        .fold(0.0, (sum, t) => sum + t.quantity);
  }

  double _calculateTotalValueAdded() {
    return _calculateTotalAdded() * _item.costPerUnit;
  }

  double _calculateTotalValueReduced() {
    return _calculateTotalReduced() * _item.costPerUnit;
  }

  @override
  Widget build(BuildContext context) {
    _refreshItem();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('dd/MM/yyyy');
    final titleColor = isDark ? Colors.grey[100] : Colors.grey[850];
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Material(
      color: theme.dialogTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _item.name,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyUtils.formatQuantity(_item.quantity)} '
                        '${formatUnitLabel(_item.unit)}',
                        key: const Key('detail-stock-line'),
                        style: TextStyle(
                          fontSize: 15,
                          color: subtitleColor,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                      if (widget.supplierName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n?.supplierLabel(widget.supplierName!) ??
                              'Supplier: ${widget.supplierName}',
                          key: const Key('detail-supplier-name'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                      if (_barcode != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n?.inventoryBarcodeLabel(_barcode!) ??
                              'Barcode: $_barcode',
                          key: const Key('detail-barcode-line'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n?.close ?? 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: _isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if ((_item.sellingPricePerUnit ?? 0) > 0)
                              FilledButton.icon(
                                key: const Key('inventory-detail-sell-now'),
                                onPressed: _sellNow,
                                icon: const Icon(
                                  Icons.point_of_sale_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  l10n?.inventorySellNowAction ?? 'Jual sekarang',
                                ),
                              ),
                            OutlinedButton.icon(
                              key: const Key('inventory-detail-set-barcode'),
                              onPressed: _editBarcode,
                              icon: const Icon(
                                Icons.qr_code_2,
                                size: 18,
                              ),
                              label: Text(
                                l10n?.inventorySetBarcodeAction ??
                                    'Atur barcode',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _PriceHistory(itemId: _item.id),
                        const SizedBox(height: 8),
                        // Date filter section
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _selectDateRange,
                                icon: const Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                ),
                                label: Text(
                                  _hasDateFilter
                                      ? '${dateFormat.format(_startDate!)} - ${dateFormat.format(_endDate!)}'
                                      : (l10n?.dateFilterLabel ??
                                            'Filter Tanggal'),
                                ),
                              ),
                            ),
                            if (_hasDateFilter) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: _clearDateFilter,
                                tooltip:
                                    l10n?.clearFilterShort ?? 'Hapus filter',
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Statistics section
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[850] : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _hasDateFilter
                                    ? (l10n?.statsSelectedPeriod ??
                                          'Statistik (Periode Terpilih)')
                                    : (l10n?.statsAllTime ??
                                          'Statistik (Semua Waktu)'),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.grey[300]
                                      : Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _StatCard(
                                      label:
                                          l10n?.totalAddedLabel ??
                                          'Total Ditambahkan',
                                      value:
                                          '${CurrencyUtils.formatQuantity(_calculateTotalAdded())} '
                                          '${formatUnitLabel(_item.unit)}',
                                      valueAmount: _calculateTotalValueAdded(),
                                      color: context.appColors.success,
                                      icon: Icons.add_circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatCard(
                                      label:
                                          l10n?.totalReducedLabel ??
                                          'Total Dikurangi',
                                      value:
                                          '${CurrencyUtils.formatQuantity(_calculateTotalReduced())} '
                                          '${formatUnitLabel(_item.unit)}',
                                      valueAmount:
                                          _calculateTotalValueReduced(),
                                      color: context.appColors.danger,
                                      icon: Icons.remove_circle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                key: const Key('detail-stock-value'),
                                label:
                                    l10n?.currentInventoryValueLabel ??
                                    'Nilai Inventori Saat Ini:',
                                value: CurrencyUtils.formatRupiah(
                                  _item.quantity * _item.costPerUnit,
                                ),
                                color: context.appColors.accent,
                                background: context.appColors.accentSurface,
                                icon: Icons.inventory_2_outlined,
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                label: _hasDateFilter
                                    ? (l10n?.totalCostSelectedPeriod ??
                                          'Total Biaya (Periode Terpilih):')
                                    : (l10n?.totalCostAllTime ??
                                          'Total Biaya Sepanjang Waktu:'),
                                value: CurrencyUtils.formatRupiah(
                                  _calculateTotalValueAdded(),
                                ),
                                color: context.appColors.info,
                                background: context.appColors.infoSurface,
                                icon: Icons.account_balance_wallet,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // History & usage header
                        Row(
                          children: [
                            Text(
                              l10n?.historyAndUsageTitle ??
                                  'Riwayat Perubahan & Pemakaian',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n?.historyCountNotes(
                                    '${_usageSummary.length}',
                                  ) ??
                                  '(${_usageSummary.length} catatan)',
                              style: TextStyle(
                                fontSize: 13,
                                color: subtitleColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_usageSummary.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 56,
                                  color: context.appColors.muted,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n?.noHistoryTitle ??
                                      'Belum ada riwayat perubahan atau pemakaian',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: subtitleColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n?.noHistoryBody ??
                                      'Bahan ini belum pernah digunakan dalam produk atau disesuaikan stoknya.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (_hasDateFilter)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: TextButton(
                                      onPressed: _clearDateFilter,
                                      child: Text(
                                        l10n?.clearDateFilterButton ??
                                            'Hapus filter tanggal',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        else
                          ..._usageSummary.map(
                            (summary) =>
                                _UsageItem(summary: summary, unit: _item.unit),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color background;
  final IconData icon;

  const _InfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.background,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final double valueAmount;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.valueAmount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
              fontFeatures: _tabularFigures,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyUtils.formatRupiah(valueAmount),
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
              fontFeatures: _tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageItem extends StatelessWidget {
  final _UsageSummary summary;
  final String unit;

  const _UsageItem({required this.summary, required this.unit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final color = summary.isAddition ? colors.success : colors.danger;
    final titleColor = colors.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              summary.isAddition
                  ? Icons.add_circle_outline
                  : Icons.remove_circle_outline,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.isAddition ? '+' : '-'}'
                  '${CurrencyUtils.formatQuantity(summary.totalQuantity)} '
                  '${formatUnitLabel(unit)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyUtils.formatRupiah(summary.totalValue),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                  fontFeatures: _tabularFigures,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n?.totalValue ?? 'Total Nilai',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Riwayat harga beli terakhir untuk satu bahan.
///
/// Hanya tampil bila sudah ada catatan restock, supaya bahan baru tidak
/// menampilkan kotak kosong.
class _PriceHistory extends StatelessWidget {
  final String itemId;

  const _PriceHistory({required this.itemId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: CostHistoryService().historyFor(itemId, limit: 5),
      builder: (context, snapshot) {
        final history = snapshot.data ?? const [];
        if (history.isEmpty) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.costTrendTitle ??
                      'Riwayat harga beli',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 4),
                for (final point in history)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormat('dd/MM/yyyy').format(point.purchasedAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: _tabularFigures,
                            ),
                          ),
                        ),
                        Text(
                          CurrencyUtils.formatRupiah(point.unitCost),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFeatures: _tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
