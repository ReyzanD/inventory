import '../../l10n/generated/app_localizations.dart';

/// Penjelasan singkat istilah keuangan yang tampil sebagai tooltip.
///
/// Teks mengikuti locale aktif lewat [AppLocalizations]; bila widget dipakai
/// tanpa delegate lokalisasi (mis. di unit test), teks Indonesia dipakai.
abstract final class FinancialTooltips {
  static String revenue(AppLocalizations? l10n) =>
      l10n?.revenueTooltip ??
      'Total penjualan periode ini, belum dikurangi HPP dan biaya operasional.';

  static String expenses(AppLocalizations? l10n) =>
      l10n?.expensesTooltip ??
      'Biaya operasional periode ini, seperti sewa, gaji, listrik, dan perlengkapan.';

  static String cogs(AppLocalizations? l10n) =>
      l10n?.cogsTooltip ??
      'Harga Pokok Penjualan: nilai bahan yang terpakai untuk produk terjual (resep × harga bahan).';

  static String grossProfit(AppLocalizations? l10n) =>
      l10n?.grossProfitTooltip ??
      'Pendapatan − HPP. Untung dari penjualan sebelum biaya operasional.';

  static String netProfit(AppLocalizations? l10n) =>
      l10n?.netProfitTooltip ??
      'Laba kotor − pengeluaran. Untung akhir setelah semua biaya.';

  static String profitMargin(AppLocalizations? l10n) =>
      l10n?.profitMarginTooltip ?? 'Laba bersih ÷ pendapatan × 100%.';

  static const waitDuration = Duration(milliseconds: 300);
}
