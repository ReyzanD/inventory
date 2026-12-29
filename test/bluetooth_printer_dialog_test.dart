import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/receipt.dart';
import 'package:inventory/services/bluetooth_printer_service.dart';
import 'package:inventory/services/receipt_output_service.dart';
import 'package:inventory/widgets/pos/bluetooth_printer_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTransport implements BluetoothPrinterTransport {
  bool permissionGranted = true;
  bool enabled = true;
  bool connected = false;
  bool connectResult = true;
  bool writeResult = true;
  List<int>? written;
  List<PrinterDevice> devices = const [
    PrinterDevice(name: 'Printer Kasir', macAddress: 'AA:BB:CC:DD:EE:01'),
    PrinterDevice(name: 'Printer Cadangan', macAddress: 'AA:BB:CC:DD:EE:02'),
  ];

  @override
  Future<bool> isPermissionGranted() async => permissionGranted;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<List<PrinterDevice>> pairedDevices() async => devices;

  @override
  Future<bool> isConnected() async => connected;

  @override
  Future<bool> connect(String macAddress) async {
    connected = connectResult;
    return connectResult;
  }

  @override
  Future<bool> write(List<int> bytes) async {
    if (!writeResult) return false;
    written = bytes;
    return true;
  }

  @override
  Future<void> disconnect() async {}
}

class _StubReceiptOutput extends ReceiptOutputService {
  ReceiptCopy? lastCopy;

  @override
  Future<Uint8List> buildEscPos(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    lastCopy = copy;
    return Uint8List.fromList([0x1B, 0x40, 0x0A]);
  }
}

PosTransaction _sale() => PosTransaction(
  id: 'sale-1',
  items: const [],
  subtotal: 20000,
  tax: 0,
  discount: 0,
  total: 20000,
  paymentMethod: PaymentMethod.cash,
  transactionDate: DateTime(2026, 12, 15, 9),
);

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('id'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Builder(builder: (_) => child)),
);

void main() {
  late _FakeTransport transport;
  late _StubReceiptOutput receiptOutput;
  late BluetoothPrinterService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    transport = _FakeTransport();
    receiptOutput = _StubReceiptOutput();
    service = BluetoothPrinterService(
      transport: transport,
      receiptOutput: receiptOutput,
    );
  });

  testWidgets('lists paired printers and prints the chosen one', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showDialog<bool>(
                context: context,
                builder: (_) => BluetoothPrinterDialog(
                  transaction: _sale(),
                  service: service,
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Printer Bluetooth'), findsOneWidget);
    expect(find.text('Printer Kasir'), findsOneWidget);

    // Pilih printer kedua, lalu cetak.
    await tester.tap(find.text('Printer Cadangan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bluetooth-print-confirm')));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(transport.written, [0x1B, 0x40, 0x0A]);
    expect((await service.savedPrinter())!.macAddress, 'AA:BB:CC:DD:EE:02');
  });

  testWidgets('prints the barista copy selected for the dialog', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () {
              showDialog<bool>(
                context: context,
                builder: (_) => BluetoothPrinterDialog(
                  transaction: _sale(),
                  copy: ReceiptCopy.barista,
                  service: service,
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bluetooth-print-confirm')));
    await tester.pumpAndSettle();

    expect(receiptOutput.lastCopy, ReceiptCopy.barista);
    expect(transport.written, isNotNull);
  });

  testWidgets('shows a clear message when bluetooth is off', (tester) async {
    transport.enabled = false;

    await tester.pumpWidget(
      _wrap(BluetoothPrinterDialog(transaction: _sale(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Bluetooth mati. Nyalakan Bluetooth, lalu coba lagi.'),
      findsOneWidget,
    );
  });

  testWidgets('shows an empty state when no printer is paired', (tester) async {
    transport.devices = const [];

    await tester.pumpWidget(
      _wrap(BluetoothPrinterDialog(transaction: _sale(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Belum ada printer'), findsOneWidget);
  });
}
