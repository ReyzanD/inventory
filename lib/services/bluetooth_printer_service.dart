import 'dart:io';
import 'dart:typed_data';

import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pos_transaction.dart';
import '../models/receipt.dart';
import 'linux_bluetooth_printer_transport.dart';
import 'receipt_output_service.dart';
import 'windows_bluetooth_printer_transport.dart';

/// Printer yang sudah dipasangkan di pengaturan Bluetooth HP.
class PrinterDevice {
  final String name;
  final String macAddress;

  const PrinterDevice({required this.name, required this.macAddress});

  bool get isValid => macAddress.isNotEmpty;

  /// Nama yang biasanya dipakai printer thermal. Plugin Bluetooth tidak
  /// memberi jenis perangkat, jadi daftar perangkat yang dipasangkan disaring
  /// lewat nama agar ponsel dan headset tidak ikut tampil.
  static const List<String> printerNameHints = [
    'print',
    'printer',
    'pos',
    'thermal',
    'struk',
    'receipt',
    'kasir',
    'epson',
    'bixolon',
    'zebra',
    'rongta',
    'xprinter',
    'gprinter',
    'goojprt',
    'hprt',
    '58',
    '80',
  ];

  bool get looksLikePrinter {
    final lower = name.toLowerCase();
    return printerNameHints.any(lower.contains);
  }
}

/// Kegagalan cetak yang bisa dijelaskan ke pengguna.
class PrinterException implements Exception {
  /// Salah satu dari: permission, bluetoothOff, noDevice, noSavedPrinter,
  /// connectFailed, printEmpty, printFailed.
  final String code;

  const PrinterException(this.code);

  @override
  String toString() => 'PrinterException($code)';
}

/// Lapisan tipis di atas plugin Bluetooth, supaya logika bisa diuji tanpa
/// printer sungguhan.
abstract class BluetoothPrinterTransport {
  Future<bool> isPermissionGranted();
  Future<bool> isEnabled();
  Future<List<PrinterDevice>> pairedDevices();
  Future<bool> isConnected();
  Future<bool> connect(String macAddress);
  Future<bool> write(List<int> bytes);
  Future<void> disconnect();
}

/// Implementasi nyata memakai `print_bluetooth_thermal`.
///
/// Plugin ini tidak meminta izin lokasi. Di Android 12 ke atas plugin meminta
/// izin BLUETOOTH_CONNECT sendiri saat dibutuhkan.
class SystemBluetoothPrinterTransport implements BluetoothPrinterTransport {
  const SystemBluetoothPrinterTransport();

  @override
  Future<bool> isPermissionGranted() =>
      PrintBluetoothThermal.isPermissionBluetoothGranted;

  @override
  Future<bool> isEnabled() => PrintBluetoothThermal.bluetoothEnabled;

  @override
  Future<List<PrinterDevice>> pairedDevices() async {
    final list = await PrintBluetoothThermal.pairedBluetooths;
    return list
        .where((info) => info.macAdress.isNotEmpty)
        .map(
          (info) => PrinterDevice(
            name: info.name.isEmpty ? info.macAdress : info.name,
            macAddress: info.macAdress,
          ),
        )
        .toList();
  }

  @override
  Future<bool> isConnected() => PrintBluetoothThermal.connectionStatus;

  @override
  Future<bool> connect(String macAddress) =>
      PrintBluetoothThermal.connect(macPrinterAddress: macAddress);

  @override
  Future<bool> write(List<int> bytes) =>
      // Plugin Android membaca argumen sebagai List<Int>. Uint8List dikirim
      // sebagai byte[] dan ditolak (hasilnya false), jadi salin ke List biasa.
      PrintBluetoothThermal.writeBytes(List<int>.from(bytes));

  @override
  Future<void> disconnect() => PrintBluetoothThermal.disconnect;
}

