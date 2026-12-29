import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product.dart';
import '../../themes/app_colors.dart';
import '../../utils/currency_utils.dart';
import 'product_avatar.dart';

class POSProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const POSProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: product.name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ProductAvatar(
                        name: product.name,
                        seed: product.id,
                        photoPath: product.photoPath,
                        size: 56,
                        radius: 13,
                        fontSize: 22,
                      ),
                      const SizedBox(height: 8),
                      Flexible(
                        child: Text(
                          product.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accentSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          CurrencyUtils.formatRupiah(product.sellingPrice),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: colors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onToggleFavorite != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Tooltip(
                      message: isFavorite
                          ? (l10n?.favoriteRemove ?? 'Hapus favorit')
                          : (l10n?.favoriteAdd ?? 'Tandai favorit'),
                      child: IconButton(
                        key: Key('pos-favorite-${product.id}'),
                        onPressed: onToggleFavorite,
                        icon: Icon(
                          isFavorite
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 20,
                          color: isFavorite ? colors.warning : colors.muted,
                        ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(40, 40),
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
