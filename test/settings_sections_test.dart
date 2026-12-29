import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/app_settings.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/inventory_item_detail_sheet.dart';
import 'package:inventory/widgets/settings/appearance_settings_section.dart';
import 'package:inventory/widgets/settings/general_settings_section.dart';
import 'package:inventory/widgets/settings/inventory_settings_section.dart';
import 'package:inventory/widgets/settings/notification_settings_section.dart';
import 'package:inventory/widgets/settings/other_settings_section.dart';
import 'package:inventory/widgets/settings/role_settings_section.dart';
import 'package:inventory/widgets/settings/target_settings_section.dart';

final _l10n = lookupAppLocalizations(const Locale('id'));

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: InventoryTheme.theme,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('GeneralSettingsSection selects a language', (tester) async {
    AppSettings? changed;
    await tester.pumpWidget(
      _wrap(
        GeneralSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (s) => changed = s,
        ),
      ),
    );

    expect(find.text(_l10n.selectLanguage), findsOneWidget);
    await tester.tap(find.text(_l10n.english));
    await tester.pumpAndSettle();

    expect(changed?.languageCode, 'en');
    expect(changed?.countryCode, 'US');
  });

  testWidgets('AppearanceSettingsSection shows theme and format options', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AppearanceSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (_) {},
        ),
      ),
    );

    expect(find.text(_l10n.lightTheme), findsOneWidget);
    expect(find.text(_l10n.darkTheme), findsOneWidget);
    expect(find.text(_l10n.systemTheme), findsOneWidget);
    expect(find.text(_l10n.currencySymbol), findsOneWidget);
    expect(find.text(_l10n.dateFormat), findsOneWidget);
  });

  testWidgets('InventorySettingsSection shows the low stock threshold', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        InventorySettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (_) {},
        ),
      ),
    );

    expect(find.text(_l10n.defaultLowStockThreshold), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('NotificationSettingsSection toggles a notification', (
    tester,
  ) async {
    AppSettings? changed;
    await tester.pumpWidget(
      _wrap(
        NotificationSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (s) => changed = s,
        ),
      ),
    );

    expect(find.text(_l10n.lowStockNotifications), findsOneWidget);
    expect(find.text(_l10n.expiryNotifications), findsOneWidget);
    expect(find.text(_l10n.transactionNotifications), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();
    expect(changed?.enableLowStockNotifications, isFalse);
  });

  testWidgets('OtherSettingsSection renders backup and behavior switches', (
    tester,
  ) async {
    AppSettings? changed;
    await tester.pumpWidget(
      _wrap(
        OtherSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (s) => changed = s,
        ),
      ),
    );

    expect(find.text(_l10n.autoBackup), findsOneWidget);
    expect(find.text(_l10n.soundEffects), findsOneWidget);
    expect(find.text(_l10n.hapticFeedback), findsOneWidget);
    expect(find.text(_l10n.backupRestore), findsOneWidget);

    await tester.tap(find.text(_l10n.soundEffects));
    await tester.pumpAndSettle();
    expect(changed?.enableSoundEffects, isFalse);
  });

  testWidgets('RoleSettingsSection confirms before changing the role', (
    tester,
  ) async {
    AppSettings? changed;
    await tester.pumpWidget(
      _wrap(
        RoleSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (s) => changed = s,
        ),
      ),
    );

    expect(find.text(_l10n.deviceRoleTitle), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.roleCashier).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('role-change-confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('role-change-confirm')));
    await tester.pumpAndSettle();

    expect(changed?.storeRole, 'cashier');
  });

  testWidgets('TargetSettingsSection updates the profit target', (
    tester,
  ) async {
    AppSettings? changed;
    await tester.pumpWidget(
      _wrap(
        TargetSettingsSection(
          settings: AppSettings(),
          onSettingsChanged: (s) => changed = s,
        ),
      ),
    );

    expect(find.text(_l10n.profitTarget), findsOneWidget);
    final field = find.byKey(const Key('profit-target-field'));
    expect(field, findsOneWidget);

    await tester.enterText(field, '500000');
    await tester.pumpAndSettle();
    expect(changed?.profitTarget, 500000);
  });

  testWidgets('InventoryItemDetailSheet shows item name and stock', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          height: 600,
          child: InventoryItemDetailSheet(
            item: InventoryItem(
              id: 'i1',
              name: 'Susu Segar',
              description: '',
              quantity: 5,
              unit: 'L',
              costPerUnit: 18000,
              dateAdded: DateTime(2026, 1, 1),
              category: 'Bahan Baku',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Susu Segar'), findsOneWidget);
    expect(find.byKey(const Key('detail-stock-line')), findsOneWidget);
  });
}
