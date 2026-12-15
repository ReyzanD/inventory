import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'bluetooth_printer_service.dart';

/// Hasil satu perintah sistem di Linux.
class LinuxProcessResult {
  final int exitCode;
  final String stdout;

  const LinuxProcessResult({required this.exitCode, required this.stdout});
}

/// Menjalankan perintah sistem. Dipisah supaya bisa diganti saat test.
abstract class LinuxProcessRunner {
  Future<LinuxProcessResult> run(
    String executable,
    List<String> arguments, {
    List<int>? stdinBytes,
  });
}

/// Menjalankan perintah lewat `Process`. Bila perintah tidak ada, exit code
/// 127 dikembalikan dan tidak ada pengecualian.
class SystemLinuxProcessRunner implements LinuxProcessRunner {
  const SystemLinuxProcessRunner();

  @override
  Future<LinuxProcessResult> run(
    String executable,
    List<String> arguments, {
    List<int>? stdinBytes,
  }) async {
    final Process process;
    try {
      process = await Process.start(executable, arguments);
    } on ProcessException {
      return const LinuxProcessResult(exitCode: 127, stdout: '');
    }

    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    try {
      if (stdinBytes != null) process.stdin.add(stdinBytes);
      await process.stdin.close();
    } catch (_) {
      // Program sudah selesai sebelum stdin ditutup; abaikan.
    }

    int code;
    try {
      code = await process.exitCode.timeout(const Duration(seconds: 20));
    } on TimeoutException {
      process.kill();
      code = -1;
    }
    final stdout = await stdoutFuture;
    await stderrFuture;
    return LinuxProcessResult(exitCode: code, stdout: stdout);
  }
}

/// Printer Bluetooth di Linux desktop.
///
/// Daftar printer diambil dari BlueZ lewat `bluetoothctl`. Data struk dikirim
/// lewat soket RFCOMM dengan bantuan `python3`, karena Dart tidak punya soket
/// Bluetooth sendiri. Keduanya tersedia di Fedora dan Ubuntu desktop standar.
class LinuxBluetoothPrinterTransport implements BluetoothPrinterTransport {
  /// Kanal RFCOMM yang dipakai hampir semua printer thermal 58/80 mm.
  static const int rfcommChannel = 1;

  final LinuxProcessRunner runner;

  /// Printer yang terakhir dihubungkan; dipakai saat menulis data.
  String? _currentMac;

  LinuxBluetoothPrinterTransport({LinuxProcessRunner? runner})
    : runner = runner ?? const SystemLinuxProcessRunner();

  Future<String> _bluetoothctl(List<String> args) async {
    try {
      final result = await runner.run('bluetoothctl', args);
      return result.exitCode == 0 ? result.stdout : '';
    } catch (_) {
      return '';
    }
  }

  // Linux tidak punya izin runtime seperti Android. Bila BlueZ tidak bisa
  // dihubungi, `isEnabled` mengembalikan false dan pengguna melihat pesan
  // "Bluetooth mati".
  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<bool> isEnabled() async {
    final out = await _bluetoothctl(['show']);
    return out.contains('Powered: yes');
  }

  @override
  Future<List<PrinterDevice>> pairedDevices() async {
    final out = await _bluetoothctl(['devices', 'Paired']);
    final devices = <PrinterDevice>[];
    for (final line in const LineSplitter().convert(out)) {
      final parts = line.split(' ');
      if (parts.length < 2 || parts[0] != 'Device') continue;
      final mac = parts[1].toUpperCase();
      if (!mac.contains(':')) continue;
      final name = parts.skip(2).join(' ').trim();
      // Hanya perangkat yang ditandai sebagai printer oleh BlueZ.
      final info = await _bluetoothctl(['info', mac]);
      if (!info.contains('Icon: printer')) continue;
      devices.add(
        PrinterDevice(name: name.isEmpty ? mac : name, macAddress: mac),
      );
    }
    return devices;
  }

  @override
  Future<bool> isConnected() async {
    final mac = _currentMac;
    if (mac == null) return false;
    final info = await _bluetoothctl(['info', mac]);
    return info.contains('Connected: yes');
  }

  @override
  Future<bool> connect(String macAddress) async {
    final result = await runner.run(
      'python3',
      ['-c', _probeScript, macAddress, '$rfcommChannel'],
    );
    final ok = result.exitCode == 0;
    _currentMac = ok ? macAddress.toUpperCase() : null;
    return ok;
  }

  @override
  Future<bool> write(List<int> bytes) async {
    final mac = _currentMac;
    if (mac == null) return false;
    final result = await runner.run(
      'python3',
      ['-c', _sendScript, mac, '$rfcommChannel'],
      stdinBytes: bytes,
    );
    return result.exitCode == 0;
  }

  @override
  Future<void> disconnect() async {
    final mac = _currentMac;
    _currentMac = null;
    if (mac == null) return;
    await _bluetoothctl(['disconnect', mac]);
  }

  static const String _probeScript = r'''
import socket, sys
s = socket.socket(socket.AF_BLUETOOTH, socket.SOCK_STREAM, socket.BTPROTO_RFCOMM)
s.settimeout(10)
try:
    s.connect((sys.argv[1], int(sys.argv[2])))
    s.close()
except Exception as e:
    sys.stderr.write(str(e))
    sys.exit(2)
''';

  static const String _sendScript = r'''
import socket, sys, time
data = sys.stdin.buffer.read()
s = socket.socket(socket.AF_BLUETOOTH, socket.SOCK_STREAM, socket.BTPROTO_RFCOMM)
s.settimeout(10)
try:
    s.connect((sys.argv[1], int(sys.argv[2])))
except Exception as e:
    sys.stderr.write('connect: ' + str(e))
    sys.exit(2)
try:
    s.sendall(data)
    time.sleep(1.0)
    s.close()
except Exception as e:
    sys.stderr.write('send: ' + str(e))
    sys.exit(3)
''';
}
