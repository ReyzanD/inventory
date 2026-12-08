import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/inventory_item.dart';
import '../providers/inventory_provider.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';

/// Tampilan stok untuk kasir: hanya membaca jumlah bahan yang tersisa.
/// Tidak ada tambah, ubah, atau hapus, dan harga modal tidak ditampilkan.
class CashierStockScreen extends StatefulWidget {
  const CashierStockScreen({super.key});

  @override
  State<CashierStockScreen> createState() => _CashierStockScreenState();
}

class _CashierStockScreenState extends State<CashierStockScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final provider = context.read<InventoryProvider>();
      await provider.loadInventoryItems(forceRefresh: true);
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: 'Gagal memuat stok',
      );
    }
  }

  List<InventoryItem> _filtered(List<InventoryItem> items) {
    if (_query.trim().isEmpty) return items;
    final query = _query.toLowerCase();
    return items
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) ||
              item.category.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingInventory && provider.inventoryItems.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final items = _filtered(provider.inventoryItems);
        final lowStockCount = provider.inventoryItems
            .where((item) => item.quantity < item.lowStockThreshold)
            .length;

        return Scaffold(
          appBar: PageHeader(
            title: 'Stok Tersisa',
            subtitle: 'Jumlah bahan yang masih bisa dijual (hanya lihat).',
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari bahan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${provider.inventoryItems.length} bahan',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (lowStockCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$lowStockCount stok menipis',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? _emptyState(
                        context,
                        hasItems: provider.inventoryItems.isNotEmpty,
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          itemCount: items.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isLow =
                                item.quantity < item.lowStockThreshold;
                            return Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.12),
                                  child: Icon(
                                    Icons.inventory_2_outlined,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  item.category.isEmpty
                                      ? item.unit
                                      : '${item.category} • ${item.unit}',
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isLow
                                            ? Colors.deepOrange
                                            : Theme.of(context).primaryColor,
                                      ),
                                    ),
                                    if (isLow)
                                      const Text(
                                        'Stok menipis',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.deepOrange,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context, {required bool hasItems}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              hasItems ? 'Bahan tidak ditemukan' : 'Belum ada data stok',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              hasItems
                  ? 'Coba kata kunci lain.'
                  : 'Impor data toko dari pemilik di menu Data Toko.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
