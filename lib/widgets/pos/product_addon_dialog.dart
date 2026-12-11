import 'package:flutter/material.dart';
import '../../models/product_addon.dart';
import '../../utils/currency_utils.dart';
import '../../utils/app_icons.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppIcons.info,
                    color: Theme.of(context).primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Select Add-ons',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: widget.addOns.isEmpty
                  ? Center(
                      child: Text(
                        'No add-ons available',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: widget.addOns.length,
                      itemBuilder: (context, index) {
                        final addOn = widget.addOns[index];
                        final isSelected = _selectedIds.contains(addOn.id);
                        final selectedColor = isDark
                            ? const Color(0xFF34D399)
                            : Theme.of(context).primaryColor;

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
                                      ? selectedColor.withValues(alpha: 0.2)
                                      : (isDark
                                            ? const Color(0xFF2A3F3C)
                                            : Colors.white),
                                  border: Border.all(
                                    color: isSelected
                                        ? selectedColor
                                        : (isDark
                                              ? Colors.white.withValues(
                                                  alpha: 0.15,
                                                )
                                              : Colors.grey[300]!),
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
                                            ? selectedColor.withValues(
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
                                            ? selectedColor
                                            : Colors.grey,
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
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '+${CurrencyUtils.formatRupiah(addOn.price)}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500,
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
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, _selectedIds),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
