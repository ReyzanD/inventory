import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/dashboard_chart.dart';
import '../services/analytics_service.dart';
import '../services/financial_service.dart';
import '../services/local_database_service.dart';
import '../services/waste_service.dart';
import '../services/profit_target_service.dart';
import '../services/backup_service.dart';
import 'backup_restore_screen.dart';
import '../utils/profit_target.dart';
import '../themes/app_theme.dart';
import '../widgets/financial/profit_target_card.dart';
import 'inventory_cost_tracking_screen.dart';
import 'pdf_report_generator.dart';
import 'settings_screen.dart';
import 'product_sales_report_screen.dart';
import 'top_inventory_items_report_screen.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';
import '../widgets/shell/shell_models.dart';

class AnalyticsDashboard extends StatefulWidget {
  /// Optional service for tests/previews. Production leaves this null so the
  /// dashboard reads the local database.
  final FinancialService? financialService;

  const AnalyticsDashboard({super.key, this.financialService});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  /// Progres target keuntungan periode berjalan; null selama belum terbaca.
  ProfitTargetProgress? _targetProgress;

  /// HPP dan laba kotor dari transaksi POS; null selama belum terbaca.
  double? _cogs;
  double? _grossProfit;

  /// Rasio penjualan 30 hari terakhir per productId; kosong berarti fallback greedy.
  Map<String, int> _salesMix = const {};

  InventoryProvider? _inventoryProvider;
  Timer? _profitReloadTimer;
  bool _isLoadingProfitSummary = false;
  bool _profitReloadPending = false;

  /// Waktu backup terakhir; null bila belum pernah atau belum terbaca.
  DateTime? _lastBackupAt;
  bool _backupStatusLoaded = false;
  bool _backupReminderDismissed = false;

