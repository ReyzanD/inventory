import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/local_database_service.dart';
import '../utils/currency_utils.dart';
import '../utils/app_icons.dart';
import '../utils/error_handler.dart';
import 'add_edit_expense_screen.dart';
import '../widgets/shell/shell_models.dart';
import 'package:intl/intl.dart';

class ExpenseManagementScreen extends StatefulWidget {
  const ExpenseManagementScreen({super.key});

  @override
  State<ExpenseManagementScreen> createState() => _ExpenseManagementScreenState();
}

class _ExpenseManagementScreenState extends State<ExpenseManagementScreen> {
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  List<Expense> _expenses = [];
  List<Expense> _filteredExpenses = [];

  /// Nama item inventori per ID, supaya pengeluaran hasil pembelian stok bisa
  /// ditelusuri ke bahannya (bukan cuma teks deskripsi).
  Map<String, String> _inventoryNames = const {};
  bool _isLoading = true;
  ExpenseCategory? _selectedCategory;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final expenseService = await _databaseService.expenseService;
      final expenses = await expenseService.getAllExpenses();

      Map<String, String> names = const {};
      try {
        final items = await _databaseService.getAllInventoryItems();
        names = {for (final item in items) item.id: item.name};
      } catch (_) {
        // Tanpa daftar item, pengeluaran tetap ditampilkan tanpa label bahan.
      }

