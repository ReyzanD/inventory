import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../l10n/generated/app_localizations.dart';
import '../themes/app_colors.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  MobileScannerController? _controller;
  final TextEditingController _barcodeController = TextEditingController();
  bool _handled = false;

  /// Camera scanning is available on Android, iOS, macOS and web.
  bool get _supportsCamera =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    if (_supportsCamera) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  void _handleBarcode(String code) {
    if (_handled || code.isEmpty) return;
    _handled = true;
    _controller?.stop();
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.barcodeScannerTitle ?? 'Scan Barcode',
        ),
      ),
      body: _supportsCamera ? _buildCameraScanner() : _buildManualEntry(),
    );
  }

  Widget _buildCameraScanner() {
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: (BarcodeCapture capture) {
            if (capture.barcodes.isEmpty) return;
            final code = capture.barcodes.first.rawValue;
            if (code != null) {
              _handleBarcode(code);
            }
          },
        ),
        // Scan frame overlay
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(
                color: context.appColors.accent,
                width: 3,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 40,
          child: Text(
            AppLocalizations.of(context)?.barcodeCameraHint ??
                'Point the camera at a barcode',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualEntry() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.qr_code_scanner,
              size: 80,
              color: context.appColors.muted,
            ),
            SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.enterBarcodeManually ??
                  'Enter Barcode Manually',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 32),
            TextField(
              controller: _barcodeController,
              decoration: InputDecoration(
                labelText:
                    AppLocalizations.of(context)?.barcodeFieldLabel ??
                    'Barcode',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.qr_code),
              ),
              autofocus: true,
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  Navigator.of(context).pop(value);
                }
              },
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final barcode = _barcodeController.text.trim();
                if (barcode.isNotEmpty) {
                  Navigator.of(context).pop(barcode);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)?.pleaseEnterBarcode ??
                            'Please enter a barcode',
                      ),
                      backgroundColor: context.appColors.warning,
                    ),
                  );
                }
              },
              child: Text(
                AppLocalizations.of(context)?.processBarcode ??
                    'Process Barcode',
              ),
            ),
            SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)?.cameraNotSupportedNote ??
                  'Note: Camera scanner is not supported on this platform',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.appColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
