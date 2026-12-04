import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../widgets/enhanced_dashboard_widgets.dart';
import '../widgets/dashboard_chart.dart';
import '../widgets/profit_margin_chart.dart';
import '../widgets/top_value_items_chart.dart';
import '../widgets/expiry_date_tracker_chart.dart';
import '../services/analytics_service.dart';
import '../l10n/generated/app_localizations.dart';
import 'pdf_report_generator.dart';

class EnhancedDashboard extends StatefulWidget {
  const EnhancedDashboard({super.key});

  @override
  State<EnhancedDashboard> createState() => _EnhancedDashboardState();
}

class _EnhancedDashboardState extends State<EnhancedDashboard> {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations?.inventoryDashboard ?? 'Inventory Dashboard'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: () {
              // Generate and download PDF report
              final provider = Provider.of<InventoryProvider>(
                context,
                listen: false,
              );
              generatePdfReport(
                inventoryItems: provider.inventoryItems,
                products: provider.products,
              );
            },
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          // Prevent rebuilds during layout
          if (!mounted) return SizedBox.shrink();

          // Use child parameter for static widgets to avoid unnecessary rebuilds
          // Calculate analytics data using service (will be cached in widget state)
          final analyticsData = AnalyticsService.calculateDashboardData(
            inventoryItems: provider.inventoryItems,
            products: provider.products,
          );

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats Cards
                  EnhancedStatsRow(
                    totalItems: analyticsData['totalInventoryItems'],
                    totalValue: analyticsData['totalInventoryValue'],
                    totalProducts: analyticsData['totalProducts'],
                    lowStockItems: analyticsData['lowStockItems'],
                  ),

                  SizedBox(height: 16),

                  // Charts Row
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  localizations
                                          ?.inventoryDistributionByCategory ??
                                      'Inventory Distribution by Category',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 8),
                                AspectRatio(
                                  aspectRatio: 1.23,
                                  child: RepaintBoundary(
                                    child: DashboardCategoryChart(
                                      items: provider.inventoryItems,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  RepaintBoundary(
                    child: Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    localizations?.inventoryLevels ??
                                        'Inventory Levels',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  AspectRatio(
                                    aspectRatio: 1.5,
                                    child: RepaintBoundary(
                                      child: EnhancedInventoryLevelsChart(
                                        items: provider.inventoryItems,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 16),

                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Text(
                                    localizations?.lowStockAlert ??
                                        'Low Stock Alert',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  RepaintBoundary(
                                    child: EnhancedLowStockList(
                                      items: provider.inventoryItems,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Profit Margin Chart
                  RepaintBoundary(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              localizations?.profitMarginAnalysis ??
                                  'Profit Margin Analysis (Top 10)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildLegendItem(
                                  Colors.red[300]!,
                                  localizations?.cost ?? 'Cost',
                                ),
                                SizedBox(width: 16),
                                _buildLegendItem(
                                  Colors.green[300]!,
                                  localizations?.sellingPrice ??
                                      'Selling Price',
                                ),
                                SizedBox(width: 16),
                                _buildLegendItem(
                                  Colors.blue[300]!,
                                  localizations?.margin ?? 'Margin',
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            AspectRatio(
                              aspectRatio: 2.0,
                              child: RepaintBoundary(
                                child: ProfitMarginChart(
                                  items: provider.inventoryItems,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Top Value Items Chart
                  RepaintBoundary(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              localizations?.topItemsByInventoryValue ??
                                  'Top 10 Items by Inventory Value',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            AspectRatio(
                              aspectRatio: 2.0,
                              child: RepaintBoundary(
                                child: TopValueItemsChart(
                                  items: provider.inventoryItems,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  // Expiry Date Tracker Chart
                  RepaintBoundary(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              localizations?.itemsExpiringSoon ??
                                  'Items Expiring Soon (Next 30 Days)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 8),
                            AspectRatio(
                              aspectRatio: 2.0,
                              child: RepaintBoundary(
                                child: ExpiryDateTrackerChart(
                                  items: provider.inventoryItems,
                                  daysAhead: 30,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
      ],
    );
  }
}