      if (!mounted) return;
      setState(() {
        _expenses = expenses;
        _inventoryNames = names;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Failed to load expenses',
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredExpenses = _expenses.where((expense) {
        // Category filter
        if (_selectedCategory != null &&
            expense.category != _selectedCategory) {
          return false;
        }

        // Date range filter
        if (_startDate != null && expense.expenseDate.isBefore(_startDate!)) {
          return false;
        }
        if (_endDate != null &&
            expense.expenseDate.isAfter(_endDate!.add(Duration(days: 1)))) {
          return false;
        }

        return true;
      }).toList();
    });
  }

  Future<void> _addExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditExpenseScreen()),
    );

    if (result == true) {
      _loadExpenses();
    }
  }

  Future<void> _editExpense(Expense expense) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditExpenseScreen(expense: expense),
      ),
    );

    if (result == true) {
      _loadExpenses();
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengeluaran'),
        content: Text(
          'Apakah Anda yakin ingin menghapus pengeluaran "${expense.description}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final expenseService = await _databaseService.expenseService;
        await expenseService.deleteExpense(expense.id);
        _loadExpenses();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pengeluaran berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: 'Failed to delete expense',
        );
      }
    }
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
        _applyFilters();
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _startDate = null;
      _endDate = null;
      _applyFilters();
    });
  }

  double _getTotalFilteredExpenses() {
    return _filteredExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.rent:
        return Colors.blue;
      case ExpenseCategory.utilities:
        return Colors.orange;
      case ExpenseCategory.salary:
        return Colors.green;
      case ExpenseCategory.supplies:
        return Colors.purple;
      case ExpenseCategory.marketing:
        return Colors.pink;
      case ExpenseCategory.maintenance:
        return Colors.brown;
      case ExpenseCategory.transportation:
        return Colors.teal;
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Teks sekunder harus memakai warna skema, bukan abu-abu tetap: abu-abu
    // gelap menghilang di atas kartu gelap tema malam.
    final secondaryText = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: PageHeader(
        title: 'Pengeluaran',
        subtitle: 'Biaya operasional toko per kategori dan periode.',
        actions: [
          IconButton(
            icon: Icon(AppIcons.filter),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => _buildFilterSheet(),
              );
            },
            tooltip: 'Filter',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Summary card
                if (_filteredExpenses.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1D3330)
                          : theme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pengeluaran',
                          style: TextStyle(
                            fontSize: 14,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyUtils.formatRupiah(
                            _getTotalFilteredExpenses(),
                          ),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            // Hijau tua menghilang di tema malam; pakai nada
                            // terang yang sama dengan tabel produk.
                            color: isDark
                                ? const Color(0xFF6EE7B7)
                                : theme.primaryColor,
                          ),
                        ),
                        if (_startDate != null ||
                            _endDate != null ||
                            _selectedCategory != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                if (_startDate != null || _endDate != null)
                                  Chip(
                                    label: Text(
                                      '${_startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : 'Awal'} - ${_endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : 'Akhir'}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    onDeleted: () {
                                      setState(() {
                                        _startDate = null;
                                        _endDate = null;
                                        _applyFilters();
                                      });
                                    },
                                  ),
                                if (_selectedCategory != null)
                                  Chip(
                                    label: Text(
                                      _selectedCategory!.name,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    onDeleted: () {
                                      setState(() {
                                        _selectedCategory = null;
                                        _applyFilters();
                                      });
                                    },
                                  ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _clearFilters,
                                  child: const Text('Hapus Filter'),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                // Expenses list
                Expanded(
                  child: _filteredExpenses.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                AppIcons.empty,
                                size: 64,
                                color: secondaryText,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Tidak ada pengeluaran',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredExpenses.length,
                          itemBuilder: (context, index) {
                            final expense = _filteredExpenses[index];
                            final linkedName = expense.inventoryItemId == null
                                ? null
                                : _inventoryNames[expense.inventoryItemId!];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: _getCategoryColor(
                                      expense.category,
                                    ).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    AppIcons.money,
                                    color: _getCategoryColor(expense.category),
                                  ),
                                ),
                                title: Text(
                                  expense.description,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      expense.categoryName,
                                      style: TextStyle(
                                        color: _getCategoryColor(
                                          expense.category,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Text(
                                          expense.formattedDate,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: secondaryText,
                                          ),
                                        ),
                                        if (expense.inventoryItemId != null) ...[
                                          Text(
                                            ' · ',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: secondaryText,
                                            ),
                                          ),
                                          Icon(
                                            Icons.inventory_2_outlined,
                                            size: 12,
                                            color: secondaryText,
                                          ),
                                          const SizedBox(width: 3),
                                          Flexible(
                                            child: Tooltip(
                                              message: linkedName != null
                                                  ? 'Pengeluaran untuk pembelian stok "$linkedName"'
                                                  : 'Item inventori terkait sudah dihapus',
                                              child: Text(
                                                linkedName ?? 'bahan dihapus',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: secondaryText,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (expense.notes != null &&
                                        expense.notes!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          expense.notes!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: secondaryText,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: SizedBox(
                                  height: 48,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          CurrencyUtils.formatRupiah(
                                            expense.amount,
                                          ),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? const Color(0xFFFCA5A5)
                                                : Colors.red,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: Icon(AppIcons.edit, size: 16),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                              minWidth: 28,
                                              minHeight: 28,
                                            ),
                                            onPressed: () =>
                                                _editExpense(expense),
                                            tooltip: 'Edit',
                                          ),
                                          IconButton(
                                            icon: Icon(
                                              AppIcons.delete,
                                              size: 16,
                                              color: isDark
                                                  ? const Color(0xFFFCA5A5)
                                                  : Colors.red,
                                            ),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                              minWidth: 28,
                                              minHeight: 28,
                                            ),
                                            onPressed: () =>
                                                _deleteExpense(expense),
                                            tooltip: 'Hapus',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        tooltip: 'Tambah Pengeluaran',
        child: Icon(AppIcons.add),
      ),
    );
  }

  Widget _buildFilterSheet() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Pengeluaran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Category filter
          const Text(
            'Kategori:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final selectedColor = isDark
                  ? Color(
                      0xFF34D399,
                    ) // Emerald-400 - lighter green for dark theme
                  : Theme.of(context).primaryColor;

              return Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _selectedCategory == null,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = null;
                          _applyFilters();
                        });
                      }
                    },
                    selectedColor: selectedColor.withValues(
                      alpha: isDark ? 0.3 : 0.2,
                    ),
                    labelStyle: TextStyle(
                      color: _selectedCategory == null
                          ? selectedColor
                          : (isDark ? Colors.white70 : Colors.black87),
                      fontWeight: _selectedCategory == null
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                  ...ExpenseCategory.values.map((category) {
                    final expense = Expense(
                      id: '',
                      description: '',
                      amount: 0,
                      category: category,
                      expenseDate: DateTime.now(),
                      dateCreated: DateTime.now(),
                    );
                    final isCategorySelected = _selectedCategory == category;
                    return ChoiceChip(
                      label: Text(expense.categoryName),
                      selected: isCategorySelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? category : null;
                          _applyFilters();
                        });
                      },
                      selectedColor: selectedColor.withValues(
                        alpha: isDark ? 0.3 : 0.2,
                      ),
                      labelStyle: TextStyle(
                        color: isCategorySelected
                            ? selectedColor
                            : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight: isCategorySelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    );
                  }),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Date range filter
          const Text(
            'Rentang Tanggal:',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: _selectDateRange,
            icon: Icon(AppIcons.expiryDate),
            label: Text(
              _startDate != null && _endDate != null
                  ? '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}'
                  : 'Pilih Rentang Tanggal',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _clearFilters();
                },
                child: const Text('Hapus Filter'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
