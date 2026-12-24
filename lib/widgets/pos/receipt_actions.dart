import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/pos_transaction.dart';
import '../../models/receipt.dart';
import '../../services/bluetooth_printer_service.dart';
import '../../services/receipt_output_service.dart';
import '../../utils/error_handler.dart';
import 'bluetooth_printer_dialog.dart';

/// Tombol cetak dan bagikan struk. Kegagalan printer hanya memunculkan pesan;
/// penjualan yang sudah tersimpan tidak terpengaruh.
class ReceiptActions extends StatefulWidget {
  final PosTransaction transaction;

  /// Dapat diisi tiruan saat pengujian.
  final ReceiptOutputService? service;
  final BluetoothPrinterService? bluetoothService;

  const ReceiptActions({
    super.key,
    required this.transaction,
    this.service,
    this.bluetoothService,
  });

  @override
  State<ReceiptActions> createState() => _ReceiptActionsState();
}

class _ReceiptActionsState extends State<ReceiptActions> {
  late final ReceiptOutputService _service =
      widget.service ?? ReceiptOutputService();
  ReceiptCopy _copy = ReceiptCopy.customer;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: AppLocalizations.of(context)!.printFailed,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printBluetooth() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => BluetoothPrinterDialog(
        transaction: widget.transaction,
        copy: _copy,
        service: widget.bluetoothService,
      ),
    );
    if (!mounted || sent != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.bluetoothPrintSuccess),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Wrap, bukan Row: pada dialog sempit tombol tidak muat sebaris.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SegmentedButton<ReceiptCopy>(
          key: const Key('receipt-copy-selector'),
          segments: [
            ButtonSegment(
              value: ReceiptCopy.customer,
              icon: const Icon(Icons.person_outline, size: 16),
              label: Text(l10n.receiptCopyCustomer),
            ),
            ButtonSegment(
              value: ReceiptCopy.barista,
              icon: const Icon(Icons.local_cafe_outlined, size: 16),
              label: Text(l10n.receiptCopyBarista),
            ),
          ],
          selected: {_copy},
          onSelectionChanged: _busy
              ? null
              : (selection) {
                  if (selection.isEmpty) return;
                  setState(() => _copy = selection.first);
                },
          showSelectedIcon: false,
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 4,
          children: [
            TextButton.icon(
              key: const Key('receipt-print-button'),
              onPressed: _busy
                  ? null
                  : () => _run(
                      () => _service.printReceipt(
                        widget.transaction,
                        copy: _copy,
                      ),
                    ),
              icon: _busy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.print_outlined, size: 17),
              label: Text(l10n.receiptPrint),
            ),
            TextButton.icon(
              key: const Key('receipt-bluetooth-button'),
              onPressed: _busy ? null : _printBluetooth,
              icon: const Icon(Icons.bluetooth, size: 17),
              label: Text(l10n.receiptBluetooth),
            ),
            TextButton.icon(
              key: const Key('receipt-share-button'),
              onPressed: _busy
                  ? null
                  : () => _run(
                      () => _service.shareReceipt(
                        widget.transaction,
                        copy: _copy,
                      ),
                    ),
              icon: const Icon(Icons.ios_share, size: 17),
              label: Text(l10n.receiptShare),
            ),
          ],
        ),
      ],
    );
  }
}
