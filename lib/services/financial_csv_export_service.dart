import 'package:csv/csv.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../models/financial_breakdown.dart';

/// Menyusun laporan keuangan sebagai CSV yang bisa dibuka di spreadsheet.
class FinancialCsvExportService {
  static final DateFormat _dateTime = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _date = DateFormat('yyyy-MM-dd');

  String buildReportCsv({
    required FinancialBreakdown breakdown,
    required Map<String, dynamic> summary,
    Map<String, dynamic>? previous,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    String money(num value) => value.toStringAsFixed(2);

    final summaryRows = <List<dynamic>>[
      ['Laporan Keuangan'],
      [
        'Periode',
        startDate == null || endDate == null
            ? 'Semua waktu'
            : '${_date.format(startDate)} s/d ${_date.format(endDate)}',
      ],
      [],
      ['Metrik', 'Periode ini', 'Periode sebelumnya'],
      [
        'Pendapatan',
        money(summary['revenue'] as num? ?? 0),
        previous == null ? '' : money(previous['revenue'] as num? ?? 0),
      ],
      [
        'HPP',
        money(summary['cogs'] as num? ?? 0),
        previous == null ? '' : money(previous['cogs'] as num? ?? 0),
      ],
      [
        'Laba Kotor',
        money(summary['grossProfit'] as num? ?? 0),
        previous == null ? '' : money(previous['grossProfit'] as num? ?? 0),
      ],
      [
        'Pengeluaran',
        money(summary['expenses'] as num? ?? 0),
        previous == null ? '' : money(previous['expenses'] as num? ?? 0),
      ],
      [
        'Laba Bersih',
        money(summary['profit'] as num? ?? 0),
        previous == null ? '' : money(previous['profit'] as num? ?? 0),
      ],
      [
        'Margin (%)',
        (summary['profitMargin'] as num? ?? 0).toStringAsFixed(2),
        previous == null
            ? ''
            : (previous['profitMargin'] as num? ?? 0).toStringAsFixed(2),
      ],
    ];

    final transactionRows = <List<dynamic>>[
      [],
      ['Transaksi'],
      ['Tanggal', 'ID', 'Metode', 'Item', 'Total'],
      for (final transaction in breakdown.transactions)
        [
          _dateTime.format(transaction.transactionDate),
          transaction.id,
          transaction.paymentMethod.name,
          transaction.items.fold<int>(0, (sum, item) => sum + item.quantity),
          money(transaction.total),
        ],
    ];

    final cogsRows = <List<dynamic>>[
      [],
      ['HPP per Item'],
      ['Produk', 'Varian', 'Qty', 'HPP/Unit', 'Total HPP'],
      for (final line in breakdown.cogsLines)
        [
          line.productName,
          line.variantName ?? '',
          line.quantity,
          money(line.unitCogs),
          money(line.totalCogs),
        ],
    ];

    final expenseRows = <List<dynamic>>[
      [],
      ['Pengeluaran'],
      ['Tanggal', 'Deskripsi', 'Kategori', 'Jumlah', 'Catatan'],
      for (final expense in breakdown.expenses)
        [
          _date.format(expense.expenseDate),
          expense.description,
          _categoryLabel(expense.category),
          money(expense.amount),
          expense.notes ?? '',
        ],
    ];

    return _joinSections([summaryRows, transactionRows, cogsRows, expenseRows]);
  }

  /// CSV ringkas untuk layar Laporan Keuangan (Laba Rugi/Arus Kas).
  String buildStatementCsv({
    required double revenue,
    required double cogs,
    required double expenses,
    required double profit,
    required double profitMargin,
    Map<String, dynamic>? previous,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final rows = <List<dynamic>>[
      ['Laporan Keuangan'],
      [
        'Periode',
        startDate == null || endDate == null
            ? 'Semua waktu'
            : '${_date.format(startDate)} s/d ${_date.format(endDate)}',
      ],
      [],
      ['Metrik', 'Periode ini', 'Periode sebelumnya'],
      ['Pendapatan', revenue.toStringAsFixed(2), _prev(previous, 'revenue')],
      ['HPP', cogs.toStringAsFixed(2), _prev(previous, 'cogs')],
      [
        'Laba Kotor',
        (revenue - cogs).toStringAsFixed(2),
        _prev(previous, 'grossProfit'),
      ],
      ['Pengeluaran', expenses.toStringAsFixed(2), _prev(previous, 'expenses')],
      ['Laba Bersih', profit.toStringAsFixed(2), _prev(previous, 'profit')],
      [
        'Margin (%)',
        profitMargin.toStringAsFixed(2),
        previous == null
            ? ''
            : (previous['profitMargin'] as num? ?? 0).toStringAsFixed(2),
      ],
    ];
    return _joinSections([rows]);
  }

  String _prev(Map<String, dynamic>? previous, String key) {
    if (previous == null) return '';
    return (previous[key] as num? ?? 0).toStringAsFixed(2);
  }

  String _joinSections(List<List<List<dynamic>>> sections) {
    return sections
        .map((rows) => const ListToCsvConverter().convert(rows))
        .join('\r\n\r\n');
  }

  String _categoryLabel(ExpenseCategory category) {
    return Expense(
      id: '',
      description: '',
      amount: 0,
      category: category,
      expenseDate: DateTime.now(),
      dateCreated: DateTime.now(),
    ).categoryName;
  }
}
