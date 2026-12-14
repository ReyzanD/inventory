import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/bluetooth_printer_service.dart';

/// Menampilkan printer Bluetooth yang tersimpan, dengan pilihan melupakannya.
///
/// Pemilihan printer terjadi saat kasir menekan **Cetak Bluetooth** pada struk,
/// jadi layar ini hanya menampilkan dan membersihkan pilihan itu.
class BluetoothPrinterSettingsTile extends StatefulWidget {
  const BluetoothPrinterSettingsTile({super.key});

  @override
  State<BluetoothPrinterSettingsTile> createState() =>
      _BluetoothPrinterSettingsTileState();
}

class _BluetoothPrinterSettingsTileState
    extends State<BluetoothPrinterSettingsTile> {
  PrinterDevice? _printer;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final printer = await BluetoothPrinterService().savedPrinter();
    if (!mounted) return;
    setState(() {
      _printer = printer;
      _loading = false;
    });
  }

  Future<void> _forget() async {
    await BluetoothPrinterService().forgetPrinter();
    if (!mounted) return;
    setState(() => _printer = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.bluetoothForgetDone)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.bluetooth),
      title: Text(l10n.bluetoothPrinterTitle),
      subtitle: Text(
        _loading
            ? '...'
            : _printer == null
            ? l10n.bluetoothNoSavedPrinter
            : '${_printer!.name} (${_printer!.macAddress})',
      ),
      trailing: _printer == null
          ? null
          : TextButton(onPressed: _forget, child: Text(l10n.bluetoothForget)),
    );
  }
}
