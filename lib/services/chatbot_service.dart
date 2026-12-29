import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/extensions/inventory_item_extensions.dart';
import '../models/pos_transaction.dart';
import '../models/shift_report.dart';
import '../utils/currency_utils.dart';
import 'financial_service.dart';
import 'local_database_service.dart';
import 'waste_service.dart';

/// Pertanyaan yang bisa dijawab asisten tanpa internet.
///
/// Semua jawaban dihitung dari data di perangkat ini. Tidak ada data yang
/// dikirim keluar.
enum ChatbotTopic {
  salesToday,
  salesLast7Days,
  salesThisMonth,
  topProductsToday,
  topProductsThisMonth,
  averageSaleToday,
  discountToday,
  paymentsToday,
  grossProfitToday,
  expensesToday,
  expensesThisMonth,
  wasteThisMonth,
  recentTransactions,
  shiftSummary,
  shiftItems,
  expectedCash,
  lowStock,
  expiringSoon,
  inventoryValue,
}

/// Menjawab pertanyaan toko dari data lokal.
///
/// Tiap jawaban membaca data terbaru dari database, jadi angkanya selalu sama
/// dengan yang tampil di layar lain.
class ChatbotService {
  final LocalDatabaseService _database;
  final DateTime Function() _clock;

  ChatbotService({LocalDatabaseService? database, DateTime Function()? clock})
    : _database = database ?? LocalDatabaseService.shared,
      _clock = clock ?? DateTime.now;

  Future<String> answer(
    ChatbotTopic topic, {
    required AppLocalizations l10n,
    required AppSettings settings,
  }) {
    switch (topic) {
      case ChatbotTopic.salesToday:
        return _salesToday(l10n);
      case ChatbotTopic.salesLast7Days:
        return _salesLast7Days(l10n);
      case ChatbotTopic.salesThisMonth:
        return _salesThisMonth(l10n);
      case ChatbotTopic.topProductsToday:
        return _topProductsToday(l10n);
      case ChatbotTopic.topProductsThisMonth:
        return _topProductsThisMonth(l10n);
      case ChatbotTopic.averageSaleToday:
        return _averageSaleToday(l10n);
      case ChatbotTopic.discountToday:
        return _discountToday(l10n);
      case ChatbotTopic.paymentsToday:
        return _paymentsToday(l10n);
      case ChatbotTopic.grossProfitToday:
        return _grossProfitToday(l10n);
      case ChatbotTopic.expensesToday:
        return _expensesToday(l10n);
      case ChatbotTopic.expensesThisMonth:
        return _expensesThisMonth(l10n);
      case ChatbotTopic.wasteThisMonth:
        return _wasteThisMonth(l10n);
      case ChatbotTopic.recentTransactions:
        return _recentTransactions(l10n);
      case ChatbotTopic.shiftSummary:
        return _shiftSummary(l10n, settings);
      case ChatbotTopic.shiftItems:
        return _shiftItems(l10n, settings);
      case ChatbotTopic.expectedCash:
        return _expectedCash(l10n, settings);
      case ChatbotTopic.lowStock:
        return _lowStock(l10n);
      case ChatbotTopic.expiringSoon:
        return _expiringSoon(l10n);
      case ChatbotTopic.inventoryValue:
        return _inventoryValue(l10n);
    }
  }

  DateTime get _now => _clock();

