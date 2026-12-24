import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/inventory_item.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/store_handoff_service.dart';

void main() {
  final service = StoreHandoffService();

  test('catalog file keeps stock, prices, and product components', () {
    final item = InventoryItem(
      id: 'inv-1',
      name: 'Biji Kopi',
      description: 'Arabika',
      quantity: 2.5,
      unit: 'kg',
      costPerUnit: 90000,
      sellingPricePerUnit: 120000,
      dateAdded: DateTime(2026, 1, 1),
      category: 'Bahan',
      lowStockThreshold: 0.5,
    );
    final product = Product(
      id: 'prod-1',
      name: 'Espresso',
      description: '',
      sellingPrice: 18000,
      components: [
        ProductComponent(
          inventoryItemId: 'inv-1',
          quantityNeeded: 18,
          unit: 'g',
        ),
      ],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );

    final json = service.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: [item],
      products: [product],
    );
    final parsed = service.tryParseCatalog(json);

    expect(parsed, isNotNull);
    expect(parsed!.storeName, 'Kopi Senja');
    expect(parsed.inventoryItems.single.quantity, 2.5);
    expect(parsed.inventoryItems.single.unit, 'kg');
    expect(parsed.products.single.components.single.inventoryItemId, 'inv-1');
    expect(parsed.products.single.components.single.quantityNeeded, 18);
    expect(parsed.products.single.components.single.unit, 'g');
  });

  test(
    'shift file round-trips transactions with payment method and add-ons',
    () {
      final transaction = PosTransaction(
        id: 'trx-1',
        orderNumber: 4,
        items: [
          PosTransactionItem(
            productId: 'prod-1',
            productName: 'Espresso',
            quantity: 2,
            unitPrice: 18000,
            totalItemPrice: 36000,
            variantId: 'var-1',
            variantName: 'Large',
            addOnIds: const ['add-1'],
            addOnNames: const ['Extra Shot'],
          ),
        ],
        subtotal: 36000,
        tax: 3600,
        discount: 1000,
        total: 38600,
        paymentMethod: PaymentMethod.eWallet,
        transactionDate: DateTime(2026, 2, 3, 14, 30),
      );

      final json = service.buildShiftJson(
        storeName: 'Kopi Senja',
        cashierName: 'Rina',
        shiftStartedAt: DateTime(2026, 2, 3, 8),
        transactions: [transaction],
      );
      final parsed = service.tryParseShift(json);

      expect(parsed, isNotNull);
      expect(parsed!.cashierName, 'Rina');
      expect(parsed.transactions.single.id, 'trx-1');
      expect(parsed.transactions.single.orderNumber, 4);
      expect(parsed.transactions.single.receiptNumber, '#004');
      expect(parsed.transactions.single.total, 38600);
      expect(parsed.transactions.single.paymentMethod, PaymentMethod.eWallet);
      expect(parsed.transactions.single.items.single.variantName, 'Large');
      expect(parsed.transactions.single.items.single.addOnNames, [
        'Extra Shot',
      ]);
      expect(parsed.total, 38600);
    },
  );

  test('a catalog file is not mistaken for a shift file', () {
    final json = service.buildCatalogJson(
      storeName: 'Kopi Senja',
      inventoryItems: const [],
      products: const [],
    );

    expect(service.tryParseShift(json), isNull);
    expect(service.tryParseCatalog(json), isNotNull);
  });
}
