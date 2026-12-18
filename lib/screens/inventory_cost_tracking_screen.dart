import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../services/inventory_cost_service.dart';
import '../utils/currency_utils.dart';
import '../themes/app_colors.dart';

class InventoryCostTrackingScreen extends StatefulWidget {
  const InventoryCostTrackingScreen({super.key});

  @override
  State<InventoryCostTrackingScreen> createState() =>
      _InventoryCostTrackingScreenState();
}

class _InventoryCostTrackingScreenState
    extends State<InventoryCostTrackingScreen> {
  String _selectedPeriod = 'Month'; // Day, Week, Month, Year

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Inventory Cost Tracking')),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          final items = provider.inventoryItems;

          Map<String, double> costData = {};
          String periodLabel = '';

          switch (_selectedPeriod) {
            case 'Day':
              costData = InventoryCostService.getCostByDay(items);
              periodLabel = 'Daily';
              break;
            case 'Week':
              costData = InventoryCostService.getCostByWeek(items);
              periodLabel = 'Weekly';
              break;
            case 'Month':
              costData = InventoryCostService.getCostByMonth(items);
              periodLabel = 'Monthly';
              break;
            case 'Year':
              final yearlyCosts = InventoryCostService.getCostByYear(items);
              costData = yearlyCosts.map(
                (year, cost) => MapEntry(year.toString(), cost),
              );
              periodLabel = 'Yearly';
              break;
          }

          final totalCost = costData.values.fold(
            0.0,
            (sum, cost) => sum + cost,
          );
          final averageCost = costData.isNotEmpty
              ? totalCost / costData.length
              : 0.0;
          final sortedEntries = costData.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return Column(
            children: [
              // Period selector
              Container(
                padding: EdgeInsets.all(16),
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedPeriod,
                  decoration: InputDecoration(
                    labelText: 'Period',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Day', 'Week', 'Month', 'Year']
                      .map(
                        (period) => DropdownMenuItem(
                          value: period,
                          child: Text(period),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPeriod = value!;
                    });
                  },
                ),
              ),

              // Summary cards
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: context.appColors.infoSurface,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                'Total Cost',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.appColors.muted,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                CurrencyUtils.formatRupiah(totalCost),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: context.appColors.info,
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
                        color: context.appColors.successSurface,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                'Average',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.appColors.muted,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                CurrencyUtils.formatRupiah(averageCost),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: context.appColors.success,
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

              // Cost breakdown list
              Expanded(
                child: sortedEntries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: context.appColors.muted,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No data available',
                              style: TextStyle(
                                fontSize: 16,
                                color: context.appColors.muted,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: sortedEntries.length,
                        itemBuilder: (context, index) {
                          final entry = sortedEntries[index];
                          return Card(
                            margin: EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: context.appColors.accentSurface,
                                child: Icon(
                                  Icons.inventory_2,
                                  color: context.appColors.accent,
                                ),
                              ),
                              title: Text(entry.key),
                              subtitle: Text('$periodLabel Cost'),
                              trailing: Text(
                                CurrencyUtils.formatRupiah(entry.value),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: context.appColors.info,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
