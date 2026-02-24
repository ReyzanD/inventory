import 'package:flutter/material.dart';
import '../widgets/currency_widgets.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/app_icons.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final double sellingPrice;
  final double cogs;
  final double profit;
  final int componentsCount;
  final String category;
  final List<String> componentsList;
  final bool expanded;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onExpansionChanged;

  const ProductCard({
    Key? key,
    required this.name,
    required this.sellingPrice,
    required this.cogs,
    required this.profit,
    required this.componentsCount,
    required this.category,
    required this.componentsList,
    this.expanded = false,
    required this.onEdit,
    required this.onDelete,
    required this.onExpansionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final profitPercentage = cogs > 0 ? (profit / cogs) * 100 : 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: EdgeInsets.all(8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.grey.shade200.withOpacity(0.6),
          width: 1,
        ),
      ),
      child: ExpansionTile(
        initiallyExpanded: expanded,
        onExpansionChanged: (_) => onExpansionChanged(),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: isDark ? Colors.white : Colors.grey[850],
                  letterSpacing: -0.2,
                ),
              ),
            ),
            RupiahText(
              amount: sellingPrice,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${localizations?.cogs ?? 'COGS:'} ${cogs > 0 ? CurrencyUtils.formatRupiah(cogs) : 'N/A'} | ${cogs > 0 ? '${profitPercentage.toStringAsFixed(1)}%' : 'N/A'} ${localizations?.profit ?? 'profit'} | $componentsCount ${localizations?.components ?? 'components'}',
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : Colors.grey[600],
          ),
        ),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${localizations?.componentsCount ?? 'Components'} ($componentsCount):',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                ...componentsList
                    .map(
                      (component) => Container(
                        margin: EdgeInsets.only(bottom: 4),
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.2)
                                : Colors.grey[300]!,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          component,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    )
                    .toList(),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onEdit,
                        icon: Icon(AppIcons.edit, size: 16),
                        label: Text(localizations?.edit ?? 'Edit'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onDelete,
                        icon: Icon(AppIcons.delete, size: 16),
                        label: Text(localizations?.delete ?? 'Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
