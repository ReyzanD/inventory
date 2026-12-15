import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/bluetooth_printer_service.dart';
import 'package:inventory/services/linux_bluetooth_printer_transport.dart';

class _FakeRunner implements LinuxProcessRunner {
  final List<String> commands = [];
  List<int>? lastStdin;
  String? sentTo;
  bool powered = true;
  bool connectOk = true;
  bool sendOk = true;
  String iconFor(String mac) => mac == '06:09:81:DF:A3:9D'
      ? '\tIcon: printer'
      : '\tIcon: audio-headset';

  @override
  Future<LinuxProcessResult> run(
    String executable,
    List<String> arguments, {
    List<int>? stdinBytes,
  }) async {
    commands.add('$executable ${arguments.join(' ')}');
    if (executable == 'bluetoothctl') {
      if (arguments.first == 'show') {
        return LinuxProcessResult(
          exitCode: 0,
          stdout: powered ? '\tPowered: yes\n' : '\tPowered: no\n',
        );
      }
      if (arguments.first == 'devices') {
        return const LinuxProcessResult(
          exitCode: 0,
          stdout:
              'Device 06:09:81:DF:A3:9D RPP02N\n'
              'Device AA:BB:CC:DD:EE:02 Headset Kantor\n',
        );
      }
      if (arguments.first == 'info') {
        return LinuxProcessResult(
          exitCode: 0,
          stdout: 'Device ${arguments[1]}\n${iconFor(arguments[1])}\n',
        );
      }
      return const LinuxProcessResult(exitCode: 0, stdout: '');
    }
    if (executable == 'python3') {
      if (stdinBytes == null) {
        return LinuxProcessResult(exitCode: connectOk ? 0 : 2, stdout: '');
      }
      lastStdin = stdinBytes;
      sentTo = arguments[2];
      return LinuxProcessResult(exitCode: sendOk ? 0 : 3, stdout: '');
    }
    return const LinuxProcessResult(exitCode: 127, stdout: '');
  }
}

void main() {
  late _FakeRunner runner;
  late LinuxBluetoothPrinterTransport transport;

  setUp(() {
    runner = _FakeRunner();
    transport = LinuxBluetoothPrinterTransport(runner: runner);
  });

  test('lists only paired devices that BlueZ marks as a printer', () async {
    final devices = await transport.pairedDevices();

    expect(devices, hasLength(1));
    expect(devices.single.name, 'RPP02N');
    expect(devices.single.macAddress, '06:09:81:DF:A3:9D');
    expect(await transport.isPermissionGranted(), isTrue);
    expect(await transport.isEnabled(), isTrue);
  });

  test('reports bluetooth off when the adapter is not powered', () async {
    runner.powered = false;
    expect(await transport.isEnabled(), isFalse);
  });

  test('connects to the printer and sends the receipt bytes', () async {
    expect(await transport.connect('06:09:81:DF:A3:9D'), isTrue);
    expect(runner.commands.any((c) => c.contains('python3')), isTrue);

    expect(await transport.write([0x1B, 0x40, 0x0A]), isTrue);
    expect(runner.sentTo, '06:09:81:DF:A3:9D');
    expect(runner.lastStdin, [0x1B, 0x40, 0x0A]);

    await transport.disconnect();
    expect(runner.commands.last, 'bluetoothctl disconnect 06:09:81:DF:A3:9D');
  });

  test('does not send bytes before a printer is connected', () async {
    expect(await transport.write([1, 2, 3]), isFalse);
    expect(runner.commands, isEmpty);
  });

  test('reports a failed connection and a failed send', () async {
    runner.connectOk = false;
    expect(await transport.connect('06:09:81:DF:A3:9D'), isFalse);
    expect(await transport.write([1, 2, 3]), isFalse);

    runner.connectOk = true;
    runner.sendOk = false;
    expect(await transport.connect('06:09:81:DF:A3:9D'), isTrue);
    expect(await transport.write([1, 2, 3]), isFalse);
  });

  test('the service uses the Linux transport on Linux', () {
    expect(
      defaultBluetoothPrinterTransport(),
      isA<LinuxBluetoothPrinterTransport>(),
    );
  });
}
