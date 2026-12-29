import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product_variant.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import '../../themes/app_colors.dart';

class ProductVariantDialog extends StatelessWidget {
  final List<ProductVariant> variants;
  final String? selectedVariantId;

  const ProductVariantDialog({
    super.key,
    required this.variants,
    this.selectedVariantId,
  });

  static Future<String?> show(
    BuildContext context,
    List<ProductVariant> variants, {
    String? selectedVariantId,
  }) async {
    return await showDialog<String>(
      context: context,
      builder: (context) => ProductVariantDialog(
        variants: variants,
        selectedVariantId: selectedVariantId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.accentSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(AppIcons.info, color: colors.accent, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    l10n?.selectVariantTitle ?? 'Pilih Varian',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Flexible(
              child: variants.isEmpty
                  ? Center(
                      child: Text(
                        l10n?.noVariantsAvailable ?? 'Belum ada varian',
                        style: TextStyle(fontSize: 14, color: muted),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: variants.length,
                      itemBuilder: (context, index) {
                        final variant = variants[index];
                        final isSelected = variant.id == selectedVariantId;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.pop(context, variant.id),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.accentSurface
                                      : colors.surface,
                                  border: Border.all(
                                    color: isSelected
                                        ? colors.accent
                                        : colors.border,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? colors.accent.withValues(
                                                alpha: 0.2,
                                              )
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        isSelected
                                            ? Icons.check_circle
                                            : Icons.circle_outlined,
                                        color: isSelected
                                            ? colors.accent
                                            : muted,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            variant.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            variant.priceModifier >= 0
                                                ? '+${CurrencyUtils.formatRupiah(variant.priceModifier)}'
                                                : CurrencyUtils.formatRupiah(
                                                    variant.priceModifier,
                                                  ),
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: variant.priceModifier >= 0
                                                  ? colors.success
                                                  : colors.danger,
                                              fontWeight: FontWeight.w500,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n?.cancel ?? 'Batal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