  @override
  void initState() {
    super.initState();
    _loadTargetProgress();
    _loadProfitSummary();
    _loadBackupStatus();
    // Provider utama sudah memuat data, tetapi pada cold start dashboard bisa
    // tampil lebih dulu dengan daftar kosong. Pastikan datanya dimuat sekali
    // lagi; pemanggilan kedua diabaikan bila pemuatan masih berjalan.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final provider = context.read<InventoryProvider>();
      if (provider.inventoryItems.isEmpty) {
        await provider.loadInventoryItems();
      }
      if (!mounted) return;
      if (provider.products.isEmpty) {
        await provider.loadProducts();
      }
    });
  }

  /// Muat kapan backup terakhir dibuat untuk pengingat di dasbor.
  Future<void> _loadBackupStatus() async {
    try {
      final last = await BackupService().lastBackupAt();
      if (!mounted) return;
      setState(() {
        _lastBackupAt = last;
        _backupStatusLoaded = true;
      });
    } catch (e) {
      debugPrint('Dashboard: gagal memuat waktu backup terakhir: $e');
    }
  }

  bool _shouldShowBackupReminder(InventoryProvider provider) {
    if (!_backupStatusLoaded || _backupReminderDismissed) return false;
    if (provider.inventoryItems.isEmpty && provider.products.isEmpty) {
      return false;
    }
    final last = _lastBackupAt;
    if (last == null) return true;
    return DateTime.now().difference(last).inDays >= 7;
  }

  Widget _buildBackupReminder(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF3B2F12)
        : const Color(0xFFFFF8E1);
    final borderColor = isDark
        ? const Color(0xFF8C6D1F)
        : const Color(0xFFFFD54F);
    final foreground = isDark
        ? const Color(0xFFFFE082)
        : const Color(0xFF795500);
    final last = _lastBackupAt;
    final body = last == null
        ? localizations.backupReminderNeverBody
        : localizations.backupReminderStaleBody(
            DateTime.now().difference(last).inDays.toString(),
          );

    return Container(
      key: const Key('dashboard-backup-reminder'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.backup_outlined, size: 22, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.backupReminderTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            key: const Key('dashboard-backup-reminder-action'),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BackupRestoreScreen()),
              );
              await _loadBackupStatus();
            },
            style: FilledButton.styleFrom(
              backgroundColor: isDark
                  ? const Color(0xFF5C4716)
                  : const Color(0xFFFFECB3),
              foregroundColor: foreground,
            ),
            child: Text(localizations.backupReminderAction),
          ),
          IconButton(
            key: const Key('dashboard-backup-reminder-dismiss'),
            tooltip: localizations.close,
            onPressed: () => setState(() => _backupReminderDismissed = true),
            icon: Icon(Icons.close, size: 18, color: foreground),
          ),
        ],
      ),
    );
  }

  /// Target dimuat terpisah dari data inventori supaya kegagalan penyimpanan
  /// preferensi tidak berpengaruh ke KPI lain.
  Future<void> _loadTargetProgress() async {
    final progress = await ProfitTargetService().load();
    if (!mounted || progress == null) return;
    setState(() => _targetProgress = progress);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<InventoryProvider>(context, listen: false);
    if (identical(provider, _inventoryProvider)) return;
    _inventoryProvider?.removeListener(_scheduleProfitReload);
    _inventoryProvider = provider;
    provider.addListener(_scheduleProfitReload);
  }

  /// Stok/produk berubah berarti HPP dan laba kotor ikut berubah. Debounce
  /// supaya pemuatan massal tidak memicu banyak query database berturut-turut.
  void _scheduleProfitReload() {
    _profitReloadTimer?.cancel();
    _profitReloadTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _loadProfitSummary();
    });
  }

  /// Muat HPP dan laba kotor untuk ringkasan keuangan. Dipisah dari data
  /// inventori supaya kegagalan membaca transaksi POS tidak menahan KPI lain.
  Future<void> _loadProfitSummary() async {
    if (_isLoadingProfitSummary) {
      _profitReloadPending = true;
      return;
    }
    _isLoadingProfitSummary = true;

    try {
      LocalDatabaseService? databaseService;
      final service =
          widget.financialService ??
          await () async {
            databaseService = LocalDatabaseService.shared;
            return FinancialService(
              posTransactionService:
                  await databaseService!.posTransactionService,
              expenseService: await databaseService!.expenseService,
              productLoader: () => databaseService!.getAllProducts(),
              inventoryLoader: () => databaseService!.getAllInventoryItems(),
              wasteLoader: () => WasteService().getAll(),
            );
          }();
      // Dashboard ini merangkum kondisi hari ini, jadi HPP dan laba kotor
      // memakai transaksi hari berjalan—bukan seluruh riwayat penjualan.
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
      final revenue = await service.getTotalRevenue(
        startDate: startOfDay,
        endDate: endOfDay,
      );
      final cogs = await service.getCostOfGoodsSold(
        startDate: startOfDay,
        endDate: endOfDay,
      );
      var salesMix = _salesMix;
      if (databaseService != null) {
        try {
          final posService = await databaseService!.posTransactionService;
          salesMix = await posService.getProductSalesMixLastDays(days: 30);
        } catch (e) {
          debugPrint('Dashboard: gagal memuat sales mix 30 hari: $e');
          salesMix = const {};
        }
      }
      if (!mounted) return;
      setState(() {
        _cogs = cogs;
        _grossProfit = revenue - cogs;
        _salesMix = salesMix;
      });
    } catch (e) {
      debugPrint('Dashboard: gagal memuat HPP/laba kotor: $e');
    } finally {
      _isLoadingProfitSummary = false;
      if (_profitReloadPending) {
        _profitReloadPending = false;
        if (mounted) unawaited(_loadProfitSummary());
      }
    }
  }

  @override
  void dispose() {
    _profitReloadTimer?.cancel();
    _inventoryProvider?.removeListener(_scheduleProfitReload);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        // Hitung ulang setiap build. Provider bisa memuat data secara
        // bertahap, jadi cache berbasis identitas list bisa tertinggal di 0.
        final analyticsData = AnalyticsService.calculateDashboardData(
          inventoryItems: provider.inventoryItems,
          products: provider.products,
          salesMix: _salesMix,
        );
        final localizations = AppLocalizations.of(context);
        return Scaffold(
          appBar: PageHeader(
            title: localizations!.dashboard,
            subtitle: localizations.dashboardSubtitle,
            actions: [
              OutlinedButton.icon(
                onPressed: () {
                  // Generate and download PDF report
                  generatePdfReport(
                    inventoryItems: provider.inventoryItems,
                    products: provider.products,
                  );
                },
                icon: Icon(AppIcons.pdf, size: 18),
                label: Text(localizations.exportPdf),
              ),
            ],
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_shouldShowBackupReminder(provider)) ...[
                          _buildBackupReminder(context, localizations),
                          const SizedBox(height: 20),
                        ],
                        // 1. Top KPI Summary Cards (4-Column Grid)
                        DashboardStatsRow(
                          inventoryItems: analyticsData['totalInventoryItems'],
                          products: analyticsData['totalProducts'],
                          totalValue: analyticsData['totalInventoryValue'],
                          lowStockItems: analyticsData['lowStockItems'],
                        ),

                        if (_targetProgress != null) ...[
                          const SizedBox(height: 20),
                          ProfitTargetCard(
                            target: _targetProgress!.target,
                            achieved: _targetProgress!.profit,
                            soldUnits: _targetProgress!.soldUnits,
                            periodLabel: profitTargetRangeLabel(
                              _targetProgress!.period,
                            ),
                            onConfigureTarget: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const SettingsScreen(
                                    focusProfitTarget: true,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],

                        const SizedBox(height: 20),

                        // 2. Mid-Section: 2-Column Bento Layout (Chart 5/12 + Financials 7/12)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 960;
                            final distributionCard = _buildDistributionCard(
                              context,
                              localizations,
                              analyticsData,
                              provider,
                            );
                            final financialCard = _buildFinancialAndCostCard(
                              context,
                              analyticsData,
                              provider,
                            );

                            if (isWide) {
                              // Biarkan kartu distribusi setinggi isinya agar
                              // tidak ada ruang kosong besar di dalam kartu
                              // hanya untuk menandingi kartu keuangan.
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: distributionCard),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 7, child: financialCard),
                                ],
                              );
                            }

                            return Column(
                              children: [
                                distributionCard,
                                const SizedBox(height: 20),
                                financialCard,
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // 3. Bottom Section: 2-Column Side-by-Side Tables
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 960;
                            final topInventoryCard = _buildTopInventoryCard(
                              context,
                              localizations,
                              provider,
                            );
                            final topProductsCard = _buildTopProductsCard(
                              context,
                              localizations,
                              provider,
                            );

                            if (isWide) {
                              return IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: topInventoryCard),
                                    const SizedBox(width: 20),
                                    Expanded(child: topProductsCard),
                                  ],
                                ),
                              );
                            }

                            return Column(
                              children: [
                                topInventoryCard,
                                const SizedBox(height: 20),
                                topProductsCard,
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // 4. Produk terlaris 30 hari, dari sales mix transaksi POS.
                        _buildBestSellersCard(context, provider),

                        const SizedBox(height: 20),

                        // 5. Produk yang belum terjual dalam 30 hari terakhir.
                        _buildSlowMovingCard(context, localizations, provider),
                      ],
                    ),
                  ),
                ),
              ),
              // Pudarkan konten yang bergulir tepat di bawah PageHeader agar
              // kartu (mis. donut) tidak terpotong tajam oleh header.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(
                    key: const Key('dashboard-scroll-edge-fade'),
                    height: 18,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Theme.of(context).brightness == Brightness.dark
                              ? InventoryTheme.darkBackground
                              : Colors.white,
                          (Theme.of(context).brightness == Brightness.dark
                                  ? InventoryTheme.darkBackground
                                  : Colors.white)
                              .withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDistributionCard(
    BuildContext context,
    AppLocalizations localizations,
    Map<String, dynamic> analyticsData,
    InventoryProvider provider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DashboardCard(
      key: const Key('dashboard-distribution-card'),
      title: localizations.inventoryDistributionByCategory,
      accentColor: Colors.blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(
                  Icons.pie_chart,
                  size: 16,
                  color: isDark ? Colors.lightBlue[300] : Colors.blue[700],
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Total Nilai Inventori: ${CurrencyUtils.formatRupiah(analyticsData['totalInventoryValue'])}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          DashboardCategoryChart(items: provider.inventoryItems),
        ],
      ),
    );
  }

  Widget _buildFinancialAndCostCard(
    BuildContext context,
    Map<String, dynamic> analyticsData,
    InventoryProvider provider,
  ) {
    return DashboardCard(
      key: const Key('dashboard-financial-cost-card'),
      title:
          AppLocalizations.of(context)?.dashFinanceCostTitle ??
          'Ringkasan Keuangan & Biaya',
      accentColor: Colors.purple,
      trailing: _HeaderLinkButton(
        label:
            AppLocalizations.of(context)?.dashDetailCostLink ??
            'Detail Biaya →',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryCostTrackingScreen(),
            ),
          );
        },
      ),
      child: DashboardFinancialCostSummary(
        totalInventoryCost: (analyticsData['totalInventoryValue'] as num)
            .toDouble(),
        potentialRevenue: (analyticsData['totalSellingPrice'] as num)
            .toDouble(),
        items: provider.inventoryItems,
        cogs: _cogs,
        grossProfit: _grossProfit,
        activeRecipeProductCount:
            (analyticsData['activeRecipeProductCount'] as int?) ?? 0,
        usedGreedyFallback:
            (analyticsData['usedGreedyFallback'] as bool?) ?? false,
      ),
    );
  }

  Widget _buildTopInventoryCard(
    BuildContext context,
    AppLocalizations localizations,
    InventoryProvider provider,
  ) {
    return DashboardCard(
      key: const Key('dashboard-top-inventory-card'),
      title: localizations.topInventoryItems,
      accentColor: Colors.orange,
      trailing: _HeaderLinkButton(
        key: const Key('dashboard-top-inventory-link'),
        label: localizations.dashSeeAllLink,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const TopInventoryItemsReportScreen(),
            ),
          );
        },
      ),
      child: DashboardTopInventoryItems(items: provider.inventoryItems),
    );
  }

  Widget _buildSlowMovingCard(
    BuildContext context,
    AppLocalizations localizations,
    InventoryProvider provider,
  ) {
    return DashboardCard(
      key: const Key('dashboard-slow-moving-card'),
      title: localizations.dashSlowMovingTitle,
      accentColor: Colors.orange,
      child: DashboardSlowMoving(
        products: provider.products,
        salesMix: _salesMix,
      ),
    );
  }

  Widget _buildBestSellersCard(
    BuildContext context,
    InventoryProvider provider,
  ) {
    return DashboardCard(
      key: const Key('dashboard-best-sellers-card'),
      title:
          AppLocalizations.of(context)?.dashBestSellersTitle ??
          'Produk Terlaris (30 Hari)',
      accentColor: Colors.indigo,
      trailing: _HeaderLinkButton(
        key: const Key('dashboard-best-sellers-link'),
        label:
            AppLocalizations.of(context)?.dashViewProductsLink ??
            'Lihat Produk →',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductSalesReportScreen(
                title:
                    AppLocalizations.of(context)?.dashBestSellersTitle ??
                    'Produk Terlaris (30 Hari)',
                initialSalesMix: _salesMix,
              ),
            ),
          );
        },
      ),
      child: DashboardBestSellers(
        products: provider.products,
        salesMix: _salesMix,
      ),
    );
  }

  Widget _buildTopProductsCard(
    BuildContext context,
    AppLocalizations localizations,
    InventoryProvider provider,
  ) {
    return DashboardCard(
      key: const Key('dashboard-top-products-card'),
      title: localizations.topProducts,
      accentColor: Colors.teal,
      trailing: _HeaderLinkButton(
        key: const Key('dashboard-top-products-link'),
        label: localizations.dashSeeAllLink,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductSalesReportScreen(
                title: localizations.topProducts,
                initialSalesMix: _salesMix,
              ),
            ),
          );
        },
      ),
      child: DashboardTopProducts(
        products: provider.products,
        inventoryItems: provider.inventoryItems,
        salesMix: _salesMix,
      ),
    );
  }
}

class _HeaderLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _HeaderLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: const Size(0, 28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
