import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../utils/currency_utils.dart';
import '../../utils/profit_target.dart';
import '../../utils/rupiah_input_formatter.dart';

/// Target keuntungan (laba bersih) beserta periodenya. Nilai 0 = nonaktif.
class TargetSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const TargetSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasTarget = settings.profitTarget > 0;
    final period = profitTargetPeriodFromName(settings.profitTargetPeriod);
    final periodOption = profitTargetPeriodOptionLabel(period, l10n);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.profitTarget ?? 'Target Keuntungan',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n?.profitTargetSubtitle ??
                  'Laba bersih (pendapatan − pengeluaran) yang ingin dicapai pada '
                      'periode terpilih. Progres dan perkiraan jumlah produk yang perlu '
                      'terjual tampil di Dashboard Keuangan dan tabel Produk. Kosongkan '
                      'nominalnya untuk menonaktifkan.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ProfitTargetPeriod>(
              key: const Key('profit-target-period-field'),
              initialValue: period,
              decoration: InputDecoration(
                labelText:
                    l10n?.profitTargetPeriodLabel ?? 'Periode target',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.event_repeat_outlined),
              ),
              items: ProfitTargetPeriod.values
                  .map(
                    (option) => DropdownMenuItem(
                      value: option,
                      child: Text(
                        profitTargetPeriodOptionLabel(option, l10n),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                onSettingsChanged(
                  settings.copyWith(
                    profitTargetPeriod: profitTargetPeriodName(value),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('profit-target-field'),
              initialValue: hasTarget
                  ? editableRupiah(settings.profitTarget)
                  : '',
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                labelText:
                    l10n?.profitTargetFieldLabel(periodOption) ??
                    'Target $periodOption',
                hintText:
                    l10n?.profitTargetFieldHint ?? 'Contoh: 500.000',
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
                prefixIcon: const Icon(Icons.flag_outlined),
                border: const OutlineInputBorder(),
                helperText: hasTarget
                    ? (l10n?.profitTargetCurrentHelper(
                            periodOption,
                            CurrencyUtils.formatRupiah(settings.profitTarget),
                          ) ??
                          'Target $periodOption: '
                              '${CurrencyUtils.formatRupiah(settings.profitTarget)}')
                    : (l10n?.profitTargetEmptyHelper ??
                          'Belum ada target keuntungan'),
                helperStyle: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              onChanged: (value) {
                final parsed = CurrencyUtils.tryParseRupiah(value) ?? 0;
                onSettingsChanged(settings.copyWith(profitTarget: parsed));
              },
            ),
          ],
        ),
      ),
    );
  }
}
