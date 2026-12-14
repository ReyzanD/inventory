import '../models/pos_transaction.dart';
import '../models/expense.dart';
import '../models/financial_breakdown.dart';
import '../models/inventory_item.dart';
import '../models/product.dart';
import '../models/waste_event.dart';
import 'pos_transaction_database_service.dart';
import 'expense_database_service.dart';

class FinancialService {
  final PosTransactionDatabaseService _posTransactionService;
  final ExpenseDatabaseService _expenseService;

  /// Sumber data untuk menghitung HPP (harga pokok penjualan). Bila salah satu
  /// null — mis. pada fake/test — HPP dianggap 0 sehingga laba kotor sama
  /// dengan pendapatan.
  final Future<List<Product>> Function()? _productLoader;
  final Future<List<InventoryItem>> Function()? _inventoryLoader;

  /// Sumber data limbah. Null berarti limbah dianggap 0 (fake/test lama).
  final Future<List<WasteEvent>> Function()? _wasteLoader;

  FinancialService({
    required PosTransactionDatabaseService posTransactionService,
    required ExpenseDatabaseService expenseService,
    Future<List<Product>> Function()? productLoader,
    Future<List<InventoryItem>> Function()? inventoryLoader,
    Future<List<WasteEvent>> Function()? wasteLoader,
  }) : _posTransactionService = posTransactionService,
       _expenseService = expenseService,
       _productLoader = productLoader,
       _inventoryLoader = inventoryLoader,
       _wasteLoader = wasteLoader;

  Future<List<PosTransaction>> _loadTransactions(
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    if (startDate != null && endDate != null) {
      return await _posTransactionService.getPosTransactionsByDateRange(
        startDate,
        endDate,
      );
    }
    return await _posTransactionService.getAllPosTransactions();
  }

  /// Calculate total revenue from POS transactions
  Future<double> getTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _loadTransactions(startDate, endDate);

