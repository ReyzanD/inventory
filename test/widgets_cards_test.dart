import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/widgets/inventory_item_card.dart';

void main() {
  testWidgets('InventoryItemCard displays quantity and prices plainly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InventoryItemCard(
            name: 'Sugar',
            description: 'White sugar',
            quantity: 12.5,
            unit: 'kg',
            costPerUnit: 10,
            sellingPricePerUnit: 12,
            category: 'Food',
            dateAdded: DateTime(2024, 1, 1),
            onEdit: _noop,
            onDelete: _noop,
          ),
        ),
      ),
    );

    expect(find.textContaining('12.50 kg'), findsOneWidget);
    // Harga modal per unit ditampilkan sebagai "Rp <harga>/kg" tanpa label.
    expect(find.textContaining('10/kg'), findsOneWidget);
    // Label harga jual memakai bahasa Indonesia.
    expect(find.textContaining('Jual:'), findsOneWidget);
  });
}

void _noop() {}
