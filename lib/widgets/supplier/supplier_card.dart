import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/supplier.dart';
import '../../utils/app_icons.dart';
import '../../themes/app_colors.dart';

class SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final VoidCallback onTap;

  /// Jumlah item inventori yang dipasok supplier ini.
  final int itemCount;

  /// Jumlah purchase order / pembelian yang tercatat dari supplier ini.
  final int purchaseCount;

  const SupplierCard({
    super.key,
    required this.supplier,
    required this.onTap,
    this.itemCount = 0,
    this.purchaseCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final colors = context.appColors;

    final contactParts = [
      if (supplier.contactName.isNotEmpty) supplier.contactName,
      if (supplier.phone.isNotEmpty) supplier.phone,
      if (supplier.email.isNotEmpty) supplier.email,
    ];
    final city = supplier.city.trim();
    final metadataStyle = TextStyle(
      fontSize: 12.5,
      color: muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: colors.accentSurface,
          child: Icon(AppIcons.supplier, color: colors.accent),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                supplier.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              key: Key('supplier-status-${supplier.id}'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: supplier.isActive
                    ? colors.successSurface
                    : colors.disabledSurface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                supplier.isActive
                    ? (l10n?.activeLabel ?? 'Aktif')
                    : (l10n?.inactiveLabel ?? 'Nonaktif'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: supplier.isActive
                      ? colors.success
                      : colors.disabledForeground,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          contactParts.isEmpty
              ? (city.isEmpty ? (l10n?.noContactYet ?? 'Belum ada kontak') : city)
              : contactParts.join(' · '),
          style: TextStyle(color: muted, fontSize: 13),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (city.isNotEmpty) Text(city, style: metadataStyle),
                if (city.isNotEmpty) const SizedBox(height: 2),
                Text(
                  l10n?.supplierCardMeta('$itemCount', '$purchaseCount') ??
                      '$itemCount item · $purchaseCount PO',
                  style: metadataStyle,
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(AppIcons.arrowRight, size: 18, color: muted),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
