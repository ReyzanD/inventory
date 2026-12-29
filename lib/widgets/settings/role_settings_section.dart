import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../themes/app_colors.dart';
import '../security/owner_pin_dialog.dart';

/// Pengaturan peran perangkat: pemilik (akses penuh) atau kasir (POS saja).
class RoleSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const RoleSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  /// Peran mengubah menu yang tampil, jadi minta konfirmasi lebih dulu.
  Future<void> _confirmRoleChange(BuildContext context, String role) async {
    if (role == settings.storeRole) return;

    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n?.confirmRoleChangeTitle ?? 'Ganti peran perangkat?'),
        content: Text(
          role == 'cashier'
              ? (l10n?.confirmRoleChangeCashierBody ??
                    'Perangkat ini akan menampilkan menu kasir saja. Pastikan data '
                        'toko sudah dibagikan ke perangkat ini.')
              : (l10n?.confirmRoleChangeOwnerBody ??
                    'Perangkat ini akan menampilkan semua menu pemilik.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            key: const Key('role-change-confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n?.confirmRoleChangeAction ?? 'Ganti peran'),
          ),
        ],
      ),
    );

    if (ok == true) {
      onSettingsChanged(settings.copyWith(storeRole: role));
    }
  }

  Widget _workflowSegment(BuildContext context, String text) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      color: Theme.of(context).colorScheme.onSurface,
    ),
  );

  Widget _workflowArrow(BuildContext context) => Icon(
    Icons.arrow_forward,
    size: 12,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.deviceRoleTitle ?? 'Peran Perangkat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              l10n?.deviceRoleSubtitle ??
                  'Pemilik mengelola stok, produk, dan laporan. Kasir hanya menjual '
                      'dan mengirim transaksi saat tutup toko.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('role-${settings.storeRole}'),
              initialValue: settings.storeRole,
              decoration: InputDecoration(
                labelText: l10n?.roleFieldLabel ?? 'Peran',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
              items: [
                DropdownMenuItem(
                  value: 'owner',
                  child: Text(l10n?.roleOwner ?? 'Pemilik'),
                ),
                DropdownMenuItem(
                  value: 'cashier',
                  child: Text(l10n?.roleCashier ?? 'Kasir'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  _confirmRoleChange(context, value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: settings.storeName,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText:
                    l10n?.storeNameLabel ?? 'Nama Toko / Kafe',
                hintText: l10n?.storeNameHint ?? 'Contoh: Kopi Senja',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.storefront_outlined),
              ),
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(storeName: value)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: settings.cashierName,
              decoration: InputDecoration(
                labelText:
                    l10n?.cashierNameFieldLabel ?? 'Nama Kasir',
                hintText:
                    l10n?.cashierNameHint ??
                    'Nama yang tampil di laporan shift',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(cashierName: value)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.ownerPin.isEmpty
                              ? AppLocalizations.of(context)!.ownerPinNotSet
                              : AppLocalizations.of(context)!.ownerPinIsSet,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.ownerPinSetupDescription,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      // Dialog menyimpan PIN dan menampilkan kode pemulihan.
                      await showOwnerPinSetupDialog(
                        context,
                        hasPin: settings.ownerPin.isNotEmpty,
                      );
                    },
                    child: Text(
                      settings.ownerPin.isEmpty
                          ? AppLocalizations.of(context)!.ownerPinSetAction
                          : AppLocalizations.of(context)!.ownerPinChangeAction,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black).withValues(
                  alpha: 0.04,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.swap_horiz,
                    size: 18,
                    color: context.appColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 2,
                      children: [
                        _workflowSegment(
                          context,
                          l10n?.workflowOwnerShare ??
                              'Alur: Pemilik membagikan data toko',
                        ),
                        _workflowArrow(context),
                        _workflowSegment(
                          context,
                          l10n?.workflowCashierSell ??
                              'Kasir menjual di perangkatnya',
                        ),
                        _workflowArrow(context),
                        _workflowSegment(
                          context,
                          l10n?.workflowCashierShare ??
                              'saat tutup toko kasir membagikan file transaksi',
                        ),
                        _workflowArrow(context),
                        _workflowSegment(
                          context,
                          l10n?.workflowOwnerImport ??
                              'Pemilik mengimpornya di menu Impor Transaksi Kasir.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
