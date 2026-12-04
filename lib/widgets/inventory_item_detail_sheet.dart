import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../services/audit_service.dart';
import '../utils/currency_utils.dart';
import 'package:intl/intl.dart';

class InventoryItemDetailSheet extends StatefulWidget {
  final InventoryItem item;

  const InventoryItemDetailSheet({super.key, required this.item});

  @override
  State<InventoryItemDetailSheet> createState() =>
      _InventoryItemDetailSheetState();
}

class _ProductUsageSummary {
  final String productName;
  final double totalQuantity;
  final double totalValue;

  _ProductUsageSummary({
    required this.productName,
    required this.totalQuantity,
    required this.totalValue,
  });
}

class _InventoryItemDetailSheetState extends State<InventoryItemDetailSheet> {
  final AuditService _auditService = AuditService();
  List<InventoryTransaction> _allTransactions = [];
  List<InventoryTransaction> _filteredTransactions = [];
  List<_ProductUsageSummary> _productUsageSummary = [];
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
      setState(() {
        _allTransactions = transactions;
        _filteredTransactions = transactions;
        _isLoading = false;
      });
      _calculateProductUsageSummary();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading transactions: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _applyDateFilter() {
    if (_startDate == null || _endDate == null) {
      setState(() {
        _filteredTransactions = _allTransactions;
        _hasDateFilter = false;
      });
      _calculateProductUsageSummary();
      return;
    }

    setState(() {
      _filteredTransactions = _allTransactions.where((transaction) {
        return transaction.timestamp.isAfter(
              _startDate!.subtract(Duration(days: 1)),
            ) &&
            transaction.timestamp.isBefore(_endDate!.add(Duration(days: 1)));
      }).toList();
      _hasDateFilter = true;
    });
    _calculateProductUsageSummary();
  }

  void _calculateProductUsageSummary() {
    // Filter only deduction transactions (those that use inventory)
    final deductionTransactions = _filteredTransactions
        .where((t) => t.type == TransactionType.deduction)
        .toList();

    // Group by product name from transaction reason
    final Map<String, double> productUsage = {};

    for (final transaction in deductionTransactions) {
      String? productName;

      // Parse reason to extract product name
      // Format: "Used in product: [ProductName]"
      if (transaction.reason != null && transaction.reason!.isNotEmpty) {
        if (transaction.reason!.startsWith('Used in product: ')) {
          productName = transaction.reason!
              .substring('Used in product: '.length)
              .trim();
        } else {
          // Fallback: use reason as product name if format doesn't match
          productName = transaction.reason;
        }
      } else {
        // If no reason, use a default name
        productName = 'Unknown Product';
      }

      // Sum quantities by product
      productUsage[productName!] =
          (productUsage[productName] ?? 0.0) + transaction.quantity;
    }

    // Convert to summary list
    _productUsageSummary = productUsage.entries.map((entry) {
      return _ProductUsageSummary(
        productName: entry.key,
        totalQuantity: entry.value,
        totalValue: entry.value * widget.item.costPerUnit,
      );
    }).toList();

    // Sort by quantity (descending)
    _productUsageSummary.sort(
      (a, b) => b.totalQuantity.compareTo(a.totalQuantity),
    );
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _hasDateFilter = false;
      _filteredTransactions = _allTransactions;
    });
    _calculateProductUsageSummary();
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
    return _filteredTransactions
        .where((t) => t.type == TransactionType.addition)
        .fold(0.0, (sum, t) => sum + t.quantity);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.name,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[850],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${CurrencyUtils.formatQuantity(widget.item.quantity)} ${widget.item.unit}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Divider(),
              // Date filter section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selectDateRange,
                        icon: Icon(Icons.calendar_today, size: 18),
                        label: Text(
                          _hasDateFilter
                              ? '${dateFormat.format(_startDate!)} - ${dateFormat.format(_endDate!)}'
                              : 'Filter by Date',
                        ),
                      ),
                    ),
                    if (_hasDateFilter) ...[
                      SizedBox(width: 8),
                      IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: _clearDateFilter,
                        tooltip: 'Clear filter',
                      ),
                    ],
                  ],
                ),
              ),
              // Statistics section
              Container(
                margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _hasDateFilter
                                ? 'Statistics (Filtered Period)'
                                : 'Statistics (All Time)',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'Total Added',
                                  value:
                                      '${_calculateTotalAdded().toStringAsFixed(2)} ${widget.item.unit}',
                                  valueAmount: _calculateTotalValueAdded(),
                                  color: Colors.green,
                                  icon: Icons.add_circle,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  label: 'Total Reduced',
                                  value:
                                      '${_calculateTotalReduced().toStringAsFixed(2)} ${widget.item.unit}',
                                  valueAmount: _calculateTotalValueReduced(),
                                  color: Colors.red,
                                  icon: Icons.remove_circle,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Current Inventory Value:',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                Text(
                                  CurrencyUtils.formatRupiah(
                                    widget.item.quantity *
                                        widget.item.costPerUnit,
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance_wallet,
                                      size: 18,
                                      color: Colors.blue[700],
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      _hasDateFilter
                                          ? 'Total Cost (Filtered Period):'
                                          : 'Total Cost All Time:',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  CurrencyUtils.formatRupiah(
                                    _calculateTotalValueAdded(),
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              // Product usage summary header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Product Usage Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[850],
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '(${_productUsageSummary.length} products)',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // Product usage list
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _productUsageSummary.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No product usage found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'This inventory item has not been used in any products yet',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_hasDateFilter)
                              Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: TextButton(
                                  onPressed: _clearDateFilter,
                                  child: Text('Clear date filter'),
                                ),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _productUsageSummary.length,
                        itemBuilder: (context, index) {
                          final summary = _productUsageSummary[index];
                          return _ProductUsageItem(
                            summary: summary,
                            unit: widget.item.unit,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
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
    return Container(
      padding: EdgeInsets.all(12),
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
              SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            CurrencyUtils.formatRupiah(valueAmount),
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _ProductUsageItem extends StatelessWidget {
  final _ProductUsageSummary summary;
  final String unit;

  const _ProductUsageItem({required this.summary, required this.unit});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.inventory_2, color: Colors.red, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.productName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[850],
                  ),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.remove_circle_outline,
                      size: 16,
                      color: Colors.red,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '${summary.totalQuantity.toStringAsFixed(2)} $unit',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[850],
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Total Value',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
