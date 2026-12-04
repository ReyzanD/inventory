import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/dashboard_chart.dart';
import '../widgets/inventory_cost_summary_widget.dart';
import '../services/analytics_service.dart';
import 'pdf_report_generator.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';
import '../utils/currency_utils.dart';

class AnalyticsDashboard extends StatefulWidget {
  const AnalyticsDashboard({super.key});

  @override
  State<AnalyticsDashboard> createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        // Prevent rebuilds during layout
        if (!mounted) return SizedBox.shrink();

        // Hitung ulang setiap build. Provider bisa memuat data secara
        // bertahap, jadi cache berbasis identitas list bisa tertinggal di 0.
        final analyticsData = AnalyticsService.calculateDashboardData(
          inventoryItems: provider.inventoryItems,
          products: provider.products,
        );
        final localizations = AppLocalizations.of(context);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withValues(alpha: 0.8),
                        ]
                      : [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withValues(alpha: 0.9),
                        ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: AppBar(
                title: Text(localizations!.dashboard),
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    icon: Icon(AppIcons.pdf),
                    onPressed: () {
                      // Generate and download PDF report
                      generatePdfReport(
                        inventoryItems: provider.inventoryItems,
                        products: provider.products,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Cards
                  DashboardStatsRow(
                    inventoryItems: analyticsData['totalInventoryItems'],
                    products: analyticsData['totalProducts'],
                    totalValue: analyticsData['totalInventoryValue'],
                    lowStockItems: analyticsData['lowStockItems'],
                  ),

                  SizedBox(height: 8),

                  // Inventory Distribution Chart
                  DashboardCard(
                    title: localizations.inventoryDistributionByCategory,
                    accentColor: Colors.blue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.pie_chart,
                                size: 16,
                                color: Colors.blue[700],
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Total Inventory Value: ${CurrencyUtils.formatRupiah(analyticsData['totalInventoryValue'])}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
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
                  ),

                  SizedBox(height: 20),

                  // Inventory Status Card
                  DashboardCard(
                    title: localizations.inventoryStatus,
                    accentColor: Colors.green,
                    child: Column(
                      children: [
                        DashboardInventoryStatusItem(
                          icon: AppIcons.inventory,
                          title: localizations.totalItems,
                          value: analyticsData['totalInventoryItems']
                              .toString(),
                          color: Colors.blue,
                        ),
                        Divider(),
                        DashboardInventoryStatusItem(
                          icon: AppIcons.product,
                          title: localizations.totalProducts,
                          value: analyticsData['totalProducts'].toString(),
                          color: Colors.green,
                        ),
                        Divider(),
                        DashboardInventoryStatusItem(
                          icon: AppIcons.lowStock,
                          title: localizations.lowStockItems,
                          value: analyticsData['lowStockItems'].toString(),
                          color: Colors.orange,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Financial Summary Card
                  DashboardCard(
                    title: localizations.financialSummary,
                    accentColor: Colors.purple,
                    child: Column(
                      children: [
                        DashboardFinancialSummaryItem(
                          title: localizations.totalInventoryCostAllTime,
                          value: analyticsData['totalCostAllTime'],
                          color: Colors.blue[700]!,
                          tooltip:
                              localizations.totalInventoryCostAllTimeTooltip,
                        ),
                        Divider(),
                        DashboardFinancialSummaryItem(
                          title: localizations.totalInventoryCost,
                          value: analyticsData['totalInventoryValue'],
                          color: Colors.blue,
                          tooltip: localizations.currentInventoryValueTooltip,
                        ),
                        Divider(),
                        DashboardFinancialSummaryItem(
                          title: localizations.potentialRevenue,
                          value: analyticsData['totalSellingPrice'],
                          color: Colors.green,
                          tooltip: localizations.potentialRevenueTooltip,
                        ),
                        Divider(),
                        DashboardFinancialSummaryItem(
                          title: localizations.potentialProfit,
                          value:
                              (analyticsData['totalSellingPrice'] -
                              analyticsData['totalInventoryValue']),
                          color: Colors.purple,
                          tooltip: localizations.potentialProfitTooltip,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Inventory Cost Summary Widget
                  InventoryCostSummaryWidget(items: provider.inventoryItems),

                  SizedBox(height: 16),

                  // Top Inventory Items Card
                  DashboardCard(
                    title: localizations.topInventoryItems,
                    accentColor: Colors.orange,
                    child: DashboardTopInventoryItems(
                      items: provider.inventoryItems,
                    ),
                  ),

                  SizedBox(height: 20),

                  // Top Products Card
                  DashboardCard(
                    title: localizations.topProducts,
                    accentColor: Colors.teal,
                    child: DashboardTopProducts(
                      products: provider.products,
                      inventoryItems: provider.inventoryItems,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
