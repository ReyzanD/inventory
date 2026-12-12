import 'expense.dart';
import 'pos_transaction.dart';

/// Satu baris HPP untuk item yang terjual pada periode laporan.
class CogsBreakdownLine {
  final String productId;
  final String productName;
  final String? variantName;
  final int quantity;
  final double unitCogs;

  const CogsBreakdownLine({
    this.productId = '',
    required this.productName,
    this.variantName,
    required this.quantity,
    required this.unitCogs,
  });

  double get totalCogs => unitCogs * quantity;
}

/// Kontribusi satu produk terhadap laba kotor pada periode laporan.
class ProductProfitLine {
  final String productId;
  final String productName;
  final int quantity;
  final double revenue;
  final double cogs;

  const ProductProfitLine({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.revenue,
    required this.cogs,
  });

  double get profit => revenue - cogs;
}

/// Rincian sumber angka KPI keuangan untuk satu rentang tanggal.
///
/// Dashboard hanya menyimpan ringkasan; layar detail memuat rincian ini agar
/// keenam kartu bisa memakai satu tampilan detail yang sama.
class FinancialBreakdown {
  final List<PosTransaction> transactions;
  final List<CogsBreakdownLine> cogsLines;
  final List<Expense> expenses;
  final double revenue;
  final double cogs;
  final double totalExpenses;

  const FinancialBreakdown({
    required this.transactions,
    required this.cogsLines,
    required this.expenses,
    required this.revenue,
    required this.cogs,
    required this.totalExpenses,
  });

  double get grossProfit => revenue - cogs;

  double get netProfit => grossProfit - totalExpenses;

  double get profitMargin => revenue > 0 ? (netProfit / revenue) * 100 : 0;

  /// Produk diurutkan dari laba kotor terbesar, untuk ringkasan "produk paling
  /// menguntungkan" di layar rincian HPP.
  List<ProductProfitLine> get topProductProfits {
    final cogsByProduct = <String, double>{};
    final quantityByProduct = <String, int>{};
    final nameByProduct = <String, String>{};
    for (final line in cogsLines) {
      final key = line.productId.isNotEmpty
          ? line.productId
          : 'name:${line.productName}';
      cogsByProduct[key] = (cogsByProduct[key] ?? 0) + line.totalCogs;
      quantityByProduct[key] = (quantityByProduct[key] ?? 0) + line.quantity;
      nameByProduct[key] = line.productName;
    }

    final revenueByProduct = <String, double>{};
    for (final transaction in transactions) {
      for (final item in transaction.items) {
        final key = item.productId.isNotEmpty
            ? item.productId
            : 'name:${item.productName}';
        revenueByProduct[key] =
            (revenueByProduct[key] ?? 0) + item.totalItemPrice;
        nameByProduct.putIfAbsent(key, () => item.productName);
        quantityByProduct.putIfAbsent(key, () => item.quantity);
      }
    }

    final lines = <ProductProfitLine>[];
    for (final entry in revenueByProduct.entries) {
      lines.add(
        ProductProfitLine(
          productId: entry.key,
          productName: nameByProduct[entry.key] ?? '',
          quantity: quantityByProduct[entry.key] ?? 0,
          revenue: entry.value,
          cogs: cogsByProduct[entry.key] ?? 0,
        ),
      );
    }
    lines.sort((a, b) => b.profit.compareTo(a.profit));
    return lines;
  }
}
