import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/product_addon.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';
import '../../themes/app_colors.dart';

class ProductAddOnDialog extends StatefulWidget {
  final List<ProductAddOn> addOns;
  final List<String> selectedAddOnIds;

  const ProductAddOnDialog({
    super.key,
    required this.addOns,
    this.selectedAddOnIds = const [],
  });

  static Future<List<String>?> show(
    BuildContext context,
    List<ProductAddOn> addOns, {
    List<String> selectedAddOnIds = const [],
  }) async {
    return await showDialog<List<String>>(
      context: context,
      builder: (context) => ProductAddOnDialog(
        addOns: addOns,
        selectedAddOnIds: selectedAddOnIds,
      ),
    );
  }

  @override
  State<ProductAddOnDialog> createState() => _ProductAddOnDialogState();
}

class _ProductAddOnDialogState extends State<ProductAddOnDialog> {
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List<String>.from(widget.selectedAddOnIds);
  }

  void _toggleAddOn(String addOnId) {
    setState(() {
      if (_selectedIds.contains(addOnId)) {
        _selectedIds.remove(addOnId);
      } else {
        _selectedIds.add(addOnId);
      }
    });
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
                    l10n?.selectAddOnsTitle ?? 'Pilih Tambahan',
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
              child: widget.addOns.isEmpty
                  ? Center(
                      child: Text(
                        l10n?.noAddOnsAvailable ?? 'Belum ada tambahan',
                        style: TextStyle(fontSize: 14, color: muted),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: widget.addOns.length,
                      itemBuilder: (context, index) {
                        final addOn = widget.addOns[index];
                        final isSelected = _selectedIds.contains(addOn.id);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _toggleAddOn(addOn.id),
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
                                            ? Icons.check_box
                                            : Icons.check_box_outline_blank,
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
                                            addOn.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '+${CurrencyUtils.formatRupiah(addOn.price)}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: colors.success,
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
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('product-addon-confirm'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                  onPressed: () => Navigator.pop(context, _selectedIds),
                  child: Text(l10n?.applySelectionAction ?? 'Pilih'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
