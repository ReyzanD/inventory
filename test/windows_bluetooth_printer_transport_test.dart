import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/bluetooth_printer_service.dart';
import 'package:inventory/services/linux_bluetooth_printer_transport.dart';
import 'package:inventory/services/windows_bluetooth_printer_transport.dart';

class _FakeWindowsBackend implements WindowsBluetoothPrinterBackend {
  Map<String, String> serialComm = {
    r'\Device\Serial0': 'COM1',
    r'\Device\BthModem1': 'COM10',
    r'\Device\BthModem0': 'COM5',
    r'\device\bthmodem2': 'COM4',
  };
  bool openResult = true;
  bool writeResult = true;
  bool flushResult = true;
  final List<String> calls = [];
  List<int>? written;

  @override
  Map<String, String> readSerialCommPorts() {
    calls.add('read');
    return serialComm;
  }

  @override
  bool openPort(String portName) {
    calls.add('open:$portName');
    return openResult;
  }

  @override
  bool writePort(List<int> bytes) {
    calls.add('write');
    if (!writeResult) return false;
    written = List<int>.from(bytes);
    return true;
  }

  @override
  bool flushPort() {
    calls.add('flush');
    return flushResult;
  }

  @override
  void closePort() {
    calls.add('close');
  }
}

void main() {
  late _FakeWindowsBackend backend;
  late WindowsBluetoothPrinterTransport transport;

  setUp(() {
    backend = _FakeWindowsBackend();
    transport = WindowsBluetoothPrinterTransport(backend: backend);
  });

  test('lists classic Bluetooth serial ports sorted numerically', () async {
    final devices = await transport.pairedDevices();

    expect(devices.map((d) => d.macAddress).toList(), [
      'COM4',
      'COM5',
      'COM10',
    ]);
    expect(devices.first.name, 'Bluetooth COM4');
    expect(await transport.isPermissionGranted(), isTrue);
    expect(await transport.isEnabled(), isTrue);
  });

  test(
    'returns no printers when only non-Bluetooth serial ports exist',
    () async {
      backend.serialComm = {r'\Device\Serial0': 'COM1'};
      expect(await transport.pairedDevices(), isEmpty);
    },
  );

  test('connects, writes, flushes, and releases the COM port', () async {
    expect(await transport.connect('COM5'), isTrue);
    expect(await transport.isConnected(), isTrue);

    expect(await transport.write([0x1B, 0x40, 0x0A]), isTrue);
    expect(backend.written, [0x1B, 0x40, 0x0A]);
    expect(await transport.isConnected(), isFalse);
    expect(backend.calls, ['open:COM5', 'write', 'flush', 'close']);
  });

  test('does not write before a printer is connected', () async {
    expect(await transport.write([1, 2, 3]), isFalse);
    expect(backend.calls, isEmpty);
  });

  test(
    'reports open, write, and flush failures and releases the port',
    () async {
      expect(await transport.isPermissionGranted(), isTrue);

      backend.openResult = false;
      expect(await transport.connect('COM5'), isFalse);
      expect(await transport.isConnected(), isFalse);

      backend.openResult = true;
      expect(await transport.connect('COM5'), isTrue);
      backend.writeResult = false;
      expect(await transport.write([1, 2, 3]), isFalse);
      expect(await transport.isConnected(), isFalse);
      expect(backend.calls.last, 'close');

      backend.writeResult = true;
      backend.flushResult = false;
      expect(await transport.connect('COM5'), isTrue);
      expect(await transport.write([1, 2, 3]), isFalse);
      expect(await transport.isConnected(), isFalse);
      expect(backend.calls.last, 'close');
    },
  );

  test('replaces an existing connection and disconnects cleanly', () async {
    expect(await transport.connect('COM5'), isTrue);
    expect(await transport.connect('COM10'), isTrue);
    expect(backend.calls, ['open:COM5', 'close', 'open:COM10']);

    await transport.disconnect();
    expect(await transport.isConnected(), isFalse);
    expect(backend.calls.last, 'close');

    final before = backend.calls.length;
    await transport.disconnect();
    expect(backend.calls.length, before);
  });

  test('uses the Windows transport only on Windows', () {
    expect(
      defaultBluetoothPrinterTransport(isLinux: false, isWindows: true),
      isA<WindowsBluetoothPrinterTransport>(),
    );
    expect(
      defaultBluetoothPrinterTransport(isLinux: true, isWindows: false),
      isA<LinuxBluetoothPrinterTransport>(),
    );
  });
}
