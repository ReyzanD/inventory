import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/shift_report.dart';

ShiftReport _report({Map<String, double>? breakdown}) {
  final closedAt = DateTime(2026, 12, 12, 17, 30);
  return ShiftReport(
    id: 'shift_1',
    startedAt: DateTime(2026, 12, 12, 8),
    closedAt: closedAt,
    cashierName: 'Sari',
    storeName: 'Toko Sari',
    transactionCount: 12,
    totalSales: 500000,
    cashSales: 300000,
    drawerExpenses: 20000,
    openingCash: 100000,
    expectedCash: 380000,
    countedCash: 380000,
    cogs: 200000,
    grossProfit: 300000,
    paymentBreakdown: breakdown ?? const {'cash': 300000, 'eWallet': 200000},
  );
}

void main() {
  group('ShiftReport payment breakdown', () {
    test('round-trips through toMap/fromMap as JSON', () {
      final restored = ShiftReport.fromMap(_report().toMap());

      expect(restored.paymentBreakdown, {
        'cash': 300000,
        'eWallet': 200000,
      });
      expect(restored.hasPaymentBreakdown, isTrue);
      expect(restored.totalSales, 500000);
    });

    test('stores null and reads back an empty map when no breakdown', () {
      final map = _report(breakdown: const {}).toMap();

      expect(map['paymentBreakdown'], isNull);
      final restored = ShiftReport.fromMap(map);
      expect(restored.paymentBreakdown, isEmpty);
      expect(restored.hasPaymentBreakdown, isFalse);
    });

    test('ignores malformed stored JSON', () {
      final map = _report().toMap()..['paymentBreakdown'] = 'not-json';

      final restored = ShiftReport.fromMap(map);
      expect(restored.paymentBreakdown, isEmpty);
      expect(restored.hasPaymentBreakdown, isFalse);
    });

    test('decodes numeric values that were stored as strings', () {
      final map = _report().toMap()
        ..['paymentBreakdown'] = jsonEncode({
          'cash': '150000',
          'card': 75000,
        });

      final restored = ShiftReport.fromMap(map);
      expect(restored.paymentBreakdown, {'cash': 150000, 'card': 75000});
    });
  });
}
