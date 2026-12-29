import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/financial_breakdown.dart';
import '../models/financial_kpi_metric.dart';
import '../models/pos_transaction.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/financial_service.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../utils/error_handler.dart';
import '../widgets/financial/expenses_category_chart.dart';
import '../widgets/financial/revenue_payment_chart.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

const List<FontFeature> _tabularFigures = [FontFeature.tabularFigures()];

/// Satu layar detail dipakai untuk semua KPI; tiap nilai hanya memilih
/// rincian yang ditampilkan.
extension FinancialKpiMetricInfo on FinancialKpiMetric {
  String title([AppLocalizations? l10n]) => switch (this) {
    FinancialKpiMetric.revenue => l10n?.revenue ?? 'Pendapatan',
    FinancialKpiMetric.cogs => l10n?.cogsShort ?? 'HPP',
    FinancialKpiMetric.grossProfit => l10n?.grossProfit ?? 'Laba Kotor',
    FinancialKpiMetric.expenses => l10n?.expenses ?? 'Pengeluaran',
    FinancialKpiMetric.netProfit => l10n?.netProfit ?? 'Laba Bersih',
    FinancialKpiMetric.margin => l10n?.profitMarginKpi ?? 'Margin Laba',
  };

  String description([AppLocalizations? l10n]) => switch (this) {
    FinancialKpiMetric.revenue =>
      l10n?.revenueDetailDescription ??
          'Daftar transaksi penjualan pada periode ini.',
    FinancialKpiMetric.cogs =>
      l10n?.cogsDetailSubtitle ?? 'HPP per item yang terjual pada periode ini.',
    FinancialKpiMetric.grossProfit =>
      l10n?.revenueCalcHint ??
          'Pendapatan dikurangi HPP, sebelum biaya operasional.',
    FinancialKpiMetric.expenses =>
      l10n?.expensesCalcHint ?? 'Pengeluaran operasional pada periode ini.',
    FinancialKpiMetric.netProfit =>
      l10n?.grossProfitCalcHint ??
          'Laba kotor dikurangi pengeluaran pada periode ini.',
    FinancialKpiMetric.margin =>
      l10n?.marginCalcHint ?? 'Perbandingan laba bersih terhadap pendapatan.',
  };

  IconData get icon => switch (this) {
    FinancialKpiMetric.revenue => AppIcons.revenue,
    FinancialKpiMetric.cogs => AppIcons.cost,
    FinancialKpiMetric.grossProfit => AppIcons.profit,
    FinancialKpiMetric.expenses => AppIcons.cost,
    FinancialKpiMetric.netProfit => AppIcons.profit,
    FinancialKpiMetric.margin => AppIcons.chart,
  };
}

/// Layar rincian satu KPI keuangan.
///
/// [financialService] dan rentang tanggal dioper dari dashboard supaya angka
/// rincian selalu memakai sumber dan periode yang sama dengan kartunya.
class FinancialKpiDetailScreen extends StatefulWidget {
  final FinancialService financialService;
  final FinancialKpiMetric metric;
  final DateTime? startDate;
  final DateTime? endDate;
  final String periodLabel;

  const FinancialKpiDetailScreen({
    super.key,
    required this.financialService,
    required this.metric,
    required this.periodLabel,
    this.startDate,
    this.endDate,
  });

  @override
  State<FinancialKpiDetailScreen> createState() =>
      _FinancialKpiDetailScreenState();
}

