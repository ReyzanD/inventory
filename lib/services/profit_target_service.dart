import '../utils/profit_target.dart';
import 'financial_service.dart';
import 'local_database_service.dart';
import 'settings_service.dart';

/// Hasil pembacaan target keuntungan untuk satu periode.
class ProfitTargetProgress {
  final double target;
  final ProfitTargetPeriod period;
  final double profit;
  final int soldUnits;

  const ProfitTargetProgress({
    required this.target,
    required this.period,
    required this.profit,
    required this.soldUnits,
  });

  bool get hasTarget => target > 0;

  /// Sisa laba yang masih harus dicapai (tidak pernah negatif).
  double get remaining =>
      (target - profit).clamp(0, double.infinity).toDouble();

  /// Rata-rata laba bersih per unit yang terjual pada periode ini.
  double get averageProfitPerUnit =>
      soldUnits > 0 && profit > 0 ? profit / soldUnits : 0;
}

/// Membaca target keuntungan dari Pengaturan lalu menghitung laba periode
/// berjalan, dipakai kartu progres di dashboard.
class ProfitTargetService {
  final SettingsService _settingsService;
  final Future<FinancialService> Function() _financialService;

  ProfitTargetService({
    SettingsService? settingsService,
    Future<FinancialService> Function()? financialService,
  }) : _settingsService = settingsService ?? SettingsService(),
       _financialService = financialService ?? _defaultFinancialService;

  static Future<FinancialService> _defaultFinancialService() async {
    final databaseService = LocalDatabaseService.shared;
    return FinancialService(
      posTransactionService: await databaseService.posTransactionService,
      expenseService: await databaseService.expenseService,
      productLoader: () => databaseService.getAllProducts(),
      inventoryLoader: () => databaseService.getAllInventoryItems(),
    );
  }

  /// Mengembalikan `null` bila target atau data keuangan tidak terbaca, supaya
  /// pemanggil bisa menyembunyikan kartu alih-alih menampilkan angka salah.
  Future<ProfitTargetProgress?> load() async {
    try {
      final settings = await _settingsService.loadSettings();
      final period = profitTargetPeriodFromName(settings.profitTargetPeriod);
      final range = profitTargetRange(period);
      final service = await _financialService();

      final summary = await service.getFinancialSummary(
        startDate: range.start,
        endDate: range.end,
      );

      var soldUnits = 0;
      try {
        soldUnits = await service.getSoldUnitCount(
          startDate: range.start,
          endDate: range.end,
        );
      } catch (_) {
        // Estimasi unit opsional.
      }

      return ProfitTargetProgress(
        target: settings.profitTarget,
        period: period,
        profit: (summary['profit'] as num).toDouble(),
        soldUnits: soldUnits,
      );
    } catch (_) {
      return null;
    }
  }
}
