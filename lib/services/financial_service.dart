import '../models/pos_transaction.dart';
import '../models/expense.dart';
import 'pos_transaction_database_service.dart';
import 'expense_database_service.dart';

class FinancialService {
  final PosTransactionDatabaseService _posTransactionService;
  final ExpenseDatabaseService _expenseService;

  FinancialService({
    required PosTransactionDatabaseService posTransactionService,
    required ExpenseDatabaseService expenseService,
  })  : _posTransactionService = posTransactionService,
        _expenseService = expenseService;

  /// Calculate total revenue from POS transactions
  Future<double> getTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<PosTransaction> transactions;
    
    if (startDate != null && endDate != null) {
      transactions = await _posTransactionService.getPosTransactionsByDateRange(
        startDate,
        endDate,
      );
    } else {
      transactions = await _posTransactionService.getAllPosTransactions();
    }

    double total = 0.0;
    for (final transaction in transactions) {
      total += transaction.total;
    }
    return total;
  }

  /// Calculate total expenses
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (startDate != null && endDate != null) {
      return await _expenseService.getTotalExpensesByDateRange(startDate, endDate);
    } else {
      return await _expenseService.getTotalExpenses();
    }
  }

  /// Jumlah unit terjual pada periode, dipakai untuk menaksir berapa unit lagi
  /// yang perlu dijual agar target keuntungan tercapai.
  Future<int> getSoldUnitCount({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final List<PosTransaction> transactions =
        startDate != null && endDate != null
        ? await _posTransactionService.getPosTransactionsByDateRange(
            startDate,
            endDate,
          )
        : await _posTransactionService.getAllPosTransactions();

    var units = 0;
    for (final transaction in transactions) {
      for (final item in transaction.items) {
        units += item.quantity;
      }
    }
    return units;
  }

  /// Calculate profit (Revenue - Expenses)
  Future<double> getProfit({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final revenue = await getTotalRevenue(startDate: startDate, endDate: endDate);
    final expenses = await getTotalExpenses(startDate: startDate, endDate: endDate);
    return revenue - expenses;
  }

  /// Calculate profit margin percentage
  Future<double> getProfitMargin({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final revenue = await getTotalRevenue(startDate: startDate, endDate: endDate);
    if (revenue == 0) return 0.0;
    
    final profit = await getProfit(startDate: startDate, endDate: endDate);
    return (profit / revenue) * 100;
  }

  /// Get revenue by payment method
  Future<Map<PaymentMethod, double>> getRevenueByPaymentMethod({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<PosTransaction> transactions;
    
    if (startDate != null && endDate != null) {
      transactions = await _posTransactionService.getPosTransactionsByDateRange(
        startDate,
        endDate,
      );
    } else {
      transactions = await _posTransactionService.getAllPosTransactions();
    }

    final Map<PaymentMethod, double> revenueByMethod = {};
    
    for (final transaction in transactions) {
      revenueByMethod[transaction.paymentMethod] = 
          (revenueByMethod[transaction.paymentMethod] ?? 0.0) + transaction.total;
    }

    return revenueByMethod;
  }

  /// Get expenses by category
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    List<Expense> expenses;
    
    if (startDate != null && endDate != null) {
      expenses = await _expenseService.getExpensesByDateRange(startDate, endDate);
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
  Future<Map<String, dynamic>> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final revenue = await getTotalRevenue(startDate: startDate, endDate: endDate);
    final expenses = await getTotalExpenses(startDate: startDate, endDate: endDate);
    final profit = revenue - expenses;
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
      'expenses': expenses,
      'profit': profit,
      'profitMargin': profitMargin,
      'revenueByPaymentMethod': revenueByMethod,
      'expensesByCategory': expensesByCategory,
    };
  }
}