class _FinancialKpiDetailScreenState extends State<FinancialKpiDetailScreen> {
  FinancialBreakdown? _breakdown;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final breakdown = await widget.financialService.getFinancialBreakdown(
        startDate: widget.startDate,
        endDate: widget.endDate,
      );
      if (!mounted) return;
      setState(() {
        _breakdown = breakdown;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        error,
        customMessage:
            '${AppLocalizations.of(context)?.loadDetailsFailed ?? 'Gagal memuat rincian'} ${widget.metric.title(AppLocalizations.of(context))}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageHeader(
        title: widget.metric.title(l10n),
        subtitle: widget.metric.description(l10n),
        forceBackButton: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _breakdown == null
          ? _buildLoadFailed()
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: FinancialKpiDetailView(
                      icon: widget.metric.icon,
                      valueText: _valueText(_breakdown!),
                      periodLabel: widget.periodLabel,
                      accent: _accent(context, _breakdown!),
                      sections: _sections(_breakdown!, l10n),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLoadFailed() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 44,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)?.loadDetailsFailed ??
                'Gagal memuat rincian',
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(
              AppLocalizations.of(context)?.retry ?? 'Coba Lagi',
            ),
          ),
        ],
      ),
    );
  }

  String _valueText(FinancialBreakdown breakdown) {
    return switch (widget.metric) {
      FinancialKpiMetric.revenue => CurrencyUtils.formatRupiah(
        breakdown.revenue,
      ),
      FinancialKpiMetric.cogs => CurrencyUtils.formatRupiah(breakdown.cogs),
      FinancialKpiMetric.grossProfit => CurrencyUtils.formatRupiah(
        breakdown.grossProfit,
      ),
      FinancialKpiMetric.expenses => CurrencyUtils.formatRupiah(
        breakdown.totalExpenses,
      ),
      FinancialKpiMetric.netProfit => CurrencyUtils.formatRupiah(
        breakdown.netProfit,
      ),
      FinancialKpiMetric.margin =>
        '${breakdown.profitMargin.toStringAsFixed(2)}%',
    };
  }

  Color _accent(BuildContext context, FinancialBreakdown breakdown) {
    // Di tema gelap emerald dibuat lebih terang supaya nilai KPI dan Total
    // Pendapatan tetap terbaca jelas di atas kartu gelap.
    final emerald = context.appColors.success;
    final rose = context.appColors.danger;
    final amber = context.appColors.warning;

    return switch (widget.metric) {
      FinancialKpiMetric.revenue => emerald,
      FinancialKpiMetric.cogs => amber,
      FinancialKpiMetric.grossProfit =>
        breakdown.grossProfit >= 0 ? emerald : rose,
      FinancialKpiMetric.expenses => rose,
      FinancialKpiMetric.netProfit => breakdown.netProfit >= 0 ? emerald : rose,
      FinancialKpiMetric.margin => breakdown.profitMargin >= 0 ? emerald : rose,
    };
  }

  List<FinancialDetailSection> _sections(
    FinancialBreakdown breakdown,
    AppLocalizations? l10n,
  ) {
    return switch (widget.metric) {
      FinancialKpiMetric.revenue => [
        FinancialDetailSection(
          title: l10n?.salesTransactions ?? 'Transaksi Penjualan',
          emptyMessage:
              l10n?.noTransactionsInPeriod ??
              'Belum ada transaksi pada periode ini.',
          entries: [
            for (final transaction in breakdown.transactions)
              FinancialDetailEntry(
                title: _transactionTitle(transaction),
                subtitle:
                    '${_paymentLabel(transaction, l10n)} · '
                    '${l10n?.transactionItemsCount('${transaction.items.length}') ?? '${transaction.items.length} barang'} · '
                    '${DateFormat('dd/MM/yyyy HH:mm').format(transaction.transactionDate)}',
                amountText: CurrencyUtils.formatRupiah(transaction.total),
              ),
          ],
          totalLabel: l10n?.totalRevenue ?? 'Total Pendapatan',
          totalValue: CurrencyUtils.formatRupiah(breakdown.revenue),
        ),
      ],
      FinancialKpiMetric.cogs => [
        FinancialDetailSection(
          title: l10n?.cogsDetailTitle ?? 'HPP Item Terjual',
          emptyMessage:
              l10n?.noItemsSoldInPeriod ??
              'Belum ada item terjual pada periode ini.',
          entries: [
            for (final line in breakdown.cogsLines)
              FinancialDetailEntry(
                title: line.variantName == null
                    ? line.productName
                    : '${line.productName} · ${line.variantName}',
                subtitle:
                    '${line.quantity} × '
                    '${CurrencyUtils.formatRupiah(line.unitCogs)} ${l10n?.perUnit ?? 'per unit'}',
                amountText: CurrencyUtils.formatRupiah(line.totalCogs),
              ),
          ],
          totalLabel: l10n?.totalCogs ?? 'Total HPP',
          totalValue: CurrencyUtils.formatRupiah(breakdown.cogs),
        ),
        FinancialDetailSection(
          title: l10n?.topProfitableProducts ?? 'Produk Paling Menguntungkan',
          emptyMessage:
              l10n?.noSoldProductsInPeriod ??
              'Belum ada produk terjual pada periode ini.',
          entries: [
            for (final product in breakdown.topProductProfits.take(5))
              FinancialDetailEntry(
                title: product.productName,
                subtitle:
                    '${product.quantity} ${l10n?.soldLabel ?? 'terjual'} · '
                    '${l10n?.cogsShort ?? 'HPP'} ${CurrencyUtils.formatRupiah(product.cogs)}',
                amountText: CurrencyUtils.formatRupiah(product.profit),
              ),
          ],
          totalLabel: l10n?.grossProfit ?? 'Laba Kotor',
          totalValue: CurrencyUtils.formatRupiah(breakdown.grossProfit),
        ),
      ],
      FinancialKpiMetric.expenses => [
        FinancialDetailSection(
          title: l10n?.expensesDetailTitle ?? 'Pengeluaran Operasional',
          emptyMessage:
              l10n?.noExpensesInPeriod ??
              'Belum ada pengeluaran pada periode ini.',
          entries: [
            for (final expense in breakdown.expenses)
              FinancialDetailEntry(
                title: expense.description,
                subtitle:
                    '${expenseCategoryLabel(expense.category, l10n)} · '
                    '${DateFormat('dd/MM/yyyy').format(expense.expenseDate)}',
                amountText: CurrencyUtils.formatRupiah(expense.amount),
              ),
          ],
          totalLabel: l10n?.totalExpenses ?? 'Total Pengeluaran',
          totalValue: CurrencyUtils.formatRupiah(breakdown.totalExpenses),
        ),
      ],
      FinancialKpiMetric.grossProfit => [
        FinancialDetailSection(
          title: l10n?.grossProfitCalcTitle ?? 'Perhitungan Laba Kotor',
          entries: [
            FinancialDetailEntry(
              title: l10n?.revenue ?? 'Pendapatan',
              amountText: CurrencyUtils.formatRupiah(breakdown.revenue),
            ),
            FinancialDetailEntry(
              title: l10n?.cogsShort ?? 'HPP',
              amountText: '− ${CurrencyUtils.formatRupiah(breakdown.cogs)}',
              isDeduction: true,
            ),
          ],
          totalLabel: l10n?.grossProfit ?? 'Laba Kotor',
          totalValue: CurrencyUtils.formatRupiah(breakdown.grossProfit),
        ),
      ],
      FinancialKpiMetric.netProfit => [
        FinancialDetailSection(
          title: l10n?.netProfitCalcTitle ?? 'Perhitungan Laba Bersih',
          entries: [
            FinancialDetailEntry(
              title: l10n?.revenue ?? 'Pendapatan',
              amountText: CurrencyUtils.formatRupiah(breakdown.revenue),
            ),
            FinancialDetailEntry(
              title: l10n?.cogsShort ?? 'HPP',
              amountText: '− ${CurrencyUtils.formatRupiah(breakdown.cogs)}',
              isDeduction: true,
            ),
            FinancialDetailEntry(
              title: l10n?.expenses ?? 'Pengeluaran',
              amountText:
                  '− ${CurrencyUtils.formatRupiah(breakdown.totalExpenses)}',
              isDeduction: true,
            ),
          ],
          totalLabel: l10n?.netProfit ?? 'Laba Bersih',
          totalValue: CurrencyUtils.formatRupiah(breakdown.netProfit),
        ),
      ],
      FinancialKpiMetric.margin => [
        FinancialDetailSection(
          title: l10n?.marginCalcTitle ?? 'Perhitungan Margin',
          entries: [
            FinancialDetailEntry(
              title: l10n?.netProfit ?? 'Laba Bersih',
              amountText: CurrencyUtils.formatRupiah(breakdown.netProfit),
            ),
            FinancialDetailEntry(
              title: l10n?.revenue ?? 'Pendapatan',
              amountText: CurrencyUtils.formatRupiah(breakdown.revenue),
            ),
          ],
          totalLabel: l10n?.profitMarginKpi ?? 'Margin Laba',
          totalValue: '${breakdown.profitMargin.toStringAsFixed(2)}%',
        ),
      ],
    };
  }

  String _paymentLabel(PosTransaction transaction, AppLocalizations? l10n) {
    return transaction.paymentMethod == PaymentMethod.other
        ? (l10n?.otherPaymentLabel ?? 'Pembayaran lain')
        : paymentMethodLabel(transaction.paymentMethod, l10n);
  }

  String _transactionTitle(PosTransaction transaction) {
    if (transaction.items.isEmpty) {
      return AppLocalizations.of(context)?.transactionSingle ?? 'Transaksi';
    }
    // Format sama dengan ringkasan di Daftar Transaksi POS.
    return transaction.items
        .map(
          (item) => item.quantity > 1
              ? '${item.productName} ×${item.quantity}'
              : item.productName,
        )
        .join(', ');
  }
}

