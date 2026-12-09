import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/app_settings.dart';
import '../../utils/currency_utils.dart';
import '../../utils/form_preview_utils.dart';
import '../../utils/profit_target.dart';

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
    final theme = Theme.of(context);
    final hasTarget = settings.profitTarget > 0;
    final period = profitTargetPeriodFromName(settings.profitTargetPeriod);
    final periodOption = profitTargetPeriodOptionLabel(period);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Target Keuntungan',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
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
              decoration: const InputDecoration(
                labelText: 'Periode target',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event_repeat_outlined),
              ),
              items: ProfitTargetPeriod.values
                  .map(
                    (option) => DropdownMenuItem(
                      value: option,
                      child: Text(profitTargetPeriodOptionLabel(option)),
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
              initialValue: hasTarget ? editableNumber(settings.profitTarget) : '',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Target per $periodOption'.toLowerCase(),
                hintText: 'Contoh: 500000',
                prefixText: '${settings.currencySymbol} ',
                prefixIcon: const Icon(Icons.flag_outlined),
                border: const OutlineInputBorder(),
                helperText: hasTarget
                    ? 'Target $periodOption: '
                          '${CurrencyUtils.formatRupiah(settings.profitTarget)}'
                    : 'Belum ada target keuntungan',
              ),
              onChanged: (value) {
                final parsed = double.tryParse(value.trim()) ?? 0;
                onSettingsChanged(settings.copyWith(profitTarget: parsed));
              },
            ),
          ],
        ),
      ),
    );
  }
}
