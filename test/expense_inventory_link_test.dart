import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/expense.dart';

Expense _expense({String? inventoryItemId}) => Expense(
  id: 'e1',
  description: 'Pembelian Inventori: Gula',
  amount: 50000,
  category: ExpenseCategory.supplies,
  expenseDate: DateTime(2026, 1, 2),
  notes: 'Pembelian awal: 5 kg',
  dateCreated: DateTime(2026, 1, 2, 10),
  inventoryItemId: inventoryItemId,
);

void main() {
  test('inventoryItemId survives toMap/fromMap', () {
    final restored = Expense.fromMap(
      _expense(inventoryItemId: 'item-7').toMap(),
    );

    expect(restored.inventoryItemId, 'item-7');
    expect(restored.description, 'Pembelian Inventori: Gula');
  });

  test('expenses written before the column existed load with a null link', () {
    final legacy = _expense().toMap()..remove('inventoryItemId');

    expect(Expense.fromMap(legacy).inventoryItemId, isNull);
  });

  test('copyWith keeps the link when only text changes', () {
    final renamed = _expense(inventoryItemId: 'item-7').copyWith(
      description: 'Pembelian Inventori: Gula Pasir',
    );

    expect(renamed.inventoryItemId, 'item-7');
    expect(renamed.description, 'Pembelian Inventori: Gula Pasir');
  });

  test('copyWith can clear notes without dropping drawer and supplier links', () {
    final original = _expense(inventoryItemId: 'item-7').copyWith(
      supplierId: 'supplier-3',
      paidFromDrawer: true,
    );

    final cleared = original.copyWith(notes: null);

    expect(cleared.notes, isNull);
    expect(cleared.inventoryItemId, 'item-7');
    expect(cleared.supplierId, 'supplier-3');
    expect(cleared.paidFromDrawer, isTrue);
  });
}
