import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/barcode_action.dart';

class BarcodeNotFoundDialog extends StatelessWidget {
  final String barcode;

  const BarcodeNotFoundDialog({super.key, required this.barcode});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n?.barcodeNotFoundTitle ?? 'Product Not Found'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n?.barcodeNumberLabel(barcode) ?? 'Barcode: $barcode'),
          SizedBox(height: 16),
          Text(
            l10n?.barcodeNotFoundBody ??
                'No product found with this barcode.',
          ),
          SizedBox(height: 8),
          Text(
            l10n?.barcodeNotFoundQuestion ??
                'What would you like to do?',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(BarcodeAction.createNew),
          child: Text(
            l10n?.createNewProductAction ?? 'Create New Product',
          ),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(BarcodeAction.assignExisting),
          child: Text(
            l10n?.assignExistingProductAction ??
                'Assign to Existing Product',
          ),
        ),
      ],
    );
  }

  static Future<BarcodeAction?> show(BuildContext context, String barcode) {
    return showDialog<BarcodeAction>(
      context: context,
      builder: (context) => BarcodeNotFoundDialog(barcode: barcode),
    );
  }
}
