import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../models/receipt.dart';
import '../../services/bluetooth_printer_service.dart';

/// Terjemahan kode kegagalan printer menjadi pesan untuk kasir.
String bluetoothPrinterMessage(AppLocalizations l10n, String code) {
  switch (code) {
    case 'permission':
      return l10n.bluetoothPermissionDenied;
    case 'bluetoothOff':
      return l10n.bluetoothOff;
    case 'noDevice':
    case 'noSavedPrinter':
      return l10n.bluetoothNoSavedPrinter;
    case 'connectFailed':
      return l10n.bluetoothConnectFailed;
    case 'printEmpty':
      return l10n.bluetoothPrintEmpty;
    default:
      return l10n.bluetoothPrintFailed;
  }
}

/// Pilih printer Bluetooth lalu cetak struk.
///
/// Dialog mengembalikan `true` bila struk terkirim ke printer.
class BluetoothPrinterDialog extends StatefulWidget {
  final PosTransaction transaction;
  final ReceiptCopy copy;
  final BluetoothPrinterService? service;

  const BluetoothPrinterDialog({
    super.key,
    required this.transaction,
    this.copy = ReceiptCopy.customer,
    this.service,
  });

  @override
  State<BluetoothPrinterDialog> createState() => _BluetoothPrinterDialogState();
}

class _BluetoothPrinterDialogState extends State<BluetoothPrinterDialog> {
  late final BluetoothPrinterService _service =
      widget.service ?? BluetoothPrinterService();

  List<PrinterDevice> _devices = const [];
  PrinterDevice? _selected;
  String? _errorCode;
  bool _loading = true;
  bool _printing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorCode = null;
    });
    try {
      final devices = await _service.availablePrinters();
      final saved = await _service.savedPrinter();
      if (!mounted) return;
      setState(() {
        _devices = devices;
        _selected = devices.isEmpty
            ? null
            : devices.firstWhere(
                (device) => device.macAddress == saved?.macAddress,
                orElse: () => devices.first,
              );
        _loading = false;
      });
    } on PrinterException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorCode = error.code;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorCode = 'printFailed';
        _loading = false;
      });
    }
  }

  Future<void> _print() async {
    final device = _selected;
    if (device == null) {
      setState(() => _errorCode = 'noSavedPrinter');
      return;
    }
    setState(() {
      _printing = true;
      _errorCode = null;
    });
    try {
      await _service.printTransaction(
        widget.transaction,
        device: device,
        copy: widget.copy,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PrinterException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorCode = error.code;
        _printing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorCode = 'printFailed';
        _printing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.bluetoothPrinterTitle),
      content: SizedBox(
        width: 380,
        child: _loading
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_errorCode != null) ...[
                    Text(
                      bluetoothPrinterMessage(l10n, _errorCode!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_devices.isEmpty)
                    Text(l10n.bluetoothNoDevices)
                  else
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final device in _devices)
                            ListTile(
                              key: Key('printer-${device.macAddress}'),
                              selected:
                                  device.macAddress == _selected?.macAddress,
                              onTap: () => setState(() => _selected = device),
                              leading: Icon(
                                device.macAddress == _selected?.macAddress
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                              ),
                              title: Text(device.name),
                              subtitle: Text(device.macAddress),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _printing ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.bluetoothClose),
        ),
        FilledButton.icon(
          key: const Key('bluetooth-print-confirm'),
          onPressed: _printing || _devices.isEmpty ? null : _print,
          icon: _printing
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.print_outlined, size: 18),
          label: Text(l10n.bluetoothPrintAction),
        ),
      ],
    );
  }
}
