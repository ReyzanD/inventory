import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../utils/app_icons.dart';

class ReportTypeSelector extends StatelessWidget {
  final String selectedReport;
  final Function(String) onReportTypeChanged;

  const ReportTypeSelector({
    super.key,
    required this.selectedReport,
    required this.onReportTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              l10n?.profitLoss ?? 'Laba Rugi',
              'pl',
              AppIcons.profit,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildReportTypeButton(
              context,
              l10n?.cashFlow ?? 'Arus Kas',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Use lighter green for selected state in dark theme
    final selectedColor = isDark
        ? Color(0xFF34D399) // Emerald-400 - lighter green for dark theme
        : Theme.of(context).primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onReportTypeChanged(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? selectedColor.withValues(alpha: isDark ? 0.3 : 0.1)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey[100]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? selectedColor.withValues(alpha: isDark ? 0.8 : 1.0)
                  : (isDark ? Colors.grey.shade700 : Colors.grey[300]!),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? selectedColor
                    : (isDark ? Colors.white70 : Colors.grey[600]),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? selectedColor
                      : (isDark ? Colors.white70 : Colors.grey[700]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
