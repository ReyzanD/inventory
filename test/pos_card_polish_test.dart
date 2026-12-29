import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/pos/pos_product_card.dart';
import 'package:inventory/widgets/pos/product_avatar.dart';

Product _product() => Product(
  id: 'p1',
  name: 'Kopi Susu',
  description: 'Kopi susu gula aren',
  sellingPrice: 18000,
  components: const [],
  category: 'Minuman',
  dateCreated: DateTime(2026, 1, 1),
);

void main() {
  testWidgets('POS product card fits a compact 176px tile with readable type', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: InventoryTheme.theme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 190,
              height: 176,
              child: POSProductCard(
                product: _product(),
                onTap: () {},
                onToggleFavorite: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final name = tester.widget<Text>(find.text('Kopi Susu'));
    final price = tester.widget<Text>(find.text('Rp 18.000'));
    final avatar = tester.widget<ProductAvatar>(find.byType(ProductAvatar));

    expect(name.style?.fontSize, greaterThanOrEqualTo(14));
    expect(price.style?.fontSize, greaterThanOrEqualTo(13));
    expect(avatar.size, lessThanOrEqualTo(56));
  });
}
