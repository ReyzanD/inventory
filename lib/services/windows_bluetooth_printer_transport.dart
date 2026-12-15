import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import 'bluetooth_printer_service.dart';

/// Akses tingkat sistem yang dibutuhkan printer Bluetooth klasik di Windows.
///
/// Dipisah supaya alur daftar port, koneksi, dan pengiriman byte bisa diuji
/// di Linux tanpa memanggil Win32 asli.
abstract class WindowsBluetoothPrinterBackend {
  /// Isi registry `HKLM\HARDWARE\DEVICEMAP\SERIALCOMM`:
  /// nama perangkat (misal `\Device\BthModem0`) -> nama port (`COM5`).
  Map<String, String> readSerialCommPorts();

  /// Buka port serial, siapkan 9600 8N1 tanpa flow control.
  bool openPort(String portName);

  /// Tulis seluruh byte ke port yang sedang terbuka.
  bool writePort(List<int> bytes);

  /// Tunggu data terkirim keluar dari buffer driver.
  bool flushPort();

  /// Tutup port yang sedang terbuka, aman dipanggil berulang.
  void closePort();
}

/// Implementasi Win32 memakai virtual COM port Bluetooth SPP.
///
/// Printer RPP02N dan printer thermal Bluetooth klasik lain dipasangkan lewat
/// Bluetooth Settings Windows sebagai "Standard Serial over Bluetooth link"
/// (`\Device\BthModem*`), bukan BLE. Plugin Android tidak bisa menemukannya,
/// jadi byte ESC/POS dikirim langsung ke port COM tersebut.
class Win32WindowsBluetoothPrinterBackend
    implements WindowsBluetoothPrinterBackend {
  static const String _serialCommKey = r'HARDWARE\DEVICEMAP\SERIALCOMM';
  static const int _baudRate = 9600;
  static const int _writeTimeoutMs = 5000;

  HANDLE? _handle;

  @override
  Map<String, String> readSerialCommPorts() {
    try {
      return using((arena) {
        final keyResult = arena.allocate<Pointer>(sizeOf<Pointer>());
        final openResult = RegOpenKeyEx(
          HKEY_LOCAL_MACHINE,
          arena.pcwstr(_serialCommKey),
          0,
          KEY_READ,
          keyResult,
        );
        if (!openResult.isOk) return <String, String>{};

        final key = HKEY(keyResult.value);
        try {
          final ports = <String, String>{};
          final nameBuffer = arena.allocate<Uint16>(512 * sizeOf<Uint16>());
          final nameLength = arena.allocate<Uint32>(sizeOf<Uint32>());
          final valueType = arena.allocate<Uint32>(sizeOf<Uint32>());
          final dataBuffer = arena.allocate<Uint8>(1024 * sizeOf<Uint8>());
          final dataLength = arena.allocate<Uint32>(sizeOf<Uint32>());

          for (var index = 0; ; index++) {
            nameLength.value = 512;
            dataLength.value = 1024;
            nameBuffer[0] = 0;
            dataBuffer[0] = 0;

            final result = RegEnumValue(
              key,
              index,
              PWSTR(nameBuffer.cast<Utf16>()),
              nameLength,
              valueType,
              dataBuffer,
              dataLength,
            );
            if (result == ERROR_NO_MORE_ITEMS) break;
            if (result == ERROR_MORE_DATA) continue;
            if (!result.isOk) break;
            if (valueType.value != REG_SZ) continue;

            final deviceName = _readUtf16(nameBuffer, nameLength.value);
            final portName = _readUtf16(
              dataBuffer.cast<Uint16>(),
              dataLength.value ~/ 2,
            );
            if (deviceName.isNotEmpty && portName.isNotEmpty) {
              ports[deviceName] = portName;
            }
          }
          return ports;
        } finally {
          RegCloseKey(key);
        }
      });
    } catch (_) {
      return <String, String>{};
    }
  }

  static String _readUtf16(Pointer<Uint16> buffer, int maxUnits) {
    final units = buffer.asTypedList(maxUnits);
    var length = 0;
    while (length < units.length && units[length] != 0) {
      length++;
    }
    return String.fromCharCodes(units.sublist(0, length));
  }

  @override
  bool openPort(String portName) {
    closePort();
    final trimmed = portName.trim();
    if (trimmed.isEmpty) return false;
    final devicePath = trimmed.startsWith(r'\\.\')
        ? trimmed
        : '\\\\.\\$trimmed';

    try {
      return using((arena) {
        final created = CreateFile(
          arena.pcwstr(devicePath),
          GENERIC_READ | GENERIC_WRITE,
          FILE_SHARE_NONE,
          null,
          OPEN_EXISTING,
          FILE_FLAGS_AND_ATTRIBUTES(0),
          null,
        );
        final handle = created.value;
        if (!created.value.isValid) return false;
        if (!_configure(handle, arena)) {
          CloseHandle(handle);
          return false;
        }
        _handle = handle;
        return true;
      });
    } catch (_) {
      _handle = null;
      return false;
    }
  }

  bool _configure(HANDLE handle, Arena arena) {
    final dcb = arena.allocate<DCB>(sizeOf<DCB>());
    if (!GetCommState(handle, dcb).value) return false;

    final state = dcb.ref;
    state
      ..DCBlength = sizeOf<DCB>()
      ..BaudRate = _baudRate
      ..ByteSize = 8
      ..Parity = NOPARITY
      ..StopBits = ONESTOPBIT
      ..fBinary = 1
      ..fParity = 0
      ..fOutxCtsFlow = 0
      ..fOutxDsrFlow = 0
      ..fDtrControl = 1
      ..fDsrSensitivity = 0
      ..fTXContinueOnXoff = 0
      ..fOutX = 0
      ..fInX = 0
      ..fErrorChar = 0
      ..fNull = 0
      ..fRtsControl = 1
      ..fAbortOnError = 0;
    if (!SetCommState(handle, dcb).value) return false;

    final timeouts = arena.allocate<COMMTIMEOUTS>(sizeOf<COMMTIMEOUTS>());
    timeouts.ref
      ..ReadIntervalTimeout = 0
      ..ReadTotalTimeoutMultiplier = 0
      ..ReadTotalTimeoutConstant = 0
      ..WriteTotalTimeoutMultiplier = 0
      ..WriteTotalTimeoutConstant = _writeTimeoutMs;
    return SetCommTimeouts(handle, timeouts).value;
  }

  @override
  bool writePort(List<int> bytes) {
    final handle = _handle;
    if (handle == null || bytes.isEmpty) return false;
    try {
      return using((arena) {
        final buffer = arena.allocate<Uint8>(bytes.length);
        buffer.asTypedList(bytes.length).setAll(0, bytes);
        final written = arena.allocate<Uint32>(sizeOf<Uint32>());

        var offset = 0;
        while (offset < bytes.length) {
          final remaining = bytes.length - offset;
          final result = WriteFile(
            handle,
            buffer + offset,
            remaining,
            written,
            null,
          );
          if (!result.value) return false;
          final count = written.value;
          if (count <= 0) return false;
          offset += count;
        }
        return true;
      });
    } catch (_) {
      return false;
    }
  }

  @override
  bool flushPort() {
    final handle = _handle;
    if (handle == null) return false;
    try {
      return FlushFileBuffers(handle).value;
    } catch (_) {
      return false;
    }
  }

  @override
  void closePort() {
    final handle = _handle;
    _handle = null;
    if (handle == null) return;
    try {
      CloseHandle(handle);
    } catch (_) {
      // Port mungkin sudah dilepas driver Bluetooth.
    }
  }
}

/// Printer Bluetooth klasik di Windows lewat virtual COM port.
class WindowsBluetoothPrinterTransport implements BluetoothPrinterTransport {
  final WindowsBluetoothPrinterBackend backend;

  String? _connectedPort;

  WindowsBluetoothPrinterTransport({WindowsBluetoothPrinterBackend? backend})
    : backend = backend ?? Win32WindowsBluetoothPrinterBackend();

  // Izin runtime hanya ada di Android/iOS. Di Windows bila tidak ada port
  // yang cocok, dialog menampilkan daftar kosong.
  @override
  Future<bool> isPermissionGranted() async => true;

  @override
  Future<bool> isEnabled() async => true;

  @override
  Future<List<PrinterDevice>> pairedDevices() async {
    final Map<String, String> values;
    try {
      values = backend.readSerialCommPorts();
    } catch (_) {
      return const [];
    }

    final ports = <String>{};
    for (final entry in values.entries) {
      if (!entry.key.toLowerCase().contains(r'\device\bthmodem')) continue;
      final port = entry.value.trim().toUpperCase();
      if (port.isNotEmpty) ports.add(port);
    }
    final sorted = ports.toList()..sort(_comparePortNames);
    return sorted
        .map((port) => PrinterDevice(name: 'Bluetooth $port', macAddress: port))
        .toList();
  }

  static int _comparePortNames(String a, String b) {
    int? number(String value) {
      final match = RegExp(
        r'^COM(\d+)$',
        caseSensitive: false,
      ).firstMatch(value);
      return match == null ? null : int.tryParse(match.group(1)!);
    }

    final left = number(a);
    final right = number(b);
    if (left != null && right != null) return left.compareTo(right);
    if (left != null) return -1;
    if (right != null) return 1;
    return a.compareTo(b);
  }

  @override
  Future<bool> isConnected() async => _connectedPort != null;

  @override
  Future<bool> connect(String macAddress) async {
    final port = macAddress.trim().toUpperCase();
    if (port.isEmpty) return false;
    if (_connectedPort != null) await disconnect();
    try {
      final ok = backend.openPort(port);
      _connectedPort = ok ? port : null;
      return ok;
    } catch (_) {
      _connectedPort = null;
      return false;
    }
  }

  @override
  Future<bool> write(List<int> bytes) async {
    if (_connectedPort == null) return false;
    var ok = false;
    try {
      ok = backend.writePort(bytes);
      if (ok) ok = backend.flushPort();
    } catch (_) {
      ok = false;
    }
    try {
      backend.closePort();
    } catch (_) {
      // Abaikan kegagalan menutup port.
    }
    _connectedPort = null;
    return ok;
  }

  @override
  Future<void> disconnect() async {
    if (_connectedPort == null) return;
    _connectedPort = null;
    try {
      backend.closePort();
    } catch (_) {
      // Abaikan kegagalan menutup port.
    }
  }
}
