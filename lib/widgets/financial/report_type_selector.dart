import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

/// Pemilih jenis laporan keuangan: Laba Rugi atau Arus Kas.
/// Tampil sebagai tab pil dua pilihan, selaras dengan tab Laporan lain.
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        key: const Key('report-type-tab-bar'),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: isDark ? 0.55 : 0.7,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _tab(
                context,
                key: const Key('report-type-pl'),
                label: l10n?.profitLoss ?? 'Laba Rugi',
                value: 'pl',
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _tab(
                context,
                key: const Key('report-type-cashflow'),
                label: l10n?.cashFlow ?? 'Arus Kas',
                value: 'cashflow',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context, {
    required Key key,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selected = selectedReport == value;
    return Material(
      key: key,
      color: selected
          ? theme.colorScheme.primary
          : (isDark
                ? theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.35)
                : Colors.transparent),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => onReportTypeChanged(value),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
