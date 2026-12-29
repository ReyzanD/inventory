import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/expense.dart';
import '../models/inventory_item.dart';
import '../models/supplier.dart';
import '../services/local_database_service.dart';
import '../services/supplier_restock_service.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../utils/unit_format.dart';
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
  final LocalDatabaseService _database = LocalDatabaseService.shared;
  final TextEditingController _searchController = TextEditingController();

  List<Supplier> _suppliers = [];
  Map<String, int> _itemCounts = {};
  Map<String, int> _purchaseCounts = {};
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
      // Hitungan PO hanya metadata kartu; kegagalannya tidak boleh menahan
      // daftar supplier.
      final purchaseCounts = <String, int>{};
      try {
        final expenseService = await _database.expenseService;
        final expenses = await expenseService.getAllExpenses();
        for (final expense in expenses) {
          final supplierId = expense.supplierId;
          if (supplierId == null || supplierId.isEmpty) continue;
          purchaseCounts[supplierId] = (purchaseCounts[supplierId] ?? 0) + 1;
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _suppliers = suppliers;
        _itemCounts = counts;
        _purchaseCounts = purchaseCounts;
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
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.deleteSupplierTitle(supplier.name) ?? 'Hapus ${supplier.name}?'),
        content: Text(
          l10n?.deleteSupplierBody ??
              'Item inventori dari supplier ini tidak dihapus, hanya kaitannya '
                  'yang dilepas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n?.delete ?? 'Hapus'),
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
          content: Text(
            AppLocalizations.of(context)?.deleteSupplierFailed(e.toString()) ??
                'Gagal menghapus supplier: $e',
          ),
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
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final suppliers = _filteredSuppliers;

    return Scaffold(
      appBar: PageHeader(
        title: l10n?.supplierTitle ?? 'Supplier',
        subtitle:
            l10n?.supplierScreenSubtitle ??
            'Supplier bahan baku, riwayat pembelian, dan restock stok.',
        actions: [
          FilledButton.icon(
            key: const Key('supplier-add-button'),
            onPressed: _addSupplier,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n?.addSupplierTitle ?? 'Tambah Supplier'),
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
                hintText:
                    l10n?.supplierSearchHint ??
                    'Cari nama, kontak, telepon, atau email',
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
    final l10n = AppLocalizations.of(context);
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.loadSuppliersFailed ?? 'Gagal memuat supplier',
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
              child: Text(l10n?.tryAgain ?? 'Coba lagi'),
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
                  ? (l10n?.noMatchingSuppliers ??
                        'Tidak ada supplier yang cocok')
                  : (l10n?.noSuppliersYet ?? 'Belum ada supplier'),
              key: const Key('supplier-empty'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? (l10n?.noSuppliersSearchHint ??
                        'Ubah kata kunci pencarian.')
                  : (l10n?.noSuppliersEmptyHint ??
                        'Tambahkan supplier agar stok bisa dicatat dari pembeliannya.'),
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
            purchaseCount: _purchaseCounts[supplier.id] ?? 0,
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
  final LocalDatabaseService _database = LocalDatabaseService.shared;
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
    final l10n = AppLocalizations.of(context);
    final candidates = item != null ? [item] : _allItems;
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.noInventoryItemsForRecipe ??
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
      final expenseSuffix = result.expense != null
          ? (l10n?.supplierRestockExpenseSuffix(
                  CurrencyUtils.formatRupiah(result.expense!.amount),
                ) ??
                ', pengeluaran ${CurrencyUtils.formatRupiah(result.expense!.amount)} dicatat')
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.supplierRestockAdded(
                  result.item.name,
                  input.quantity.toString(),
                  result.item.unit,
                  expenseSuffix,
                ) ??
                '${result.item.name} bertambah ${input.quantity} '
                    '${result.item.unit}$expenseSuffix.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.supplierRestockFailed(e.toString()) ??
                'Gagal menambah stok: $e',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: PageHeader(
        title: _supplier.name,
        subtitle: _supplier.isActive
            ? (l10n?.supplierActiveLabel ?? 'Supplier aktif')
            : (l10n?.supplierInactiveLabel ?? 'Supplier nonaktif'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n?.editSupplierTooltip ?? 'Ubah supplier',
            onPressed: _editSupplier,
          ),
          FilledButton.icon(
            key: const Key('supplier-restock-button'),
            onPressed: () => _restock(),
            icon: const Icon(Icons.add_box_outlined, size: 18),
            label: Text(l10n?.addStockDialogTitle ?? 'Tambah Stok'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n?.contactSectionTitle ?? 'Kontak',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final twoColumns =
                                        constraints.maxWidth >= 600;
                                    final width = twoColumns
                                        ? (constraints.maxWidth - 16) / 2
                                        : constraints.maxWidth;
                                    final fields = [
                                      _contactField(
                                        Icons.person_outline,
                                        l10n?.contactSectionTitle ?? 'Kontak',
                                        _supplier.contactName,
                                      ),
                                      _contactField(
                                        Icons.phone_outlined,
                                        l10n?.phoneLabel ?? 'Telepon',
                                        _supplier.phone,
                                      ),
                                      _contactField(
                                        Icons.email_outlined,
                                        l10n?.emailLabel ?? 'Email',
                                        _supplier.email,
                                      ),
                                      _contactField(
                                        Icons.location_on_outlined,
                                        l10n?.addressLabel ?? 'Alamat',
                                        [
                                          _supplier.address,
                                          _supplier.city,
                                        ].where((part) => part.isNotEmpty)
                                            .join(', '),
                                      ),
                                    ];
                                    return Wrap(
                                      spacing: 16,
                                      runSpacing: 14,
                                      children: [
                                        for (final field in fields)
                                          SizedBox(width: width, child: field),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      l10n?.supplierPurchasesTitle ??
                                          'Pembelian dari supplier ini',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      l10n?.supplierPurchaseCount(
                                            '${_purchases.length}',
                                          ) ??
                                          '${_purchases.length} transaksi',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 13,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  CurrencyUtils.formatRupiah(_totalSpend),
                                  key: const Key('supplier-total-spend'),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  l10n?.supplierTotalSpendCaption ??
                                      'Total belanja tercatat',
                                  style: TextStyle(fontSize: 13, color: muted),
                                ),
                                if (_purchases.isEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n?.supplierNoPurchasesHint ??
                                        'Belum ada pembelian yang dicatat dengan '
                                            'centang "Catat sebagai pengeluaran".',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: muted,
                                    ),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 14),
                                  ..._purchases
                                      .take(5)
                                      .map(
                                        (purchase) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 78,
                                                child: Text(
                                                  DateFormat('dd/MM/yy')
                                                      .format(
                                                        purchase.expenseDate,
                                                      ),
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: muted,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  purchase.description,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                CurrencyUtils.formatRupiah(
                                                  purchase.amount,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  fontFeatures: [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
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
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Text(
                              l10n?.supplierItemsTitle ??
                                  'Item dari supplier ini',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              l10n?.supplierItemCount('${_items.length}') ??
                                  '${_items.length} item',
                              style: TextStyle(
                                color: muted,
                                fontSize: 13,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_items.isEmpty)
                          Card(
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 28,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: 44,
                                    color: muted,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n?.supplierNoItemsTitle ??
                                        'Belum ada item yang dikaitkan',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n?.supplierNoItemsHint ??
                                        'Item otomatis terkait saat stoknya '
                                            'ditambah dari supplier ini.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: muted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 40,
                                    child: FilledButton.icon(
                                      key: const Key(
                                        'supplier-empty-restock-button',
                                      ),
                                      onPressed: () => _restock(),
                                      icon: const Icon(
                                        Icons.add_box_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        l10n?.addStockDialogTitle ??
                                            'Tambah Stok',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ..._items.map(
                            (item) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  l10n?.supplierStockSummary(
                                        item.quantity.toStringAsFixed(
                                          item.quantity ==
                                                  item.quantity.roundToDouble()
                                              ? 0
                                              : 2,
                                        ),
                                        formatUnitLabel(item.unit),
                                        CurrencyUtils.formatRupiah(
                                          item.costPerUnit,
                                        ),
                                      ) ??
                                      'Stok ${item.quantity.toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 2)} ${formatUnitLabel(item.unit)}'
                                          ' · HPP ${CurrencyUtils.formatRupiah(item.costPerUnit)}',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                trailing: TextButton.icon(
                                  key: Key('supplier-restock-${item.id}'),
                                  onPressed: () => _restock(item: item),
                                  icon: const Icon(Icons.add, size: 16),
                                  label: Text(l10n?.restockAction ?? 'Restock'),
                                ),
                              ),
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

  Widget _contactField(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: muted),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, color: muted)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? '—' : value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
