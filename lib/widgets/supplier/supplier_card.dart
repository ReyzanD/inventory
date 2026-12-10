import 'package:flutter/material.dart';

import '../../models/supplier.dart';
import '../../utils/app_icons.dart';

class SupplierCard extends StatelessWidget {
  final Supplier supplier;
  final VoidCallback onTap;

  /// Jumlah item inventori yang dipasok supplier ini.
  final int itemCount;

  const SupplierCard({
    super.key,
    required this.supplier,
    required this.onTap,
    this.itemCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : Colors.grey[600];

    final contactParts = [
      if (supplier.contactName.isNotEmpty) supplier.contactName,
      if (supplier.phone.isNotEmpty) supplier.phone,
      if (supplier.email.isNotEmpty) supplier.email,
    ];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: theme.primaryColor.withValues(alpha: 0.12),
          child: Icon(AppIcons.supplier, color: theme.primaryColor),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                supplier.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!supplier.isActive) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: muted?.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Nonaktif',
                  style: TextStyle(fontSize: 10.5, color: muted),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          contactParts.isEmpty
              ? (supplier.city.isEmpty
                    ? 'Belum ada kontak'
                    : supplier.city)
              : contactParts.join(' · '),
          style: TextStyle(color: muted, fontSize: 12.5),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (itemCount > 0)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  '$itemCount item',
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
              ),
            Icon(AppIcons.arrowRight, size: 18, color: muted),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
