import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/models/financial_breakdown.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/services/financial_service.dart';
import 'package:inventory/services/profit_target_service.dart';
import 'package:inventory/services/settings_service.dart';
import 'package:inventory/utils/profit_target.dart';

class _StubSettingsService extends SettingsService {
  final AppSettings settings;
  final bool shouldThrow;

  _StubSettingsService(this.settings, {this.shouldThrow = false});

  @override
  Future<AppSettings> loadSettings() async {
    if (shouldThrow) throw StateError('preferences unavailable');
    return settings;
  }
}

class _FakeFinancialService implements FinancialService {
  final double profit;
  final int soldUnits;

  _FakeFinancialService({required this.profit, required this.soldUnits});

  @override
  Future<Map<String, dynamic>> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async => {'profit': profit, 'revenue': profit * 2, 'expenses': profit};

  @override
  Future<int> getSoldUnitCount({
    DateTime? startDate,
    DateTime? endDate,
  }) async => soldUnits;

  @override
  Future<FinancialBreakdown> getFinancialBreakdown({
    DateTime? startDate,
    DateTime? endDate,
  }) async => FinancialBreakdown(
    transactions: const [],
    cogsLines: const [],
    expenses: const [],
    revenue: profit * 2,
    cogs: 0,
    totalExpenses: profit,
  );

  @override
  Future<double> getTotalRevenue({
    DateTime? startDate,
    DateTime? endDate,
  }) async => profit * 2;

  @override
  Future<double> getTotalExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) async => profit;

  @override
  Future<double> getCostOfGoodsSold({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 0;

  @override
  Future<double> getGrossProfit({
    DateTime? startDate,
    DateTime? endDate,
  }) async => profit * 2;

  @override
  Future<double> getProfit({DateTime? startDate, DateTime? endDate}) async =>
      profit;

  @override
  Future<double> getProfitMargin({
    DateTime? startDate,
    DateTime? endDate,
  }) async => 50;

  @override
  Future<Map<PaymentMethod, double>> getRevenueByPaymentMethod({
    DateTime? startDate,
    DateTime? endDate,
  }) async => const {};

  @override
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    DateTime? startDate,
    DateTime? endDate,
  }) async => const {};
}

void main() {
  test('loads the target, period profit, and remaining amount', () async {
    final service = ProfitTargetService(
      settingsService: _StubSettingsService(
        AppSettings(profitTarget: 1000000, profitTargetPeriod: 'weekly'),
      ),
      financialService: () async =>
          _FakeFinancialService(profit: 600000, soldUnits: 40),
    );

    final progress = await service.load();

    expect(progress, isNotNull);
    expect(progress!.target, 1000000);
    expect(progress.period, ProfitTargetPeriod.weekly);
    expect(progress.profit, 600000);
    expect(progress.remaining, 400000);
    expect(progress.averageProfitPerUnit, 15000);
    expect(progress.hasTarget, isTrue);
  });

  test('remaining never goes below zero after passing the target', () async {
    final progress = await ProfitTargetService(
      settingsService: _StubSettingsService(AppSettings(profitTarget: 500000)),
      financialService: () async =>
          _FakeFinancialService(profit: 800000, soldUnits: 20),
    ).load();

    expect(progress!.remaining, 0);
    expect(progress.hasTarget, isTrue);
  });

  test('a target of zero still loads with no progress', () async {
    final progress = await ProfitTargetService(
      settingsService: _StubSettingsService(AppSettings()),
      financialService: () async =>
          _FakeFinancialService(profit: 0, soldUnits: 0),
    ).load();

    expect(progress, isNotNull);
    expect(progress!.hasTarget, isFalse);
    expect(progress.averageProfitPerUnit, 0);
  });

  test('returns null when settings cannot be read', () async {
    final progress = await ProfitTargetService(
      settingsService: _StubSettingsService(AppSettings(), shouldThrow: true),
      financialService: () async =>
          _FakeFinancialService(profit: 0, soldUnits: 0),
    ).load();

    expect(progress, isNull);
  });
}
