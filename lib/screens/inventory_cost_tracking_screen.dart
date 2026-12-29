import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/generated/app_localizations.dart';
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
  static const _tabularFigures = [FontFeature.tabularFigures()];
  static const List<String> _periodKeys = ['Day', 'Week', 'Month', 'Year'];

  String _periodLabel(String key, AppLocalizations? l10n) {
    switch (key) {
      case 'Day':
        return l10n?.inventoryCostPeriodDay ?? 'Harian';
      case 'Week':
        return l10n?.inventoryCostPeriodWeek ?? 'Mingguan';
      case 'Month':
        return l10n?.inventoryCostPeriodMonth ?? 'Bulanan';
      case 'Year':
        return l10n?.inventoryCostPeriodYear ?? 'Tahunan';
    }
    return l10n?.inventoryCostPeriodMonth ?? 'Bulanan';
  }

  String _selectedPeriod = 'Month'; // Day, Week, Month, Year

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('inventory-cost-back-button'),
          tooltip: l10n?.backButtonTooltip ?? 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n?.inventoryCostTrackingTitle ?? 'Pelacakan Biaya Inventori',
        ),
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          final items = provider.inventoryItems;

          Map<String, double> costData = {};
          late String periodLabel;

          switch (_selectedPeriod) {
            case 'Day':
              costData = InventoryCostService.getCostByDay(items);
              periodLabel = _periodLabel('Day', l10n);
              break;
            case 'Week':
              costData = InventoryCostService.getCostByWeek(items);
              periodLabel = _periodLabel('Week', l10n);
              break;
            case 'Month':
              costData = InventoryCostService.getCostByMonth(items);
              periodLabel = _periodLabel('Month', l10n);
              break;
            case 'Year':
              final yearlyCosts = InventoryCostService.getCostByYear(items);
              costData = yearlyCosts.map(
                (year, cost) => MapEntry(year.toString(), cost),
              );
              periodLabel = _periodLabel('Year', l10n);
              break;
            default:
              costData = InventoryCostService.getCostByMonth(items);
              periodLabel = _periodLabel('Month', l10n);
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: DropdownButtonFormField<String>(
                  key: const Key('inventory-cost-period-dropdown'),
                  initialValue: _selectedPeriod,
                  decoration: InputDecoration(
                    labelText: l10n?.inventoryCostPeriodLabel ?? 'Periode',
                    prefixIcon: const Icon(Icons.event_repeat_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  items: _periodKeys
                      .map(
                        (period) => DropdownMenuItem(
                          value: period,
                          child: Text(_periodLabel(period, l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedPeriod = value;
                    });
                  },
                ),
              ),

              // Summary cards
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        margin: EdgeInsets.zero,
                        color: context.appColors.infoSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                l10n?.inventoryCostTotalLabel ??
                                    'Total Biaya',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: context.appColors.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                CurrencyUtils.formatRupiah(totalCost),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: context.appColors.info,
                                  fontFeatures: _tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        margin: EdgeInsets.zero,
                        color: context.appColors.successSurface,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                l10n?.inventoryCostAverageLabel ?? 'Rata-rata',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: context.appColors.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                CurrencyUtils.formatRupiah(averageCost),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: context.appColors.success,
                                  fontFeatures: _tabularFigures,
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
                            const SizedBox(height: 16),
                            Text(
                              l10n?.inventoryCostNoData ??
                                  'Belum ada data biaya',
                              style: TextStyle(
                                fontSize: 16,
                                color: context.appColors.muted,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: sortedEntries.length,
                        itemBuilder: (context, index) {
                          final entry = sortedEntries[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: context.appColors.accentSurface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  size: 19,
                                  color: context.appColors.accent,
                                ),
                              ),
                              title: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                l10n?.inventoryCostSubtitle(periodLabel) ??
                                    'Biaya $periodLabel',
                              ),
                              trailing: Text(
                                CurrencyUtils.formatRupiah(entry.value),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.onSurface,
                                  fontFeatures: _tabularFigures,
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
