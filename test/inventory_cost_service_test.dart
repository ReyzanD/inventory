import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/services/inventory_cost_service.dart';

InventoryItem _item(String id, DateTime dateAdded, {double quantity = 10}) {
  return InventoryItem(
    id: id,
    name: id,
    description: '',
    quantity: quantity,
    unit: 'kg',
    costPerUnit: 1000,
    dateAdded: dateAdded,
    category: 'Bahan',
  );
}

void main() {
  test('period cost uses inclusive bounds without admitting adjacent days', () {
    final items = [
      _item('before', DateTime(2026, 12, 7, 23, 59, 59)),
      _item('start', DateTime(2026, 12, 8)),
      _item('end', DateTime(2026, 12, 8, 23, 59, 59, 999)),
      _item('after', DateTime(2026, 12, 9)),
    ];

    final total = InventoryCostService.calculateTotalCostByPeriod(
      items: items,
      startDate: DateTime(2026, 12, 8),
      endDate: DateTime(2026, 12, 8, 23, 59, 59, 999),
    );

    expect(total, 20000);
  });

  test('week cost stops on Sunday instead of spilling into next Monday', () {
    final monday = DateTime(2026, 12, 7);
    final sunday = DateTime(2026, 12, 13);
    final nextMonday = DateTime(2026, 12, 14);

    final items = [
      _item('monday', monday),
      _item('sunday', DateTime(sunday.year, sunday.month, sunday.day, 23)),
      _item('next-monday', nextMonday),
    ];

    final weekCost = InventoryCostService.calculateTotalCostByPeriod(
      items: items,
      startDate: monday,
      endDate: DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59, 999),
    );
    expect(weekCost, 20000);
  });
}
