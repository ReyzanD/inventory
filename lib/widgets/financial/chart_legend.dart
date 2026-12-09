import 'package:flutter/material.dart';
import '../../utils/currency_utils.dart';

class ChartLegendEntry {
  final String label;
  final double value;
  final Color color;
  final Key? dotKey;

  const ChartLegendEntry({
    required this.label,
    required this.value,
    required this.color,
    this.dotKey,
  });
}

/// Shared legend used by both financial donut charts so the dot, label, and
/// currency columns line up exactly the same way in each card.
class ChartLegend extends StatelessWidget {
  final List<ChartLegendEntry> entries;

  const ChartLegend({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelColor = theme.colorScheme.onSurfaceVariant;
    final valueColor = theme.colorScheme.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  key: entry.dotKey,
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: entry.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: labelColor),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  CurrencyUtils.formatRupiah(entry.value),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
