import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/receipt.dart';
import 'package:inventory/services/bluetooth_printer_service.dart';
import 'package:inventory/services/receipt_output_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTransport implements BluetoothPrinterTransport {
  bool permissionGranted = true;
  bool enabled = true;
  bool connected = false;
  bool connectResult = true;
  bool writeResult = true;
  List<int>? written;
  String? connectedTo;
  int connectCalls = 0;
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
    connectCalls++;
    connectedTo = macAddress;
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
  Future<void> disconnect() async {
    connected = false;
  }
}

class _StubReceiptOutput extends ReceiptOutputService {
  ReceiptCopy? lastCopy;

  @override
  Future<Uint8List> buildEscPos(
    PosTransaction transaction, {
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    lastCopy = copy;
    return Uint8List.fromList([0x1B, 0x40, 0x41, 0x0A]);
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  test('prints to the saved printer without asking again', () async {
    await service.rememberPrinter(
      const PrinterDevice(
        name: 'Printer Kasir',
        macAddress: 'AA:BB:CC:DD:EE:01',
      ),
    );
    transport.connected = true;

    await service.printTransaction(_sale());

    expect(transport.written, [0x1B, 0x40, 0x41, 0x0A]);
    expect(transport.connectCalls, 0);
    expect((await service.savedPrinter())!.macAddress, 'AA:BB:CC:DD:EE:01');
  });

  test('prints the requested receipt copy', () async {
    await service.printTransaction(
      _sale(),
      device: const PrinterDevice(name: 'Kasir', macAddress: 'MAC-1'),
      copy: ReceiptCopy.barista,
    );

    expect(receiptOutput.lastCopy, ReceiptCopy.barista);
    expect(transport.written, isNotNull);
  });

  test('connects first when the printer is not connected yet', () async {
    transport.connected = false;

    await service.printTransaction(
      _sale(),
      device: const PrinterDevice(name: 'Kasir', macAddress: 'MAC-1'),
    );

    expect(transport.connectCalls, 1);
    expect(transport.connectedTo, 'MAC-1');
    expect(transport.written, isNotNull);
    // Printer yang dipakai ikut disimpan untuk cetak berikutnya.
    expect((await service.savedPrinter())!.macAddress, 'MAC-1');
  });

  test('fails clearly when no printer is chosen or saved', () async {
    await expectLater(
      service.printTransaction(_sale()),
      throwsA(
        isA<PrinterException>().having((e) => e.code, 'code', 'noSavedPrinter'),
      ),
    );
    expect(transport.written, isNull);
  });

  test('reports bluetooth off, connect failure and write failure', () async {
    const printer = PrinterDevice(name: 'Kasir', macAddress: 'MAC-1');
    final bytes = Uint8List.fromList([1, 2, 3]);

    transport.enabled = false;
    await expectLater(
      service.printBytes(bytes, printer: printer),
      throwsA(
        isA<PrinterException>().having((e) => e.code, 'code', 'bluetoothOff'),
      ),
    );

    transport.enabled = true;
    transport.connectResult = false;
    await expectLater(
      service.printBytes(bytes, printer: printer),
      throwsA(
        isA<PrinterException>().having((e) => e.code, 'code', 'connectFailed'),
      ),
    );

    transport.connectResult = true;
    transport.writeResult = false;
    await expectLater(
      service.printBytes(bytes, printer: printer),
      throwsA(
        isA<PrinterException>().having((e) => e.code, 'code', 'printFailed'),
      ),
    );
  });

  test('reports a missing permission instead of a printer list', () async {
    transport.permissionGranted = false;
    await expectLater(
      service.availablePrinters(),
      throwsA(
        isA<PrinterException>().having((e) => e.code, 'code', 'permission'),
      ),
    );
  });

  test('sends bytes to the plugin as a plain list, not Uint8List', () async {
    // Plugin Android membaca argumen writebytes sebagai List<Int>. Bytes dari
    // Uint8List tiba di Kotlin sebagai byte[] lalu ditolak (hasilnya false).
    const channel = MethodChannel('groons.web.app/print');
    Object? received;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'writebytes') {
            received = call.arguments;
            return true;
          }
          return false;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    const transport = SystemBluetoothPrinterTransport();
    final ok = await transport.write(Uint8List.fromList([0x1B, 0x40, 0x0A]));

    expect(ok, isTrue);
    expect(received, [0x1B, 0x40, 0x0A]);
    expect(received, isNot(isA<Uint8List>()));
  });

  test('lists the saved printer first and can forget it', () async {
    await service.rememberPrinter(
      const PrinterDevice(name: 'Cadangan', macAddress: 'AA:BB:CC:DD:EE:02'),
    );

    final printers = await service.availablePrinters();
    expect(printers.first.macAddress, 'AA:BB:CC:DD:EE:02');
    expect(printers, hasLength(2));

    await service.forgetPrinter();
    expect(await service.savedPrinter(), isNull);
  });
}
