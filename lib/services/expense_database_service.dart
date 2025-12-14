import 'package:sqflite/sqflite.dart';
import '../models/expense.dart';
import 'local_database_service.dart';

class ExpenseDatabaseService {
  final Database _database;

  ExpenseDatabaseService(this._database);

  /// Insert a new expense
  Future<void> insertExpense(Expense expense) async {
    await _database.insert(
      LocalDatabaseService.tableExpenses,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Update an existing expense
  Future<void> updateExpense(Expense expense) async {
    await _database.update(
      LocalDatabaseService.tableExpenses,
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    await _database.delete(
      LocalDatabaseService.tableExpenses,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    final List<Map<String, dynamic>> maps = await _database.query(
      LocalDatabaseService.tableExpenses,
      orderBy: 'expenseDate DESC, dateCreated DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  /// Get expenses by date range
  Future<List<Expense>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final List<Map<String, dynamic>> maps = await _database.query(
      LocalDatabaseService.tableExpenses,
      where: 'expenseDate >= ? AND expenseDate <= ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
      orderBy: 'expenseDate DESC, dateCreated DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  /// Get expenses by category
  Future<List<Expense>> getExpensesByCategory(ExpenseCategory category) async {
    final List<Map<String, dynamic>> maps = await _database.query(
      LocalDatabaseService.tableExpenses,
      where: 'category = ?',
      whereArgs: [category.index],
      orderBy: 'expenseDate DESC, dateCreated DESC',
    );

    return List.generate(maps.length, (i) {
      return Expense.fromMap(maps[i]);
    });
  }

  /// Get total expenses amount
  Future<double> getTotalExpenses() async {
    final result = await _database.rawQuery(
      'SELECT SUM(amount) as total FROM ${LocalDatabaseService.tableExpenses}',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get total expenses by date range
  Future<double> getTotalExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final result = await _database.rawQuery(
      'SELECT SUM(amount) as total FROM ${LocalDatabaseService.tableExpenses} WHERE expenseDate >= ? AND expenseDate <= ?',
      [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  /// Get expenses grouped by category
  Future<Map<ExpenseCategory, double>> getExpensesByCategoryGrouped() async {
    final expenses = await getAllExpenses();
    final Map<ExpenseCategory, double> grouped = {};

    for (final expense in expenses) {
      grouped[expense.category] = (grouped[expense.category] ?? 0.0) + expense.amount;
    }

    return grouped;
  }

  /// Get expense by ID
  Future<Expense?> getExpenseById(String id) async {
    final List<Map<String, dynamic>> maps = await _database.query(
      LocalDatabaseService.tableExpenses,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Expense.fromMap(maps.first);
  }
}

