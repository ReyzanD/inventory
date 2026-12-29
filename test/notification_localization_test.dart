import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_notification.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/notification_item.dart';

Widget _wrap(Widget child, {required Locale locale}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: InventoryTheme.theme,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('English low-stock notification is fully localized', (
    tester,
  ) async {
    final notification = InventoryNotification.lowStock(
      id: 'low_stock_milk',
      itemName: 'Fresh Milk',
      currentQuantity: 2,
      unit: 'L',
      threshold: 5,
    );

    await tester.pumpWidget(
      _wrap(
        NotificationItem(
          notification: notification,
          onTap: () {},
          onDismiss: () {},
          onViewItem: () {},
        ),
        locale: const Locale('en'),
      ),
    );

    expect(find.text('Low Stock Alert'), findsOneWidget);
    expect(
      find.text('Fresh Milk is down to 2.00 L (minimum threshold: 5.00 L)'),
      findsOneWidget,
    );
    expect(find.text('View Stock'), findsOneWidget);
    expect(find.textContaining('stoknya tinggal'), findsNothing);
  });

  testWidgets('English margin and expiry notifications are localized', (
    tester,
  ) async {
    final margin = InventoryNotification.lowMargin(
      id: 'margin_latte',
      productName: 'Latte',
      sellingPrice: 10000,
      cogs: 15000,
    );
    final expiry = InventoryNotification.expiry(
      id: 'expiry_milk',
      itemName: 'Fresh Milk',
      expiryDate: DateTime(2026, 12, 30),
    );

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            NotificationItem(
              notification: margin,
              onTap: () {},
              onDismiss: () {},
            ),
            NotificationItem(
              notification: expiry,
              onTap: () {},
              onDismiss: () {},
            ),
          ],
        ),
        locale: const Locale('en'),
      ),
    );

    expect(find.text('Unhealthy Product Margin'), findsOneWidget);
    expect(
      find.text(
        'Latte sells for Rp 10.000 while COGS is Rp 15.000: '
        'loses Rp 5.000 per unit.',
      ),
      findsOneWidget,
    );
    expect(find.text('Expiry Warning'), findsOneWidget);
    expect(find.text('Fresh Milk expires on 30/12/2026'), findsOneWidget);
  });
}