/// Transport bawaan sesuai sistem operasi.
///
/// Di Linux desktop dipakai BlueZ lewat `bluetoothctl` dan soket RFCOMM.
/// Di Windows dipakai virtual COM port Bluetooth klasik (SPP), karena plugin
/// `print_bluetooth_thermal` hanya memindai BLE dan tidak menemukan printer
/// thermal klasik. Di Android, iOS, dan macOS dipakai plugin tersebut.
BluetoothPrinterTransport defaultBluetoothPrinterTransport({
  bool? isLinux,
  bool? isWindows,
}) {
  if (isLinux ?? Platform.isLinux) return LinuxBluetoothPrinterTransport();
  if (isWindows ?? Platform.isWindows) {
    return WindowsBluetoothPrinterTransport();
  }
  return const SystemBluetoothPrinterTransport();
}

/// Mencetak struk ESC/POS ke printer thermal Bluetooth.
///
/// Printer terakhir disimpan di SharedPreferences, jadi kasir tidak perlu
/// memilih ulang setiap kali. Kegagalan tidak pernah mengubah penjualan.
class BluetoothPrinterService {
  static const String _macKey = 'bluetooth_printer_mac';
  static const String _nameKey = 'bluetooth_printer_name';

  final BluetoothPrinterTransport transport;
  final ReceiptOutputService _receipts;

  BluetoothPrinterService({
    BluetoothPrinterTransport? transport,
    ReceiptOutputService? receiptOutput,
  }) : transport = transport ?? defaultBluetoothPrinterTransport(),
       _receipts = receiptOutput ?? ReceiptOutputService();

  /// Printer yang terakhir dipakai, bila masih tersimpan.
  Future<PrinterDevice?> savedPrinter() async {
    final prefs = await SharedPreferences.getInstance();
    final mac = prefs.getString(_macKey);
    if (mac == null || mac.isEmpty) return null;
    return PrinterDevice(
      name: prefs.getString(_nameKey) ?? mac,
      macAddress: mac,
    );
  }

  Future<void> rememberPrinter(PrinterDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_macKey, device.macAddress);
    await prefs.setString(_nameKey, device.name);
  }

  Future<void> forgetPrinter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_macKey);
    await prefs.remove(_nameKey);
  }

  /// Printer yang sudah dipasangkan di HP, printer tersimpan lebih dulu.
  Future<List<PrinterDevice>> availablePrinters() async {
    if (!await transport.isPermissionGranted()) {
      throw const PrinterException('permission');
    }
    if (!await transport.isEnabled()) {
      throw const PrinterException('bluetoothOff');
    }
    final devices = await transport.pairedDevices();
    final saved = await savedPrinter();
    // Hanya printer yang tampil. Printer tersimpan selalu ikut walau namanya
    // tidak cocok, supaya pilihan kasir tidak hilang.
    final printers = devices
        .where(
          (device) =>
              device.looksLikePrinter ||
              (saved != null && device.macAddress == saved.macAddress),
        )
        .toList();
    if (saved == null) return printers;
    final rest = printers
        .where((device) => device.macAddress != saved.macAddress)
        .toList();
    return [saved, ...rest];
  }

  /// Cetak byte struk. Memakai printer tersimpan bila [device] kosong.
  Future<void> printTransaction(
    PosTransaction transaction, {
    PrinterDevice? device,
    ReceiptCopy copy = ReceiptCopy.customer,
  }) async {
    final printer = device ?? await savedPrinter();
    if (printer == null || !printer.isValid) {
      throw const PrinterException('noSavedPrinter');
    }

    final bytes = await _receipts.buildEscPos(transaction, copy: copy);
    await printBytes(bytes, printer: printer);
  }

  /// Kirim byte apa adanya. Dipisah supaya bisa dipakai struk uji.
  Future<void> printBytes(
    Uint8List bytes, {
    required PrinterDevice printer,
  }) async {
    if (bytes.isEmpty) throw const PrinterException('printEmpty');
    if (!await transport.isPermissionGranted()) {
      throw const PrinterException('permission');
    }
    if (!await transport.isEnabled()) {
      throw const PrinterException('bluetoothOff');
    }

    var connected = await transport.isConnected();
    if (!connected) {
      connected = await transport.connect(printer.macAddress);
    }
    if (!connected) throw const PrinterException('connectFailed');

    final ok = await transport.write(bytes);
    if (!ok) throw const PrinterException('printFailed');
    await rememberPrinter(printer);
  }
}
