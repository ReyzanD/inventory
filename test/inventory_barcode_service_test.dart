import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:inventory/services/inventory_barcode_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('stores, finds, and clears inventory barcodes', () async {
    final service = InventoryBarcodeService();

    expect(await service.barcodeFor('item-1'), isNull);
    expect(await service.itemIdForBarcode('899123'), isNull);

    await service.setBarcode('item-1', '899123');
    await service.setBarcode('item-2', '899456');

    expect(await service.barcodeFor('item-1'), '899123');
    expect(await service.itemIdForBarcode('899456'), 'item-2');

    // Satu barcode hanya untuk satu item.
    await service.setBarcode('item-3', '899123');
    expect(await service.barcodeFor('item-1'), isNull);
    expect(await service.itemIdForBarcode('899123'), 'item-3');

    await service.setBarcode('item-2', '');
    expect(await service.barcodeFor('item-2'), isNull);
    await service.setBarcode('item-3', null);
    expect(await service.itemIdForBarcode('899123'), isNull);
  });
}
