import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../services/audit_service.dart';
import '../services/cost_history_service.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/currency_utils.dart';
import 'package:intl/intl.dart';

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

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final transactions = await _auditService.getTransactionsByItemId(
        widget.item.id,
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
          content: Text('Gagal memuat riwayat: ${e.toString()}'),
          backgroundColor: Colors.red,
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
      final value = quantity * widget.item.costPerUnit;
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
          label: 'Stok awal',
          totalQuantity: initialStock,
          totalValue: initialStock * widget.item.costPerUnit,
          isAddition: true,
        );
      }
    }

    _usageSummary = summary.values.toList()
      ..sort((a, b) => b.totalValue.compareTo(a.totalValue));
  }

  String _localizedReason(String? reason) {
    if (reason == null || reason.trim().isEmpty) {
      return 'Penyesuaian stok';
    }
    if (reason.startsWith('Used in product: ')) {
      return reason.substring('Used in product: '.length).trim();
    }
    switch (reason) {
      case 'Item added to inventory':
        return 'Stok awal ditambahkan';
      case 'Item updated':
        return 'Stok diperbarui';
      case 'Item deleted from inventory':
        return 'Bahan dihapus';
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
    final initial = widget.item.quantity + totalReduced;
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
    return _calculateTotalAdded() * widget.item.costPerUnit;
  }

  double _calculateTotalValueReduced() {
    return _calculateTotalReduced() * widget.item.costPerUnit;
  }

  @override
  Widget build(BuildContext context) {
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
                        widget.item.name,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${CurrencyUtils.formatQuantity(widget.item.quantity)} ${widget.item.unit}',
                        style: TextStyle(fontSize: 15, color: subtitleColor),
                      ),
                      if (widget.supplierName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Supplier: ${widget.supplierName}',
                          key: const Key('detail-supplier-name'),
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
                  tooltip: 'Tutup',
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
                        _PriceHistory(itemId: widget.item.id),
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
                                      : 'Filter Tanggal',
                                ),
                              ),
                            ),
                            if (_hasDateFilter) ...[
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: _clearDateFilter,
                                tooltip: 'Hapus filter',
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
                                    ? 'Statistik (Periode Terpilih)'
                                    : 'Statistik (Semua Waktu)',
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
                                      label: 'Total Ditambahkan',
                                      value:
                                          '${_calculateTotalAdded().toStringAsFixed(2)} ${widget.item.unit}',
                                      valueAmount: _calculateTotalValueAdded(),
                                      color: Colors.green,
                                      icon: Icons.add_circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _StatCard(
                                      label: 'Total Dikurangi',
                                      value:
                                          '${_calculateTotalReduced().toStringAsFixed(2)} ${widget.item.unit}',
                                      valueAmount:
                                          _calculateTotalValueReduced(),
                                      color: Colors.red,
                                      icon: Icons.remove_circle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                label: 'Nilai Inventori Saat Ini:',
                                value: CurrencyUtils.formatRupiah(
                                  widget.item.quantity *
                                      widget.item.costPerUnit,
                                ),
                                color: theme.colorScheme.primary,
                                background: theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                icon: Icons.inventory_2_outlined,
                              ),
                              const SizedBox(height: 12),
                              _InfoRow(
                                label: _hasDateFilter
                                    ? 'Total Biaya (Periode Terpilih):'
                                    : 'Total Biaya Sepanjang Waktu:',
                                value: CurrencyUtils.formatRupiah(
                                  _calculateTotalValueAdded(),
                                ),
                                color: Colors.blue[700]!,
                                background: Colors.blue.withValues(alpha: 0.1),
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
                              'Riwayat Perubahan & Pemakaian',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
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
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada riwayat perubahan atau pemakaian',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: subtitleColor,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 4),
                                Text(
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
                                      child: const Text('Hapus filter tanggal'),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        else
                          ..._usageSummary.map(
                            (summary) => _UsageItem(
                              summary: summary,
                              unit: widget.item.unit,
                            ),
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
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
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
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyUtils.formatRupiah(valueAmount),
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = summary.isAddition ? Colors.green : Colors.red;
    final titleColor = isDark ? Colors.grey[100] : Colors.grey[850];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[50],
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
                  '${summary.isAddition ? '+' : '-'}${summary.totalQuantity.toStringAsFixed(2)} $unit',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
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
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Total Nilai',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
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
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        Text(
                          CurrencyUtils.formatRupiah(point.unitCost),
                          style: theme.textTheme.bodySmall,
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
