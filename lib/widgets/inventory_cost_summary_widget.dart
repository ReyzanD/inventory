import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../services/inventory_cost_service.dart';
import '../utils/currency_utils.dart';
import '../screens/inventory_cost_tracking_screen.dart';
import '../l10n/generated/app_localizations.dart';
import '../themes/app_colors.dart';

class InventoryCostSummaryWidget extends StatelessWidget {
  final List<InventoryItem> items;

  const InventoryCostSummaryWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final todayCost = InventoryCostService.getTodayCost(items);
    final weekCost = InventoryCostService.getThisWeekCost(items);
    final monthCost = InventoryCostService.getThisMonthCost(items);
    final yearCost = InventoryCostService.getThisYearCost(items);

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => InventoryCostTrackingScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    localizations?.inventoryCostSummary ??
                        'Inventory Cost Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Icon(Icons.arrow_forward, color: context.appColors.muted),
                ],
              ),
              SizedBox(height: 16),
              _buildCostRow(context, 
                localizations?.today ?? 'Today',
                todayCost,
                Colors.blue,
              ),
              SizedBox(height: 8),
              _buildCostRow(context, 
                localizations?.thisWeek ?? 'This Week',
                weekCost,
                Colors.green,
              ),
              SizedBox(height: 8),
              _buildCostRow(context, 
                localizations?.thisMonth ?? 'This Month',
                monthCost,
                Colors.orange,
              ),
              SizedBox(height: 8),
              _buildCostRow(context, 
                localizations?.thisYear ?? 'This Year',
                yearCost,
                Colors.purple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCostRow(
    BuildContext context,
    String label,
    double cost,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: context.appColors.muted),
        ),
        Text(
          CurrencyUtils.formatRupiah(cost),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
