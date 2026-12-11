import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/providers/inventory_provider.dart';
import 'package:inventory/services/cache_service.dart';
import 'package:inventory/widgets/deduct_stock_dialog.dart';
import 'inventory_provider_test.mocks.dart';

void main() {
  group('InventoryProvider.deductStockFromItem', () {
    setUp(() {
      CacheService().clearAll();
    });

    test('deducts quantity and updates stored item', () async {
      final mockService = MockInventoryService();
      var stored = [
        InventoryItem(
          id: 'milk-1',
          name: 'Susu Segar',
          description: '',
          quantity: 10.0,
          unit: 'liter',
          costPerUnit: 20000,
          dateAdded: DateTime(2026, 1, 1),
          category: 'Dairy',
        ),
      ];
      when(mockService.getAllInventoryItems()).thenAnswer((_) async => stored);
      when(mockService.getAllProducts()).thenAnswer((_) async => []);
      when(mockService.updateInventoryItem(any)).thenAnswer((invocation) async {
        final updated = invocation.positionalArguments.first as InventoryItem;
        stored = [updated];
      });

      final provider = InventoryProvider.forTesting(mockService);
      await provider.loadInventoryItems();

      await provider.deductStockFromItem('milk-1', 2.5, reason: 'Kedaluwarsa');

      expect(provider.inventoryItems.single.quantity, 7.5);
      verify(mockService.updateInventoryItem(any)).called(1);
    });

    test(
      'throws ArgumentError when deducting more than current stock',
      () async {
        final mockService = MockInventoryService();
        final stored = [
          InventoryItem(
            id: 'milk-1',
            name: 'Susu Segar',
            description: '',
            quantity: 5.0,
            unit: 'liter',
            costPerUnit: 20000,
            dateAdded: DateTime(2026, 1, 1),
            category: 'Dairy',
          ),
        ];
        when(
          mockService.getAllInventoryItems(),
        ).thenAnswer((_) async => stored);
        when(mockService.getAllProducts()).thenAnswer((_) async => []);

        final provider = InventoryProvider.forTesting(mockService);
        await provider.loadInventoryItems();

        await expectLater(
          provider.deductStockFromItem('milk-1', 6.0, reason: 'Kedaluwarsa'),
          throwsArgumentError,
        );
      },
    );

    test(
      'throws ArgumentError when reason is empty or quantity <= 0',
      () async {
        final mockService = MockInventoryService();
        when(mockService.getAllInventoryItems()).thenAnswer((_) async => []);
        when(mockService.getAllProducts()).thenAnswer((_) async => []);

        final provider = InventoryProvider.forTesting(mockService);

        await expectLater(
          provider.deductStockFromItem('milk-1', 0, reason: 'Kedaluwarsa'),
          throwsArgumentError,
        );
        await expectLater(
          provider.deductStockFromItem('milk-1', 1, reason: '   '),
          throwsArgumentError,
        );
      },
    );
  });

  group('DeductStockDialog', () {
    testWidgets('validates stock limit and returns custom/quick reason', (
      tester,
    ) async {
      Map<String, dynamic>? dialogResult;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  dialogResult = await showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (_) => const DeductStockDialog(
                      itemName: 'Susu Segar',
                      unit: 'liter',
                      currentQuantity: 5.0,
                    ),
                  );
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      // Coba kurangi melebihi stok (8 > 5) dan tanpa alasan.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Jumlah yang dikurangi'),
        '8',
      );
      await tester.tap(find.text('Kurangi'));
      await tester.pump();

      expect(find.textContaining('Melebihi stok saat ini'), findsOneWidget);
      expect(find.text('Masukkan alasan pengurangan stok'), findsOneWidget);
      expect(dialogResult, isNull);

      // Isi jumlah valid dan pilih chip alasan cepat.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Jumlah yang dikurangi'),
        '2',
      );
      await tester.tap(find.text('Kedaluwarsa'));
      await tester.pump();
      await tester.tap(find.text('Kurangi'));
      await tester.pumpAndSettle();

      expect(dialogResult, isNotNull);
      expect(dialogResult!['quantity'], 2.0);
      expect(dialogResult!['reason'], 'Kedaluwarsa');
      expect(dialogResult!['recordAsExpense'], isFalse);
    });
  });
}