    double total = 0.0;
    for (final transaction in transactions) {
      // Void tidak menyumbang apa pun; refund mengurangi total.
      total += transaction.netTotal;
    }
    return total;
  }

  /// Calculate total expenses
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (startDate != null && endDate != null) {
      return await _expenseService.getTotalExpensesByDateRange(
        startDate,
        endDate,
      );
    } else {
      return await _expenseService.getTotalExpenses();
    }
  }

  /// Jumlah unit terjual pada periode, dipakai untuk menaksir berapa unit lagi
  /// yang perlu dijual agar target keuntungan tercapai.
  Future<int> getSoldUnitCount({DateTime? startDate, DateTime? endDate}) async {
    final transactions = await _loadTransactions(startDate, endDate);

    var units = 0;
    for (final transaction in transactions) {
      for (final item in transaction.effectiveItems) {
        units += item.quantity;
      }
    }
    return units;
  }

  /// Baris HPP per item terjual. Dipakai langsung oleh [getCostOfGoodsSold]
  /// dan layar detail KPI.
  Future<List<CogsBreakdownLine>> _cogsLinesFor(
    List<PosTransaction> transactions,
  ) async {
    final productLoader = _productLoader;
    final inventoryLoader = _inventoryLoader;
    if (productLoader == null || inventoryLoader == null) return const [];
    if (transactions.isEmpty) return const [];

    final products = await productLoader();
    final inventoryItems = await inventoryLoader();

    final productsById = <String, Product>{
      for (final product in products) product.id: product,
    };
    final inventoryById = <String, InventoryItem>{
      for (final item in inventoryItems) item.id: item,
    };

    final lines = <CogsBreakdownLine>[];
    for (final transaction in transactions) {
      for (final item in transaction.effectiveItems) {
        // Transaksi baru membawa HPP saat penjualan terjadi. Transaksi lama
        // yang belum punya snapshot memakai harga bahan saat ini.
        final unitCogs =
            item.unitCogs ??
            productsById[item.productId]?.calculateCogsWithOptions(
              inventory: inventoryById,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            ) ??
            0.0;
        lines.add(
          CogsBreakdownLine(
            productId: item.productId,
            productName: item.productName,
            variantName: item.variantName,
            quantity: item.quantity,
            unitCogs: unitCogs,
          ),
        );
      }
    }
    return lines;
  }

  /// Calculate cost of goods sold (HPP) for the sold items in the period.
  ///
  /// HPP dihitung dari resep produk (termasuk komponen varian dan add-on) dan
  /// harga pokok inventori saat ini. Produk tanpa resep menghasilkan HPP 0.
  Future<double> getCostOfGoodsSold({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _loadTransactions(startDate, endDate);
    final lines = await _cogsLinesFor(transactions);
    return lines.fold<double>(0, (sum, line) => sum + line.totalCogs);
  }

  /// Rincian transaksi, HPP per item, dan pengeluaran untuk satu periode.
  /// Dipakai layar detail agar semua kartu KPI memakai sumber data yang sama
  /// dengan angka pada ringkasan.
  Future<FinancialBreakdown> getFinancialBreakdown({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _loadTransactions(startDate, endDate);
    final cogsLines = await _cogsLinesFor(transactions);
    final expenses = startDate != null && endDate != null
        ? await _expenseService.getExpensesByDateRange(startDate, endDate)
        : await _expenseService.getAllExpenses();

    final revenue = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.netTotal,
    );
    final cogs = cogsLines.fold<double>(0, (sum, line) => sum + line.totalCogs);
    final totalExpenses = expenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );

    return FinancialBreakdown(
      transactions: transactions,
      cogsLines: cogsLines,
      expenses: expenses,
      revenue: revenue,
      cogs: cogs,
      totalExpenses: totalExpenses,
    );
  }

  /// Gross profit (revenue - HPP), yaitu laba sebelum biaya operasional.
  Future<double> getGrossProfit({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final revenue = await getTotalRevenue(
      startDate: startDate,
      endDate: endDate,
    );
    final cogs = await getCostOfGoodsSold(
      startDate: startDate,
      endDate: endDate,
    );
    final waste = await _wasteTotalFor(
      startDate: startDate,
      endDate: endDate,
    );
    return revenue - cogs - waste;
  }

  /// Net profit (revenue - HPP - expenses), yaitu laba bersih setelah semua
  /// biaya. Inilah angka "profit" yang ditampilkan sebagai laba bersih.
  Future<double> getProfit({DateTime? startDate, DateTime? endDate}) async {
    final revenue = await getTotalRevenue(
      startDate: startDate,
      endDate: endDate,
    );
    final cogs = await getCostOfGoodsSold(
      startDate: startDate,
      endDate: endDate,
    );
    final expenses = await getTotalExpenses(
      startDate: startDate,
      endDate: endDate,
    );
    final waste = await _wasteTotalFor(
      startDate: startDate,
      endDate: endDate,
    );
    return revenue - cogs - waste - expenses;
  }

  /// Calculate profit margin percentage
  Future<double> getProfitMargin({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final revenue = await getTotalRevenue(
      startDate: startDate,
      endDate: endDate,
    );
    if (revenue == 0) return 0.0;

    final profit = await getProfit(startDate: startDate, endDate: endDate);
    return (profit / revenue) * 100;
  }

  /// Get revenue by payment method
  Future<Map<PaymentMethod, double>> getRevenueByPaymentMethod({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _loadTransactions(startDate, endDate);

    final Map<PaymentMethod, double> revenueByMethod = {};

    for (final transaction in transactions) {
      if (transaction.netTotal == 0 && transaction.isVoided) continue;
      revenueByMethod[transaction.paymentMethod] =
          (revenueByMethod[transaction.paymentMethod] ?? 0.0) +
          transaction.netTotal;
    }

    return revenueByMethod;
  }

  /// Total harga pokok limbah pada periode. Dipisahkan dari HPP penjualan.
  Future<double> _wasteTotalFor({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final loader = _wasteLoader;
    if (loader == null) return 0;
    final events = await loader();
    return events
        .where(
          (event) =>
              (startDate == null || !event.createdAt.isBefore(startDate)) &&
              (endDate == null || !event.createdAt.isAfter(endDate)),
        )
        .fold<double>(0, (sum, event) => sum + event.totalCost);
  }

  /// Get expenses by category
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<Expense> expenses;

    if (startDate != null && endDate != null) {
      expenses = await _expenseService.getExpensesByDateRange(
        startDate,
        endDate,
      );
    } else {
      expenses = await _expenseService.getAllExpenses();
    }

    final Map<ExpenseCategory, double> expensesByCategory = {};

    for (final expense in expenses) {
      expensesByCategory[expense.category] =
          (expensesByCategory[expense.category] ?? 0.0) + expense.amount;
    }

    return expensesByCategory;
  }

  /// Get financial summary
  ///
  /// `grossProfit` = pendapatan - HPP, `profit`/`netProfit` = laba kotor -
  /// pengeluaran. `profitMargin` dihitung dari laba bersih.
  Future<Map<String, dynamic>> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final transactions = await _loadTransactions(startDate, endDate);
    final revenue = await getTotalRevenue(
      startDate: startDate,
      endDate: endDate,
    );
    final cogs = await getCostOfGoodsSold(
      startDate: startDate,
      endDate: endDate,
    );
    final expenses = await getTotalExpenses(
      startDate: startDate,
      endDate: endDate,
    );
    final waste = await _wasteTotalFor(
      startDate: startDate,
      endDate: endDate,
    );
    final grossProfit = revenue - cogs - waste;
    final profit = grossProfit - expenses;
    final profitMargin = revenue > 0 ? (profit / revenue) * 100 : 0.0;
    final revenueByMethod = await getRevenueByPaymentMethod(
      startDate: startDate,
      endDate: endDate,
    );
    final expensesByCategory = await getExpensesByCategory(
      startDate: startDate,
      endDate: endDate,
    );

    return {
      'revenue': revenue,
      'cogs': cogs,
      'grossProfit': grossProfit,
      'expenses': expenses,
      'profit': profit,
      'netProfit': profit,
      'profitMargin': profitMargin,
      'transactionCount': transactions.where((t) => !t.isVoided).length,
      'waste': waste,
      'revenueByPaymentMethod': revenueByMethod,
      'expensesByCategory': expensesByCategory,
    };
  }
}
