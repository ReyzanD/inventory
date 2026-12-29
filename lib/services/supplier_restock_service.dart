import 'package:uuid/uuid.dart';

import '../models/expense.dart';
import '../models/inventory_item.dart';
import '../models/inventory_transaction.dart';
import '../models/supplier.dart';
import 'cost_history_service.dart';
import 'local_database_service.dart';
import 'logging_service.dart';
import 'stock_adjustment_service.dart';

/// Hasil satu kali restock: item yang sudah diperbarui dan pengeluaran yang
/// dicatat (null bila pengguna memilih untuk tidak mencatatnya).
class RestockResult {
  final InventoryItem item;
  final Expense? expense;

  const RestockResult({required this.item, this.expense});
}

/// Menambah stok item inventori dari supplier.
///
/// Satu restock melakukan tiga hal sekaligus supaya datanya tidak terpisah:
/// stok dan harga beli item diperbarui, item dikaitkan ke supplier pemasoknya,
/// jejak audit dicatat, dan (opsional) pengeluaran pembelian masuk ke laporan
/// keuangan dengan `inventoryItemId` yang menunjuk item tersebut.
class SupplierRestockService {
  final LocalDatabaseService _database;

  SupplierRestockService({LocalDatabaseService? database})
    : _database = database ?? LocalDatabaseService.shared;

  /// [supplier] boleh null untuk pembelian tanpa supplier (mis. dari halaman
  /// saran restock). Item tetap memakai supplier lamanya bila ada.
  Future<RestockResult> restock({
    required InventoryItem item,
    Supplier? supplier,
    required double quantity,
    required double unitCost,
    bool recordExpense = true,
    String? note,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Jumlah restock harus lebih dari 0');
    }
    if (unitCost < 0) {
      throw ArgumentError('Harga beli tidak boleh negatif');
    }

    final updatedItem = InventoryItem(
      id: item.id,
      name: item.name,
      description: item.description,
      quantity: item.quantity + quantity,
      unit: item.unit,
      // Harga beli terakhir dipakai sebagai HPP baru: resep memakai harga ini
      // untuk menghitung laba, jadi harga lama akan membuat laba terlalu besar.
      costPerUnit: unitCost > 0 ? unitCost : item.costPerUnit,
      sellingPricePerUnit: item.sellingPricePerUnit,
      dateAdded: item.dateAdded,
      category: item.category,
      lowStockThreshold: item.lowStockThreshold,
      expiryDate: item.expiryDate,
      supplierId: supplier?.id ?? item.supplierId,
    );

    await _database.updateInventoryItem(updatedItem);

    // Simpan riwayat harga beli supaya kenaikan harga bisa ditelusuri.
    if (unitCost > 0) {
      try {
        await CostHistoryService(database: _database).record(
          inventoryItemId: updatedItem.id,
          unitCost: unitCost,
          quantity: quantity,
          supplierId: supplier?.id ?? item.supplierId,
        );
      } catch (e) {
        LoggingService.warning('Gagal mencatat riwayat harga: $e');
      }
    }

    await _logAddition(
      item: updatedItem,
      quantity: quantity,
      supplierName: supplier?.name,
    );

    // Catat perubahan stok sebagai peristiwa agar bisa dikirim ke perangkat
    // kasir lewat file data toko. Kegagalan di sini tidak membatalkan restock,
    // tetapi stok kasir tidak akan ikut bertambah.
    try {
      await StockAdjustmentService(database: _database).record(
        inventoryItemId: updatedItem.id,
        quantityDelta: quantity,
        reason: supplier == null
            ? 'Restock stok'
            : 'Restock dari ${supplier.name}',
      );
    } catch (e) {
      LoggingService.warning('Gagal mencatat penyesuaian stok restock: $e');
    }

    Expense? expense;
    if (recordExpense) {
      final total = quantity * updatedItem.costPerUnit;
      if (total > 0) {
        expense = Expense(
          id: const Uuid().v4(),
          description: supplier == null
              ? 'Pembelian ${item.name}'
              : 'Pembelian ${item.name} dari ${supplier.name}',
          amount: total,
          category: ExpenseCategory.supplies,
          expenseDate: DateTime.now(),
          notes:
              note ??
              '${_formatQuantity(quantity)} ${item.unit}'
                  ' × ${updatedItem.costPerUnit.toStringAsFixed(0)}',
          dateCreated: DateTime.now(),
          inventoryItemId: item.id,
          supplierId: supplier?.id,
        );
        final expenseService = await _database.expenseService;
        await expenseService.insertExpense(expense);
      }
    }

    return RestockResult(item: updatedItem, expense: expense);
  }

  /// Jejak audit penambahan stok. Kegagalan di sini tidak membatalkan restock:
  /// stok yang sudah tersimpan tetap sah, hanya riwayatnya yang kurang.
  Future<void> _logAddition({
    required InventoryItem item,
    required double quantity,
    String? supplierName,
  }) async {
    try {
      final service = await _database.transactionService;
      await service.insertTransaction(
        InventoryTransaction(
          id: const Uuid().v4(),
          inventoryItemId: item.id,
          itemName: item.name,
          type: TransactionType.addition,
          quantity: quantity,
          unit: item.unit,
          reason: supplierName == null
              ? 'Restock stok'
              : 'Restock dari $supplierName',
          timestamp: DateTime.now(),
        ),
      );
    } catch (e) {
      LoggingService.warning('Gagal mencatat audit restock: $e');
    }
  }

  String _formatQuantity(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';
}
