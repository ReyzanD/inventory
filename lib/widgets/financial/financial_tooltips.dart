/// Penjelasan singkat istilah keuangan yang tampil sebagai tooltip.
abstract final class FinancialTooltips {
  static const revenue =
      'Total penjualan periode ini, belum dikurangi HPP dan biaya operasional.';
  static const expenses =
      'Biaya operasional periode ini, seperti sewa, gaji, listrik, dan perlengkapan.';
  static const cogs =
      'Harga Pokok Penjualan: nilai bahan yang terpakai untuk produk terjual (resep × harga bahan).';
  static const grossProfit =
      'Pendapatan − HPP. Untung dari penjualan sebelum biaya operasional.';
  static const netProfit =
      'Laba kotor − pengeluaran. Untung akhir setelah semua biaya.';
  static const profitMargin = 'Laba bersih ÷ pendapatan × 100%.';

  static const waitDuration = Duration(milliseconds: 300);
}
