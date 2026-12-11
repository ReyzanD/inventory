import '../models/inventory_item.dart';

/// Service untuk menghitung inventory cost berdasarkan periode
class InventoryCostService {
  /// Calculate total cost of inventory items added in a specific period
  /// Based on dateAdded
  static double calculateTotalCostByPeriod({
    required List<InventoryItem> items,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return items
        .where((item) {
          // Both bounds are inclusive and already carry the intended time of
          // day. Adding a day here used to pull in yesterday/tomorrow items.
          return !item.dateAdded.isBefore(startDate) &&
              !item.dateAdded.isAfter(endDate);
        })
        .fold(0.0, (sum, item) => sum + item.totalCost);
  }

  /// Get cost breakdown by day (format: YYYY-MM-DD)
  static Map<String, double> getCostByDay(List<InventoryItem> items) {
    final Map<String, double> dailyCosts = {};

    for (final item in items) {
      final dateKey =
          '${item.dateAdded.year}-${item.dateAdded.month.toString().padLeft(2, '0')}-${item.dateAdded.day.toString().padLeft(2, '0')}';
      dailyCosts[dateKey] = (dailyCosts[dateKey] ?? 0.0) + item.totalCost;
    }

    return dailyCosts;
  }

  /// Get cost breakdown by week (format: YYYY-WW)
  static Map<String, double> getCostByWeek(List<InventoryItem> items) {
    final Map<String, double> weeklyCosts = {};

    for (final item in items) {
      final weekStart = _getWeekStart(item.dateAdded);
      final weekNumber = _getWeekNumber(weekStart);
      final weekKey =
          '${weekStart.year}-W${weekNumber.toString().padLeft(2, '0')}';
      weeklyCosts[weekKey] = (weeklyCosts[weekKey] ?? 0.0) + item.totalCost;
    }

    return weeklyCosts;
  }

  /// Get cost breakdown by month (format: YYYY-MM)
  static Map<String, double> getCostByMonth(List<InventoryItem> items) {
    final Map<String, double> monthlyCosts = {};

    for (final item in items) {
      final monthKey =
          '${item.dateAdded.year}-${item.dateAdded.month.toString().padLeft(2, '0')}';
      monthlyCosts[monthKey] = (monthlyCosts[monthKey] ?? 0.0) + item.totalCost;
    }

    return monthlyCosts;
  }

  /// Get cost breakdown by year
  static Map<int, double> getCostByYear(List<InventoryItem> items) {
    final Map<int, double> yearlyCosts = {};

    for (final item in items) {
      yearlyCosts[item.dateAdded.year] =
          (yearlyCosts[item.dateAdded.year] ?? 0.0) + item.totalCost;
    }

    return yearlyCosts;
  }

  /// Calculate total cost for today
  static double getTodayCost(List<InventoryItem> items) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(
      today.year,
      today.month,
      today.day,
      23,
      59,
      59,
      999,
    );
    return calculateTotalCostByPeriod(
      items: items,
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  /// Calculate total cost for this week
  static double getThisWeekCost(List<InventoryItem> items) {
    final now = DateTime.now();
    final weekStart = _getWeekStart(now);
    final sunday = weekStart.add(const Duration(days: 6));
    final weekEnd = DateTime(
      sunday.year,
      sunday.month,
      sunday.day,
      23,
      59,
      59,
      999,
    );
    return calculateTotalCostByPeriod(
      items: items,
      startDate: weekStart,
      endDate: weekEnd,
    );
  }

  /// Calculate total cost for this month
  static double getThisMonthCost(List<InventoryItem> items) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
    return calculateTotalCostByPeriod(
      items: items,
      startDate: monthStart,
      endDate: monthEnd,
    );
  }

  /// Calculate total cost for this year
  static double getThisYearCost(List<InventoryItem> items) {
    final now = DateTime.now();
    final yearStart = DateTime(now.year, 1, 1);
    final yearEnd = DateTime(now.year, 12, 31, 23, 59, 59, 999);
    return calculateTotalCostByPeriod(
      items: items,
      startDate: yearStart,
      endDate: yearEnd,
    );
  }

  /// Calculate total cost of all items ever added
  static double getTotalCostAllTime(List<InventoryItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalCost);
  }

  /// Helper: Get the start of the week (Monday) for a given date
  static DateTime _getWeekStart(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: daysFromMonday));
  }

  /// Helper: Get the week number of the year for a given date
  static int _getWeekNumber(DateTime date) {
    final startOfYear = DateTime(date.year, 1, 1);
    final daysSinceStart = date.difference(startOfYear).inDays;
    return (daysSinceStart / 7).floor() + 1;
  }
}