class FinancialDetailEntry {
  final String title;
  final String? subtitle;
  final String amountText;
  final bool isDeduction;

  const FinancialDetailEntry({
    required this.title,
    this.subtitle,
    required this.amountText,
    this.isDeduction = false,
  });
}

class FinancialDetailSection {
  final String title;
  final List<FinancialDetailEntry> entries;
  final String? totalLabel;
  final String? totalValue;
  final String? emptyMessage;

  const FinancialDetailSection({
    required this.title,
    required this.entries,
    this.totalLabel,
    this.totalValue,
    this.emptyMessage,
  });
}

/// Tampilan rincian yang dipakai bersama oleh semua kartu KPI.
class FinancialKpiDetailView extends StatelessWidget {
  final IconData icon;
  final String valueText;
  final String periodLabel;
  final Color accent;
  final List<FinancialDetailSection> sections;

  const FinancialKpiDetailView({
    super.key,
    required this.icon,
    required this.valueText,
    required this.periodLabel,
    required this.accent,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          valueText,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: accent,
                            letterSpacing: -0.5,
                            fontFeatures: _tabularFigures,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        periodLabel,
                        style: TextStyle(
                          fontSize: 13,
                          color: muted,
                          fontFeatures: _tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        for (final section in sections) ...[
          _DetailSectionCard(section: section, accent: accent),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  final FinancialDetailSection section;
  final Color accent;

  const _DetailSectionCard({required this.section, required this.accent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final rose = context.appColors.danger;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              section.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (section.entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  section.emptyMessage ??
                      (AppLocalizations.of(context)?.noDataInPeriod ??
                          'Tidak ada data pada periode ini.'),
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              )
            else ...[
              for (var i = 0; i < section.entries.length; i++) ...[
                if (i > 0) Divider(height: 16, color: theme.dividerColor),
                _DetailEntryRow(entry: section.entries[i], rose: rose),
              ],
            ],
            if (section.totalLabel != null) ...[
              const Divider(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      section.totalLabel!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    section.totalValue ?? '',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                      fontFeatures: _tabularFigures,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailEntryRow extends StatelessWidget {
  final FinancialDetailEntry entry;
  final Color rose;

  const _DetailEntryRow({required this.entry, required this.rose});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (entry.subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  entry.subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    fontFeatures: _tabularFigures,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          entry.amountText,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: entry.isDeduction ? rose : null,
            fontFeatures: _tabularFigures,
          ),
        ),
      ],
      ),
    );
  }
}
