import 'package:flutter/material.dart';
import '../../models/barcode_action.dart';

class BarcodeNotFoundDialog extends StatelessWidget {
  final String barcode;

  const BarcodeNotFoundDialog({
    Key? key,
    required this.barcode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Product Not Found'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Barcode: $barcode'),
          SizedBox(height: 16),
          Text('No product found with this barcode.'),
          SizedBox(height: 8),
          Text('What would you like to do?'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(BarcodeAction.createNew),
          child: Text('Create New Product'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(BarcodeAction.assignExisting),
          child: Text('Assign to Existing Product'),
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

