import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/dashboard_chart.dart';
import '../services/analytics_service.dart';
import 'pdf_report_generator.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_icons.dart';

class AnalyticsDashboard extends StatefulWidget {
  @override
  _AnalyticsDashboardState createState() => _AnalyticsDashboardState();
}

class _AnalyticsDashboardState extends State<AnalyticsDashboard> {
  // Cache analytics data to avoid recalculation on every rebuild
  Map<String, dynamic>? _cachedAnalyticsData;
  List<dynamic>? _lastInventoryItems;
  List<dynamic>? _lastProducts;

  @override
  Widget build(BuildContext context) {
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        // Prevent rebuilds during layout
        if (!mounted) return SizedBox.shrink();

        // Only recalculate if data changed
        final itemsChanged = _lastInventoryItems != provider.inventoryItems;
        final productsChanged = _lastProducts != provider.products;

        if (itemsChanged || productsChanged || _cachedAnalyticsData == null) {
          _cachedAnalyticsData = AnalyticsService.calculateDashboardData(
            inventoryItems: provider.inventoryItems,
            products: provider.products,
          );
          _lastInventoryItems = provider.inventoryItems;
          _lastProducts = provider.products;
        }

        final analyticsData = _cachedAnalyticsData!;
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
                          Theme.of(context).primaryColor.withOpacity(0.8),
                        ]
                      : [
                          Theme.of(context).primaryColor,
                          Theme.of(context).primaryColor.withOpacity(0.9),
                        ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.3),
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
                    child: SizedBox(
                      height: 250,
                      child: RepaintBoundary(
                        child: DashboardCategoryChart(
                          items: provider.inventoryItems,
                        ),
                      ),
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
                          title: localizations.totalInventoryCost,
                          value: analyticsData['totalInventoryValue'],
                          color: Colors.blue,
                        ),
                        Divider(),
                        DashboardFinancialSummaryItem(
                          title: localizations.potentialRevenue,
                          value: analyticsData['totalSellingPrice'],
                          color: Colors.green,
                        ),
                        Divider(),
                        DashboardFinancialSummaryItem(
                          title: localizations.potentialProfit,
                          value:
                              (analyticsData['totalSellingPrice'] -
                              analyticsData['totalInventoryValue']),
                          color: Colors.purple,
                        ),
                      ],
                    ),
                  ),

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
