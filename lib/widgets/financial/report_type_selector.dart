import 'package:flutter/material.dart';
import '../../utils/app_icons.dart';

class ReportTypeSelector extends StatelessWidget {
  final String selectedReport;
  final Function(String) onReportTypeChanged;

  const ReportTypeSelector({
    Key? key,
    required this.selectedReport,
    required this.onReportTypeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildReportTypeButton(
              context,
              'Laba Rugi',
              'pl',
              AppIcons.profit,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildReportTypeButton(
              context,
              'Arus Kas',
              'cashflow',
              AppIcons.money,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTypeButton(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final isSelected = selectedReport == value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onReportTypeChanged(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).primaryColor.withOpacity(0.1)
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.grey[300]!,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

