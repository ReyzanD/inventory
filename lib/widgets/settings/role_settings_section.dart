import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/app_settings.dart';

/// Pengaturan peran perangkat: pemilik (akses penuh) atau kasir (POS saja).
class RoleSettingsSection extends StatelessWidget {
  final AppSettings settings;
  final Function(AppSettings) onSettingsChanged;

  const RoleSettingsSection({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Peran Perangkat',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Pemilik mengelola stok, produk, dan laporan. Kasir hanya menjual '
              'dan mengirim transaksi saat tutup toko.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: settings.storeRole,
              decoration: const InputDecoration(
                labelText: 'Peran',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'owner', child: Text('Pemilik')),
                DropdownMenuItem(value: 'cashier', child: Text('Kasir')),
              ],
              onChanged: (value) {
                if (value != null) {
                  onSettingsChanged(settings.copyWith(storeRole: value));
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: settings.storeName,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Toko / Kafe',
                hintText: 'Contoh: Kopi Senja',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(storeName: value)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: settings.cashierName,
              decoration: const InputDecoration(
                labelText: 'Nama Kasir',
                hintText: 'Nama yang tampil di laporan shift',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(cashierName: value)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: settings.ownerPin,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'PIN Pemilik (opsional)',
                helperText:
                    'Diminta saat perangkat kembali dari mode kasir ke mode pemilik.',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
                counterText: '',
              ),
              onChanged: (value) =>
                  onSettingsChanged(settings.copyWith(ownerPin: value)),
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
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Alur: Pemilik membagikan data toko → Kasir menjual di '
                      'perangkatnya → saat tutup toko kasir membagikan file '
                      'transaksi → Pemilik mengimpornya di menu Impor Transaksi Kasir.',
                      style: TextStyle(fontSize: 12),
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
