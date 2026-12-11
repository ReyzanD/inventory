import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../models/inventory_item.dart';
import '../models/supplier.dart';
import '../services/local_database_service.dart';
import '../services/supplier_restock_service.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../widgets/shell/shell_models.dart';
import '../widgets/supplier/restock_dialog.dart';
import '../widgets/supplier/supplier_card.dart';
import '../widgets/supplier/supplier_form_dialog.dart';

/// Daftar supplier yang tersimpan di database, beserta pintu masuk restock.
class SupplierScreen extends StatefulWidget {
  const SupplierScreen({super.key});

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen> {
  final LocalDatabaseService _database = LocalDatabaseService();
  final TextEditingController _searchController = TextEditingController();

  List<Supplier> _suppliers = [];
  Map<String, int> _itemCounts = {};
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSuppliers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final suppliers = await _database.getAllSuppliers();
      final service = await _database.supplierService;
      final counts = await service.getItemCountsBySupplier();
      if (!mounted) return;
      setState(() {
        _suppliers = suppliers;
        _itemCounts = counts;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _isLoading = false;
      });
    }
  }

  List<Supplier> get _filteredSuppliers {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _suppliers;
    return _suppliers.where((supplier) {
      return supplier.name.toLowerCase().contains(query) ||
          supplier.contactName.toLowerCase().contains(query) ||
          supplier.email.toLowerCase().contains(query) ||
          supplier.phone.contains(query);
    }).toList();
  }

  Future<void> _addSupplier() async {
    final saved = await SupplierFormDialog.show(context);
    if (saved) await _loadSuppliers();
  }

  Future<void> _deleteSupplier(Supplier supplier) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus ${supplier.name}?'),
        content: const Text(
          'Item inventori dari supplier ini tidak dihapus, hanya kaitannya '
          'yang dilepas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _database.deleteSupplier(supplier.id);
      await _loadSuppliers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus supplier: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> _openSupplier(Supplier supplier) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SupplierDetailScreen(supplier: supplier),
      ),
    );
    await _loadSuppliers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final suppliers = _filteredSuppliers;

    return Scaffold(
      appBar: PageHeader(
        title: 'Supplier',
        subtitle: 'Pemasok bahan baku, riwayat pembelian, dan restock stok.',
        actions: [
          FilledButton.icon(
            key: const Key('supplier-add-button'),
            onPressed: _addSupplier,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tambah Supplier'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('supplier-search-field'),
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Cari nama, kontak, telepon, atau email',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _buildBody(context, suppliers, isDark)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<Supplier> suppliers,
    bool isDark,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gagal memuat supplier',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadSuppliers,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (suppliers.isEmpty) {
      final isSearching = _searchQuery.trim().isNotEmpty;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.supplier,
              size: 64,
              color: (isDark ? Colors.white24 : Colors.grey[400]),
            ),
            const SizedBox(height: 16),
            Text(
              isSearching
                  ? 'Tidak ada supplier yang cocok'
                  : 'Belum ada supplier',
              key: const Key('supplier-empty'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? 'Ubah kata kunci pencarian.'
                  : 'Tambahkan pemasok agar stok bisa dicatat dari pembeliannya.',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: suppliers.length,
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return Dismissible(
          key: ValueKey(supplier.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) async {
            await _deleteSupplier(supplier);
            return false;
          },
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            color: Theme.of(context).colorScheme.error,
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          child: SupplierCard(
            supplier: supplier,
            itemCount: _itemCounts[supplier.id] ?? 0,
            onTap: () => _openSupplier(supplier),
          ),
        );
      },
    );
  }
}

/// Detail satu supplier: kontak, item yang dipasok, dan aksi restock.
class SupplierDetailScreen extends StatefulWidget {
  final Supplier supplier;

  const SupplierDetailScreen({super.key, required this.supplier});

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  final LocalDatabaseService _database = LocalDatabaseService();
  final SupplierRestockService _restockService = SupplierRestockService();

  late Supplier _supplier;
  List<InventoryItem> _items = [];
  List<InventoryItem> _allItems = [];

  /// Pembelian yang tercatat dari supplier ini (dari alur restock).
  List<Expense> _purchases = [];
  double _totalSpend = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _supplier = widget.supplier;
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final allItems = await _database.getAllInventoryItems();
    final expenseService = await _database.expenseService;
    final expenses = await expenseService.getAllExpenses();
    final purchases = expenses
        .where((expense) => expense.supplierId == _supplier.id)
        .toList();
    if (!mounted) return;
    setState(() {
      _allItems = allItems;
      _items = allItems
          .where((item) => item.supplierId == _supplier.id)
          .toList();
      _purchases = purchases;
      _totalSpend = purchases.fold(0.0, (sum, expense) => sum + expense.amount);
      _isLoading = false;
    });
  }

  Future<void> _editSupplier() async {
    final saved = await SupplierFormDialog.show(context, supplier: _supplier);
    if (!saved) return;

    final suppliers = await _database.getAllSuppliers();
    final updated = suppliers.where((s) => s.id == _supplier.id).toList();
    if (updated.isEmpty || !mounted) return;
    setState(() => _supplier = updated.single);
  }

  Future<void> _restock({InventoryItem? item}) async {
    final candidates = item != null ? [item] : _allItems;
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Belum ada item inventori. Tambahkan item terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    final input = await RestockDialog.show(
      context,
      items: candidates,
      supplierName: _supplier.name,
      initialItem: item,
    );
    if (input == null || !mounted) return;

    try {
      final result = await _restockService.restock(
        item: input.item,
        supplier: _supplier,
        quantity: input.quantity,
        unitCost: input.unitCost,
        recordExpense: input.recordExpense,
        note: input.note,
      );
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${result.item.name} bertambah ${input.quantity} '
            '${result.item.unit}'
            '${result.expense != null ? ', pengeluaran ${CurrencyUtils.formatRupiah(result.expense!.amount)} dicatat' : ''}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambah stok: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : Colors.grey[600];

    return Scaffold(
      appBar: PageHeader(
        title: _supplier.name,
        subtitle: _supplier.isActive ? 'Supplier aktif' : 'Supplier nonaktif',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Ubah supplier',
            onPressed: _editSupplier,
          ),
          FilledButton.icon(
            key: const Key('supplier-restock-button'),
            onPressed: () => _restock(),
            icon: const Icon(Icons.add_box_outlined, size: 18),
            label: const Text('Tambah Stok'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kontak', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        _detailRow(
                          Icons.person_outline,
                          'Kontak',
                          _supplier.contactName,
                        ),
                        _detailRow(
                          Icons.phone_outlined,
                          'Telepon',
                          _supplier.phone,
                        ),
                        _detailRow(
                          Icons.email_outlined,
                          'Email',
                          _supplier.email,
                        ),
                        _detailRow(
                          Icons.location_on_outlined,
                          'Alamat',
                          [
                            _supplier.address,
                            _supplier.city,
                          ].where((part) => part.isNotEmpty).join(', '),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Pembelian dari supplier ini',
                              style: theme.textTheme.titleSmall,
                            ),
                            const Spacer(),
                            Text(
                              '${_purchases.length} transaksi',
                              style: TextStyle(color: muted, fontSize: 12.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          CurrencyUtils.formatRupiah(_totalSpend),
                          key: const Key('supplier-total-spend'),
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Total belanja tercatat',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        if (_purchases.isEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Belum ada pembelian yang dicatat dengan centang '
                            '"Catat sebagai pengeluaran".',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ] else ...[
                          const SizedBox(height: 12),
                          ..._purchases
                              .take(5)
                              .map(
                                (purchase) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 78,
                                        child: Text(
                                          DateFormat(
                                            'dd/MM/yy',
                                          ).format(purchase.expenseDate),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: muted,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          purchase.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        CurrencyUtils.formatRupiah(
                                          purchase.amount,
                                        ),
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Item dari supplier ini',
                      style: theme.textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${_items.length} item',
                      style: TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Belum ada item yang dikaitkan. Item otomatis terkait '
                      'saat stoknya ditambah dari supplier ini.',
                      style: TextStyle(color: muted),
                    ),
                  )
                else
                  ..._items.map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          'Stok ${item.quantity.toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 2)} ${item.unit}'
                          ' · HPP ${CurrencyUtils.formatRupiah(item.costPerUnit)}',
                          style: TextStyle(color: muted, fontSize: 12.5),
                        ),
                        trailing: TextButton.icon(
                          key: Key('supplier-restock-${item.id}'),
                          onPressed: () => _restock(item: item),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Restock'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark
        ? Colors.white70
        : Colors.grey[600];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: muted),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(label, style: TextStyle(fontSize: 12.5, color: muted)),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
