import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/models/financial_breakdown.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/shift_report.dart';
import 'package:inventory/services/financial_csv_export_service.dart';
import 'package:inventory/services/store_handoff_service.dart';
import 'package:inventory/utils/financial_period.dart';

void main() {
  group('previousPeriodRange', () {
    test('returns the same-length range immediately before the period', () {
      final range = previousPeriodRange(
        start: DateTime(2026, 12, 8),
        end: DateTime(2026, 12, 12, 23, 59, 59, 999),
      );

      expect(range, isNotNull);
      expect(
        range!.end,
        DateTime(2026, 12, 8).subtract(const Duration(milliseconds: 1)),
      );
      expect(
        range.start,
        range.end!.subtract(
          DateTime(
            2026,
            12,
            12,
            23,
            59,
            59,
            999,
          ).difference(DateTime(2026, 12, 8)),
        ),
      );
    });

    test('has no comparison for all-time bounds', () {
      expect(previousPeriodRange(), isNull);
    });
  });

  group('product profit breakdown', () {
    test('aggregates revenue and COGS per product, best profit first', () {
      final breakdown = FinancialBreakdown(
        transactions: [
          PosTransaction(
            id: 't1',
            items: [
              PosTransactionItem(
                productId: 'p1',
                productName: 'Kopi',
                quantity: 2,
                unitPrice: 20000,
                totalItemPrice: 40000,
              ),
              PosTransactionItem(
                productId: 'p2',
                productName: 'Teh',
                quantity: 1,
                unitPrice: 15000,
                totalItemPrice: 15000,
              ),
            ],
            subtotal: 55000,
            tax: 0,
            discount: 0,
            total: 55000,
            transactionDate: DateTime(2026, 12, 10),
          ),
        ],
        cogsLines: const [
          CogsBreakdownLine(
            productId: 'p1',
            productName: 'Kopi',
            quantity: 2,
            unitCogs: 8000,
          ),
          CogsBreakdownLine(
            productId: 'p2',
            productName: 'Teh',
            quantity: 1,
            unitCogs: 12000,
          ),
        ],
        expenses: const [],
        revenue: 55000,
        cogs: 28000,
        totalExpenses: 0,
      );

      expect(breakdown.topProductProfits.first.productName, 'Kopi');
      expect(breakdown.topProductProfits.first.profit, 24000);
      expect(breakdown.topProductProfits.last.profit, 3000);
    });
  });

  group('shift report', () {
    test('computes over/short cash and survives a map round trip', () {
      final report = ShiftReport(
        id: 's1',
        startedAt: DateTime(2026, 12, 12, 8),
        closedAt: DateTime(2026, 12, 12, 17),
        cashierName: 'Sari',
        storeName: 'Bonanno',
        transactionCount: 4,
        totalSales: 250000,
        cashSales: 150000,
        drawerExpenses: 20000,
        openingCash: 100000,
        expectedCash: 230000,
        countedCash: 225000,
        cogs: 90000,
        grossProfit: 160000,
      );

      expect(report.variance, -5000);
      expect(report.hasVariance, isTrue);

      final restored = ShiftReport.fromMap(report.toMap());
      expect(restored.id, 's1');
      expect(restored.countedCash, 225000);
      expect(restored.variance, -5000);
    });

    test('shift payload keeps cash reconciliation fields', () {
      final service = StoreHandoffService();
      final json = service.buildShiftJson(
        storeName: 'Bonanno',
        cashierName: 'Sari',
        shiftStartedAt: DateTime(2026, 12, 12, 8),
        transactions: const [],
        openingCash: 100000,
        expectedCash: 230000,
        countedCash: 225000,
        cashSales: 150000,
        drawerExpenses: 20000,
      );

      final payload = service.tryParseShift(json)!;
      expect(payload.hasCashReconciliation, isTrue);
      expect(payload.expectedCash, 230000);
      expect(payload.cashVariance, -5000);
    });
  });

  group('financial CSV export', () {
    test('includes summary, transactions, COGS, and expenses sections', () {
      final service = FinancialCsvExportService();
      final breakdown = FinancialBreakdown(
        transactions: [
          PosTransaction(
            id: 't1',
            items: [
              PosTransactionItem(
                productId: 'p1',
                productName: 'Kopi',
                quantity: 1,
                unitPrice: 20000,
                totalItemPrice: 20000,
              ),
            ],
            subtotal: 20000,
            tax: 0,
            discount: 0,
            total: 20000,
            transactionDate: DateTime(2026, 12, 10),
          ),
        ],
        cogsLines: const [
          CogsBreakdownLine(
            productId: 'p1',
            productName: 'Kopi',
            quantity: 1,
            unitCogs: 8000,
          ),
        ],
        expenses: [
          Expense(
            id: 'e1',
            description: 'Listrik',
            amount: 50000,
            category: ExpenseCategory.utilities,
            expenseDate: DateTime(2026, 12, 9),
            dateCreated: DateTime(2026, 12, 9),
          ),
        ],
        revenue: 20000,
        cogs: 8000,
        totalExpenses: 50000,
      );

      final csv = service.buildReportCsv(
        breakdown: breakdown,
        summary: const {
          'revenue': 20000.0,
          'cogs': 8000.0,
          'grossProfit': 12000.0,
          'expenses': 50000.0,
          'profit': -38000.0,
          'profitMargin': -190.0,
        },
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );

      expect(csv, contains('Laporan Keuangan'));
      expect(csv, contains('Laba Bersih'));
      expect(csv, contains('Transaksi'));
      expect(csv, contains('HPP per Item'));
      expect(csv, contains('Pengeluaran'));
      expect(csv, contains('Listrik'));
    });
  });
}
