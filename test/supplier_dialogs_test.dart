import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/widgets/supplier/restock_dialog.dart';
import 'package:inventory/widgets/supplier/supplier_form_dialog.dart';

InventoryItem _item({String id = 'item-gula', double cost = 12000}) =>
    InventoryItem(
      id: id,
      name: 'Gula Pasir',
      description: '',
      quantity: 2,
      unit: 'kg',
      costPerUnit: cost,
      dateAdded: DateTime(2026, 1, 1),
      category: 'Bahan Baku',
    );

Widget _host(Widget Function(BuildContext context) onPressed) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(child: onPressed(context)),
      ),
    ),
  );
}

void main() {
  group('SupplierFormDialog', () {
    testWidgets('menolak nama supplier kosong', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => TextButton(
            onPressed: () => SupplierFormDialog.show(context),
            child: const Text('Buka'),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Supplier'), findsOneWidget);

      await tester.tap(find.byKey(const Key('supplier-form-save')));
      await tester.pumpAndSettle();

      expect(find.text('Nama supplier wajib diisi'), findsOneWidget);
      // Dialog tidak tertutup saat validasi gagal.
      expect(find.text('Tambah Supplier'), findsOneWidget);
    });

    testWidgets('menolak format email yang salah', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => TextButton(
            onPressed: () => SupplierFormDialog.show(context),
            child: const Text('Buka'),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('supplier-form-name')),
        'CV Sumber Gula',
      );
      await tester.enterText(
        find.byKey(const Key('supplier-form-email')),
        'bukan-email',
      );

      await tester.tap(find.byKey(const Key('supplier-form-save')));
      await tester.pumpAndSettle();

      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(find.text('Tambah Supplier'), findsOneWidget);
    });
  });

  group('RestockDialog', () {
    testWidgets('mengembalikan jumlah, harga, dan total belanja', (tester) async {
      RestockInput? result;

      await tester.pumpWidget(
        _host(
          (context) => TextButton(
            onPressed: () async {
              result = await RestockDialog.show(
                context,
                items: [_item()],
                supplierName: 'CV Sumber Gula',
                initialItem: _item(),
              );
            },
            child: const Text('Buka'),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      // Harga beli terisi otomatis dari HPP item saat ini.
      expect(find.text('12.000'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('restock-quantity-field')),
        '5',
      );
      await tester.pump();

      expect(find.text('Total belanja: Rp 60.000'), findsOneWidget);

      await tester.tap(find.byKey(const Key('restock-submit')));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.item.id, 'item-gula');
      expect(result!.quantity, 5);
      expect(result!.unitCost, 12000);
      expect(result!.recordExpense, isTrue);
      expect(result!.total, 60000);
    });

    testWidgets('wajib memilih item sebelum menyimpan', (tester) async {
      RestockInput? result;

      await tester.pumpWidget(
        _host(
          (context) => TextButton(
            onPressed: () async {
              result = await RestockDialog.show(
                context,
                items: [_item(), _item(id: 'item-susu')],
                supplierName: 'CV Sumber Gula',
              );
            },
            child: const Text('Buka'),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('restock-submit')));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.text('Pilih item yang dipasok'), findsOneWidget);
      expect(find.text('Tambah Stok'), findsOneWidget);
    });
  });
}
