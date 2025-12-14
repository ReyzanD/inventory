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
    Key? key,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeSelected,
    this.onClear,
    this.firstDate,
    this.lastDate,
    this.label,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _selectDateRange(context),
            icon: Icon(AppIcons.expiryDate, size: 18),
            label: Text(
              startDate != null && endDate != null
                  ? '${DateFormat('dd/MM/yyyy').format(startDate!)} - ${DateFormat('dd/MM/yyyy').format(endDate!)}'
                  : label ?? 'Select Date Range',
              style: const TextStyle(fontSize: 12),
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

