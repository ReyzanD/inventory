import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/receipt.dart';
import 'package:inventory/services/bluetooth_printer_service.dart';
import 'package:inventory/services/receipt_output_service.dart';
import 'package:inventory/widgets/pos/bluetooth_printer_dialog.dart';
import 'package:inventory/widgets/pos/receipt_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingReceiptOutput extends ReceiptOutputService {
  final List<ReceiptCopy> printCalls = [];
  final List<ReceiptCopy> shareCalls = [];

  @override
  Future<void> printReceipt(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    printCalls.add(copy);
  }

  @override
  Future<void> shareReceipt(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    shareCalls.add(copy);
  }
}

class _FakeTransport implements BluetoothPrinterTransport {
  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<bool> isEnabled() async => true;

  @override
  Future<List<PrinterDevice>> pairedDevices() async => const [
    PrinterDevice(name: 'Printer Kasir', macAddress: 'AA:BB:CC:DD:EE:01'),
  ];

  @override
  Future<bool> isConnected() async => true;

  @override
  Future<bool> connect(String macAddress) async => true;

  @override
  Future<bool> write(List<int> bytes) async => true;

  @override
  Future<void> disconnect() async {}
}

class _StubReceiptOutput extends ReceiptOutputService {
  @override
  Future<Uint8List> buildEscPos(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async => Uint8List.fromList([0x1B, 0x40, 0x0A]);
}

PosTransaction _sale() => PosTransaction(
  id: 'sale-1',
  orderNumber: 3,
  items: const [],
  subtotal: 20000,
  tax: 0,
  discount: 0,
  total: 20000,
  paymentMethod: PaymentMethod.cash,
  transactionDate: DateTime(2026, 12, 24, 9),
);

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('id'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('defaults to the customer receipt and passes the chosen copy', (
    tester,
  ) async {
    final output = _RecordingReceiptOutput();
    final bluetooth = BluetoothPrinterService(
      transport: _FakeTransport(),
      receiptOutput: _StubReceiptOutput(),
    );

    await tester.pumpWidget(
      _wrap(
        ReceiptActions(
          transaction: _sale(),
          service: output,
          bluetoothService: bluetooth,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('receipt-print-button')));
    await tester.pumpAndSettle();
    expect(output.printCalls, [ReceiptCopy.customer]);

    await tester.tap(find.text('Barista'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('receipt-print-button')));
    await tester.pumpAndSettle();
    expect(output.printCalls, [ReceiptCopy.customer, ReceiptCopy.barista]);

    await tester.tap(find.byKey(const Key('receipt-share-button')));
    await tester.pumpAndSettle();
    expect(output.shareCalls, [ReceiptCopy.barista]);

    await tester.tap(find.byKey(const Key('receipt-bluetooth-button')));
    await tester.pumpAndSettle();
    final dialog = tester.widget<BluetoothPrinterDialog>(
      find.byType(BluetoothPrinterDialog),
    );
    expect(dialog.copy, ReceiptCopy.barista);

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
  });

  testWidgets('shows the customer and barista options in English too', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReceiptActions(
            transaction: _sale(),
            service: _RecordingReceiptOutput(),
          ),
        ),
      ),
    );

    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Barista'), findsOneWidget);
  });

  testWidgets('copy selector fits the narrow receipt dialog on a phone', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 220,
              child: ReceiptActions(
                transaction: _sale(),
                service: _RecordingReceiptOutput(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('receipt-copy-selector')), findsOneWidget);
    expect(find.byKey(const Key('receipt-print-button')), findsOneWidget);
  });
}
