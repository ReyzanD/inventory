import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/app_icons.dart';

class DateRangeSelector extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTimeRange?) onDateRangeSelected;
  final Function()? onClear;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? label;

  const DateRangeSelector({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeSelected,
    this.onClear,
    this.firstDate,
    this.lastDate,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    // Sengaja tanpa Expanded: selector ini juga dipakai di AppBar.actions, di
    // mana lebar anak tidak dibatasi (unbounded), dan Expanded di sana membuat
    // layout gagal total.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: () => _selectDateRange(context),
          icon: Icon(AppIcons.expiryDate, size: 18),
          label: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              startDate != null && endDate != null
                  ? '${DateFormat('dd/MM/yyyy').format(startDate!)} - ${DateFormat('dd/MM/yyyy').format(endDate!)}'
                  : label ?? 'Select Date Range',
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if ((startDate != null || endDate != null) && onClear != null) ...[
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(AppIcons.cancel, size: 20),
            onPressed: onClear,
            tooltip: 'Clear Filter',
          ),
        ],
      ],
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate ?? DateTime(2020),
      lastDate: lastDate ?? DateTime.now(),
      initialDateRange: startDate != null && endDate != null
          ? DateTimeRange(start: startDate!, end: endDate!)
          : null,
    );

    if (picked != null) {
      onDateRangeSelected(picked);
    } else {
      onDateRangeSelected(null);
    }
  }
}

