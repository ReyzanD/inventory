import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/app_icons.dart';
import '../../utils/date_range_utils.dart';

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
    final l10n = AppLocalizations.of(context);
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
                  : label ?? l10n?.selectDatePlaceholder ?? 'Pilih tanggal',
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
            tooltip: l10n?.clearFilter ?? 'Hapus Filter',
          ),
        ],
      ],
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final first = firstDate ?? DateTime(2020);
    final last = lastDate ?? DateTime.now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: initialPickerDateRange(
        start: startDate,
        end: endDate,
        firstDate: first,
        lastDate: last,
      ),
    );

    if (picked != null) {
      onDateRangeSelected(inclusiveDateRange(picked.start, picked.end));
    } else {
      onDateRangeSelected(null);
    }
  }
}