  DateTime get _todayStart {
    final now = _now;
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _sevenDaysStart =>
      _todayStart.subtract(const Duration(days: 6));

  DateTime get _monthStart {
    final now = _now;
    return DateTime(now.year, now.month, 1);
  }

  DateTime? _shiftStart(AppSettings settings) {
    if (settings.shiftStartedAtMillis <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(settings.shiftStartedAtMillis);
  }

  Future<List<PosTransaction>> _allTransactions() async {
    final service = await _database.posTransactionService;
    return service.getAllPosTransactions();
  }

  /// Transaksi selesai (tanpa void) sejak [start] sampai sekarang.
  Future<List<PosTransaction>> _transactionsSince(DateTime start) async {
    final now = _now;
    final all = await _allTransactions();
    return all
        .where(
          (transaction) =>
              !transaction.isVoided &&
              !transaction.transactionDate.isBefore(start) &&
              !transaction.transactionDate.isAfter(now),
        )
        .toList();
  }

  Future<List<PosTransaction>> _todayTransactions() =>
      _transactionsSince(_todayStart);

  Future<({double revenue, int transactions, int items})> _salesSummary(
    List<PosTransaction> transactions,
  ) async {
    final revenue = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.netTotal,
    );
    final items = transactions.fold<int>(
      0,
      (sum, transaction) =>
          sum +
          transaction.effectiveItems.fold<int>(
            0,
            (itemSum, item) => itemSum + item.quantity,
          ),
    );
    return (revenue: revenue, transactions: transactions.length, items: items);
  }

  String _paymentLabel(String key, AppLocalizations l10n) {
    for (final method in PaymentMethod.values) {
      if (method.name == key) {
        return switch (method) {
          PaymentMethod.cash => l10n.paymentCash,
          PaymentMethod.card => l10n.paymentCard,
          PaymentMethod.transfer => l10n.paymentTransfer,
          PaymentMethod.eWallet => l10n.paymentEWallet,
          PaymentMethod.other => l10n.paymentOther,
        };
      }
    }
    return key;
  }

  Map<String, double> _paymentTotalsOf(Iterable<PosTransaction> transactions) {
    final totals = <String, double>{};
    for (final transaction in transactions) {
      if (transaction.isVoided) continue;
      totals.update(
        transaction.paymentMethod.name,
        (value) => value + transaction.netTotal,
        ifAbsent: () => transaction.netTotal,
      );
    }
    return totals;
  }

  /// Baris total per metode pembayaran, lalu barang yang dibayar dengan metode
  /// itu di bawahnya.
  String _paymentLines(
    Iterable<PosTransaction> transactions,
    AppLocalizations l10n,
  ) {
    final totals = _paymentTotalsOf(transactions);
    final itemsByPayment = ShiftReport.itemsByPaymentFromTransactions(
      transactions,
    );
    final keys = <String>{
      ...itemsByPayment.keys,
      for (final entry in totals.entries)
        if (entry.value != 0) entry.key,
    };
    final lines = <String>[];
    for (final key in ShiftReport.sortedPaymentKeys(keys)) {
      lines.add(
        l10n.chatAnswerPaymentLine(
          _paymentLabel(key, l10n),
          CurrencyUtils.formatRupiah(totals[key] ?? 0),
        ),
      );
      for (final item in ShiftReport.sortedItems(
        itemsByPayment[key] ?? const {},
      )) {
        lines.add('   • ${item.key} ×${item.value}');
      }
    }
    return lines.join('\n');
  }

  Map<String, int> _groupQuantities(Iterable<PosTransaction> transactions) {
    final grouped = <String, int>{};
    for (final transaction in transactions) {
      for (final item in transaction.effectiveItems) {
        grouped.update(
          item.productName,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    return grouped;
  }

  String _topProductLines(Map<String, int> grouped, AppLocalizations l10n) {
    final sorted = grouped.entries.toList()
      ..sort((a, b) {
        final byQty = b.value.compareTo(a.value);
        return byQty != 0 ? byQty : a.key.compareTo(b.key);
      });
    return [
      for (var i = 0; i < sorted.length && i < 5; i++)
        l10n.chatAnswerTopProductLine(i + 1, sorted[i].key, sorted[i].value),
    ].join('\n');
  }

  Future<String> _salesToday(AppLocalizations l10n) async {
    final summary = await _salesSummary(await _todayTransactions());
    if (summary.transactions == 0) return l10n.chatAnswerNoSalesToday;
    return l10n.chatAnswerSalesToday(
      CurrencyUtils.formatRupiah(summary.revenue),
      summary.transactions,
      summary.items,
    );
  }

  Future<String> _salesLast7Days(AppLocalizations l10n) async {
    final summary = await _salesSummary(
      await _transactionsSince(_sevenDaysStart),
    );
    if (summary.transactions == 0) return l10n.chatAnswerNoSalesPeriod;
    return l10n.chatAnswerSalesLast7Days(
      CurrencyUtils.formatRupiah(summary.revenue),
      summary.transactions,
      summary.items,
    );
  }

  Future<String> _salesThisMonth(AppLocalizations l10n) async {
    final summary = await _salesSummary(
      await _transactionsSince(_monthStart),
    );
    if (summary.transactions == 0) return l10n.chatAnswerNoSalesPeriod;
    return l10n.chatAnswerSalesThisMonth(
      CurrencyUtils.formatRupiah(summary.revenue),
      summary.transactions,
      summary.items,
    );
  }

  Future<String> _topProductsToday(AppLocalizations l10n) async {
    final grouped = _groupQuantities(await _todayTransactions());
    if (grouped.isEmpty) return l10n.chatAnswerNoSalesToday;
    return l10n.chatAnswerTopProducts(_topProductLines(grouped, l10n));
  }

  Future<String> _topProductsThisMonth(AppLocalizations l10n) async {
    final grouped = _groupQuantities(
      await _transactionsSince(_monthStart),
    );
    if (grouped.isEmpty) return l10n.chatAnswerNoSalesPeriod;
    return l10n.chatAnswerTopProductsThisMonth(
      _topProductLines(grouped, l10n),
    );
  }

  Future<String> _averageSaleToday(AppLocalizations l10n) async {
    final summary = await _salesSummary(await _todayTransactions());
    if (summary.transactions == 0) return l10n.chatAnswerNoSalesToday;
    final average = summary.revenue / summary.transactions;
    return l10n.chatAnswerAverageSaleToday(
      CurrencyUtils.formatRupiah(average),
      summary.transactions,
    );
  }

  Future<String> _discountToday(AppLocalizations l10n) async {
    final transactions = (await _todayTransactions())
        .where((transaction) => transaction.discount > 0)
        .toList();
    if (transactions.isEmpty) return l10n.chatAnswerNoDiscountToday;
    final total = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.discount,
    );
    return l10n.chatAnswerDiscountToday(
      CurrencyUtils.formatRupiah(total),
      transactions.length,
    );
  }

  Future<String> _paymentsToday(AppLocalizations l10n) async {
    final transactions = await _todayTransactions();
    final lines = _paymentLines(transactions, l10n);
    if (lines.isEmpty) return l10n.chatAnswerNoSalesToday;
    return l10n.chatAnswerPaymentsToday(lines);
  }

  Future<String> _grossProfitToday(AppLocalizations l10n) async {
    final financialService = FinancialService(
      posTransactionService: await _database.posTransactionService,
      expenseService: await _database.expenseService,
      productLoader: () => _database.getAllProducts(),
      inventoryLoader: () => _database.getAllInventoryItems(),
      wasteLoader: () => WasteService(database: _database).getAll(),
    );
    final summary = await financialService.getFinancialSummary(
      startDate: _todayStart,
      endDate: _now,
    );
    double value(String key) => (summary[key] as num?)?.toDouble() ?? 0;
    final revenue = value('revenue');
    final cogs = value('cogs');
    final waste = value('waste');
    final gross = revenue - cogs - waste;
    if (revenue == 0 && cogs == 0 && waste == 0) {
      return l10n.chatAnswerNoSalesToday;
    }
    return l10n.chatAnswerGrossProfitToday(
      CurrencyUtils.formatRupiah(gross),
      CurrencyUtils.formatRupiah(revenue),
      CurrencyUtils.formatRupiah(cogs),
      CurrencyUtils.formatRupiah(waste),
    );
  }

  Future<String> _expensesToday(AppLocalizations l10n) async {
    final start = _todayStart;
    final expenseService = await _database.expenseService;
    final expenses = await expenseService.getAllExpenses();
    final today = expenses
        .where((expense) => !expense.expenseDate.isBefore(start))
        .toList();
    final total = today.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    return l10n.chatAnswerExpensesToday(
      CurrencyUtils.formatRupiah(total),
      today.length,
    );
  }

  Future<String> _expensesThisMonth(AppLocalizations l10n) async {
    final start = _monthStart;
    final expenseService = await _database.expenseService;
    final expenses = await expenseService.getAllExpenses();
    final month = expenses
        .where((expense) => !expense.expenseDate.isBefore(start))
        .toList();
    final total = month.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    return l10n.chatAnswerExpensesThisMonth(
      CurrencyUtils.formatRupiah(total),
      month.length,
    );
  }

  Future<String> _wasteThisMonth(AppLocalizations l10n) async {
    final events = await WasteService(
      database: _database,
    ).getByDateRange(_monthStart, _now);
    if (events.isEmpty) return l10n.chatAnswerNoWasteThisMonth;
    final total = events.fold<double>(
      0,
      (sum, event) => sum + event.totalCost,
    );
    return l10n.chatAnswerWasteThisMonth(
      CurrencyUtils.formatRupiah(total),
      events.length,
    );
  }

  Future<String> _recentTransactions(AppLocalizations l10n) async {
    final all = (await _allTransactions())
        .where((transaction) => !transaction.isVoided)
        .toList()
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    if (all.isEmpty) return l10n.chatAnswerNoTransactions;
    final lines = all.take(5).map((transaction) {
      final items = transaction.effectiveItems
          .map((item) => '${item.productName} ×${item.quantity}')
          .join(', ');
      return l10n.chatAnswerTransactionLine(
        DateFormat('dd/MM HH:mm').format(transaction.transactionDate),
        _paymentLabel(transaction.paymentMethod.name, l10n),
        CurrencyUtils.formatRupiah(transaction.netTotal),
        items.isEmpty ? '-' : items,
      );
    }).join('\n');
    return l10n.chatAnswerRecentTransactions(lines);
  }

  Future<String> _shiftSummary(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final start = _shiftStart(settings);
    if (start == null) return l10n.chatAnswerShiftInactive;
    final all = await _allTransactions();
    final transactions = all
        .where(
          (transaction) =>
              !transaction.isVoided &&
              !transaction.transactionDate.isBefore(start),
        )
        .toList();
    final summary = await _salesSummary(transactions);
    return l10n.chatAnswerShiftSummary(
      DateFormat('dd/MM/yyyy HH:mm').format(start),
      CurrencyUtils.formatRupiah(summary.revenue),
      summary.transactions,
      summary.items,
    );
  }

  Future<String> _shiftItems(AppLocalizations l10n, AppSettings settings) async {
    final start = _shiftStart(settings);
    if (start == null) return l10n.chatAnswerShiftInactive;
    final all = await _allTransactions();
    final transactions = all
        .where((transaction) => !transaction.transactionDate.isBefore(start))
        .toList();
    final lines = _paymentLines(transactions, l10n);
    if (lines.isEmpty) return l10n.chatAnswerShiftNoItems;
    return l10n.chatAnswerShiftItems(lines);
  }

  Future<String> _expectedCash(
    AppLocalizations l10n,
    AppSettings settings,
  ) async {
    final start = _shiftStart(settings);
    if (start == null) return l10n.chatAnswerShiftInactive;
    final all = await _allTransactions();
    final cashSales = all
        .where(
          (transaction) =>
              !transaction.isVoided &&
              transaction.paymentMethod == PaymentMethod.cash &&
              !transaction.transactionDate.isBefore(start),
        )
        .fold<double>(0, (sum, transaction) => sum + transaction.netTotal);

    final expenseService = await _database.expenseService;
    final expenses = await expenseService.getAllExpenses();
    final drawerExpenses = expenses
        .where(
          (expense) =>
              expense.paidFromDrawer &&
              !expense.expenseDate.isBefore(start),
        )
        .fold<double>(0, (sum, expense) => sum + expense.amount);

    final expected = settings.shiftOpeningCash + cashSales - drawerExpenses;
    return l10n.chatAnswerExpectedCash(
      CurrencyUtils.formatRupiah(expected),
      CurrencyUtils.formatRupiah(settings.shiftOpeningCash),
      CurrencyUtils.formatRupiah(cashSales),
      CurrencyUtils.formatRupiah(drawerExpenses),
    );
  }

  Future<String> _lowStock(AppLocalizations l10n) async {
    final inventory = await _database.getAllInventoryItems();
    final low = inventory.where((item) => item.isLowStock).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    if (low.isEmpty) return l10n.chatAnswerNoLowStock;
    final lines = [
      for (var i = 0; i < low.length; i++)
        l10n.chatAnswerLowStockLine(
          i + 1,
          low[i].name,
          CurrencyUtils.formatQuantity(low[i].quantity),
          low[i].unit,
        ),
    ].join('\n');
    return l10n.chatAnswerLowStock(lines);
  }

  Future<String> _expiringSoon(AppLocalizations l10n) async {
    final inventory = await _database.getAllInventoryItems();
    final now = _now;
    final soon = inventory.where((item) {
      final expiry = item.expiryDate;
      if (expiry == null) return false;
      if (now.isAfter(expiry)) return true;
      return expiry.difference(now).inDays <= 7;
    }).toList()..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
    if (soon.isEmpty) return l10n.chatAnswerNoExpiringSoon;
    final lines = [
      for (var i = 0; i < soon.length; i++)
        l10n.chatAnswerExpiringLine(
          i + 1,
          soon[i].name,
          DateFormat('dd/MM/yyyy').format(soon[i].expiryDate!),
        ),
    ].join('\n');
    return l10n.chatAnswerExpiringSoon(lines);
  }

  Future<String> _inventoryValue(AppLocalizations l10n) async {
    final inventory = await _database.getAllInventoryItems();
    final total = inventory.fold<double>(
      0,
      (sum, item) => sum + item.totalCost,
    );
    return l10n.chatAnswerInventoryValue(
      CurrencyUtils.formatRupiah(total),
      inventory.length,
    );
  }
}
