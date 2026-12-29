import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';
import '../services/local_database_service.dart';
import '../themes/app_colors.dart';
import '../themes/app_theme.dart';
import '../utils/currency_utils.dart';
import '../widgets/common/read_only_badge.dart';
import '../widgets/shell/shell_models.dart';

typedef SalesMixLoader = Future<Map<String, int>> Function(int days);

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Laporan produk berdasarkan unit yang benar-benar terjual.
///
/// Halaman ini hanya untuk membaca data. Tidak ada aksi tambah, ubah, atau
/// hapus di sini; pengelolaan produk tetap dilakukan di layar Produk.
class ProductSalesReportScreen extends StatefulWidget {
  final String? title;
  final Map<String, int>? initialSalesMix;
  final int days;
  final SalesMixLoader? salesMixLoader;

  const ProductSalesReportScreen({
    super.key,
    this.title,
    this.initialSalesMix,
    this.days = 30,
    this.salesMixLoader,
  });

  @override
  State<ProductSalesReportScreen> createState() =>
      _ProductSalesReportScreenState();
}

class _ProductSalesReportScreenState extends State<ProductSalesReportScreen> {
  late Map<String, int> _salesMix;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _salesMix = Map<String, int>.from(widget.initialSalesMix ?? const {});
    _loadSalesMix();
  }

  Future<void> _loadSalesMix() async {
    try {
      final loader = widget.salesMixLoader ?? _loadFromDatabase;
      final mix = await loader(widget.days);
      if (!mounted) return;
      setState(() {
        _salesMix = mix;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, int>> _loadFromDatabase(int days) async {
    final posService = await LocalDatabaseService.shared.posTransactionService;
    return posService.getProductSalesMixLastDays(days: days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: const Key('product-sales-report-screen'),
      appBar: PageHeader(
        title: widget.title ?? l10n?.topProducts ?? 'Produk Teratas',
        subtitle:
            l10n?.productSalesReportSubtitle ??
            'Diurutkan dari unit yang benar-benar terjual dalam 30 hari terakhir.',
        actions: const [ReadOnlyBadge()],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, _) {
          final productsById = <String, Product>{
            for (final product in provider.archivedProducts)
              product.id: product,
            for (final product in provider.products) product.id: product,
          };
          final rows =
              productsById.values.map((product) {
                final units = _salesMix[product.id] ?? 0;
                return _ProductSalesRow(
                  product: product,
                  units: units,
                  estimatedValue: units * product.sellingPrice,
                );
              }).toList()..sort((a, b) {
                final byUnits = b.units.compareTo(a.units);
                if (byUnits != 0) return byUnits;
                final byValue = b.estimatedValue.compareTo(a.estimatedValue);
                if (byValue != 0) return byValue;
                return a.product.name.toLowerCase().compareTo(
                  b.product.name.toLowerCase(),
                );
              });

          final totalUnits = rows.fold<int>(0, (sum, row) => sum + row.units);
          final totalValue = rows.fold<double>(
            0,
            (sum, row) => sum + row.estimatedValue,
          );
          final topRow = rows.where((row) => row.units > 0).firstOrNull;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_isLoading) const LinearProgressIndicator(minHeight: 2),
              if (_isLoading) const SizedBox(height: 8),
              _ReportSummary(
                children: [
                  _SummaryStat(
                    key: const Key('product-sales-top-product'),
                    label: l10n?.topSellingProductLabel ?? 'Produk Paling Laku',
                    value: topRow?.product.name ?? '-',
                    hint: topRow == null
                        ? null
                        : '${topRow.units} ${l10n?.soldLabel ?? 'terjual'}',
                    accent: colors.accent,
                  ),
                  _SummaryStat(
                    key: const Key('product-sales-total-units'),
                    label: l10n?.totalUnitsSoldLabel ?? 'Total Unit Terjual',
                    value: '$totalUnits',
                  ),
                  _SummaryStat(
                    key: const Key('product-sales-total-value'),
                    label:
                        l10n?.totalEstimatedValueLabel ??
                        'Total Estimasi Nilai',
                    value: CurrencyUtils.formatRupiah(totalValue),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? InventoryTheme.darkSurface : colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _ReportTableHeader(
                      surface: isDark
                          ? InventoryTheme.darkRail
                          : const Color(0xFFF8FAFC),
                      border: colors.border,
                      muted: colors.muted,
                      columns: [
                        const SizedBox(width: 44, child: Text('#')),
                        Expanded(
                          flex: 5,
                          child: Text(l10n?.productName ?? 'Nama Produk'),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            l10n?.soldColumn ?? 'Terjual',
                            textAlign: TextAlign.right,
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            l10n?.estimatedValueColumn ?? 'Estimasi Nilai',
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                    if (rows.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          l10n?.noProductsFound ?? 'Tidak ada produk ditemukan',
                          style: TextStyle(fontSize: 13, color: colors.muted),
                        ),
                      )
                    else
                      for (var index = 0; index < rows.length; index++)
                        _ProductSalesTableRow(
                          key: Key(
                            'product-sales-row-${rows[index].product.id}',
                          ),
                          index: index,
                          row: rows[index],
                          isLast: index == rows.length - 1,
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n?.readOnlyReportNote ??
                    'Halaman ini hanya untuk melihat data.',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProductSalesRow {
  final Product product;
  final int units;
  final double estimatedValue;

  const _ProductSalesRow({
    required this.product,
    required this.units,
    required this.estimatedValue,
  });
}

class _ReportSummary extends StatelessWidget {
  final List<Widget> children;

  const _ReportSummary({required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? InventoryTheme.darkSurface : colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 42,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: colors.border,
              ),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final String? hint;
  final Color? accent;

  const _SummaryStat({
    super.key,
    required this.label,
    required this.value,
    this.hint,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colors.muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: accent ?? colors.onSurface,
          ),
        ),
        if (hint != null)
          Text(
            hint!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
      ],
    );
  }
}

class _ReportTableHeader extends StatelessWidget {
  final Color surface;
  final Color border;
  final Color muted;
  final List<Widget> columns;

  const _ReportTableHeader({
    required this.surface,
    required this.border,
    required this.muted,
    required this.columns,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: muted,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: surface,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: DefaultTextStyle.merge(
        style: style,
        child: Row(children: columns),
      ),
    );
  }
}

class _ProductSalesTableRow extends StatelessWidget {
  final int index;
  final _ProductSalesRow row;
  final bool isLast;

  const _ProductSalesTableRow({
    super.key,
    required this.index,
    required this.row,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: index == 0 ? colors.accent : colors.muted,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    row.product.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${row.units}',
              key: Key('product-sales-sold-${row.product.id}'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? colors.onSurface : const Color(0xFF1A1C1B),
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              CurrencyUtils.formatRupiah(row.estimatedValue),
              key: Key('product-sales-value-${row.product.id}'),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
                fontFeatures: _tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
