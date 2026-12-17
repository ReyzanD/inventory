import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/product_photo_service.dart';
import '../../utils/app_icons.dart';
import '../../utils/error_handler.dart';

/// Kartu foto produk pada form tambah/edit produk.
///
/// Layanan bisa diganti saat tes, jadi alur pilih dan hapus bisa diuji tanpa
/// membuka galeri HP.
class ProductPhotoField extends StatelessWidget {
  final String productId;
  final String photoPath;
  final ValueChanged<String> onChanged;
  final ProductPhotoService? service;

  const ProductPhotoField({
    super.key,
    required this.productId,
    required this.photoPath,
    required this.onChanged,
    this.service,
  });

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final photos = service ?? ProductPhotoService();
    try {
      final path = await photos.pickAndStore(productId);
      if (path == null) return;
      if (photoPath.isNotEmpty && photoPath != path) {
        await photos.delete(photoPath);
      }
      onChanged(path);
    } catch (_) {
      if (!context.mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        l10n.productPhotoFailed,
        customMessage: l10n.productPhotoFailed,
      );
    }
  }

  Future<void> _remove() async {
    await (service ?? ProductPhotoService()).delete(photoPath);
    onChanged('');
  }

  /// Desktop memakai penyimpanan berkas komputer, bukan galeri HP.
  bool get _isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasPhoto = ProductPhotoService.exists(photoPath);
    final photoHint = _isDesktop
        ? l10n.productPhotoHintDesktop
        : l10n.productPhotoHint;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 72,
                height: 72,
                child: hasPhoto
                    ? Image.file(
                        File(photoPath),
                        key: const Key('product-photo-preview'),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder(context),
                      )
                    : _placeholder(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.productPhoto,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    photoHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              key: const Key('product-photo-pick'),
              onPressed: () => _pick(context),
              child: Text(l10n.productPhotoPick),
            ),
            if (hasPhoto)
              IconButton(
                key: const Key('product-photo-remove'),
                tooltip: l10n.productPhotoRemove,
                onPressed: _remove,
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) => Container(
    color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
    child: Icon(AppIcons.product, color: Theme.of(context).primaryColor),
  );
}
