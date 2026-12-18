import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/inventory_item_card.dart';

InventoryItemCard _card({
  double quantity = 12,
  double costPerUnit = 10000,
  double? sellingPricePerUnit = 12500,
  String category = 'Food',
  double lowStockThreshold = 5,
}) {
  return InventoryItemCard(
    name: 'Gula Aren',
    description: 'Gula aren premium',
    quantity: quantity,
    unit: 'kg',
    costPerUnit: costPerUnit,
    sellingPricePerUnit: sellingPricePerUnit,
    category: category,
    dateAdded: DateTime(2026, 3, 4),
    lowStockThreshold: lowStockThreshold,
    onEdit: () {},
    onDelete: () {},
  );
}

Widget _host(Widget card, {ThemeData? theme}) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: theme ?? InventoryTheme.theme,
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, height: 220, child: card),
      ),
    ),
  );
}

void main() {
  testWidgets('card uses Indonesian labels for prices and dates', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_card()));

    expect(find.textContaining('Jual:'), findsOneWidget);
    expect(find.textContaining('Sell:'), findsNothing);
    expect(find.textContaining('Ditambahkan:'), findsOneWidget);
    expect(find.textContaining('Added:'), findsNothing);
    expect(find.text('Makanan'), findsOneWidget);
  });

  testWidgets('stock pill shows the warning state instead of a Low badge', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_card(quantity: 2, lowStockThreshold: 5)));

    expect(find.text('Stok Menipis'), findsOneWidget);
    expect(find.text('Low'), findsNothing);
  });

  testWidgets('healthy stock shows Aman', (tester) async {
    await tester.pumpWidget(_host(_card(quantity: 12, lowStockThreshold: 5)));

    expect(find.text('Aman'), findsOneWidget);
  });

  testWidgets('empty stock shows Habis', (tester) async {
    await tester.pumpWidget(_host(_card(quantity: 0, lowStockThreshold: 5)));

    expect(find.text('Habis'), findsOneWidget);
  });

  testWidgets('dark mode selling price and margin badge meet AA contrast', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(_card(), theme: InventoryTheme.darkTheme),
    );

    final sellText = tester.widget<Text>(
      find.textContaining('Jual:').first,
    );
    expect(sellText.style?.color, AppColors.dark.success);

    final badge = tester.widget<Container>(
      find.byKey(const Key('inventory-margin-badge')),
    );
    expect(
      (badge.decoration as BoxDecoration).color,
      AppColors.dark.successSurface,
    );

    final badgeText = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('inventory-margin-badge')),
        matching: find.byType(Text),
      ),
    );
    expect(badgeText.style?.color, AppColors.dark.success);
  });
}
