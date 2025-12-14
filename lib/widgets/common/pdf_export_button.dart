import 'package:flutter/material.dart';
import '../../utils/app_icons.dart';

class PdfExportButton extends StatelessWidget {
  final Future<void> Function() onExport;
  final bool isLoading;
  final String? label;
  final IconData? icon;

  const PdfExportButton({
    Key? key,
    required this.onExport,
    this.isLoading = false,
    this.label,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : onExport,
      icon: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Icon(icon ?? AppIcons.pdf, size: 20),
      label: Text(label ?? 'Export PDF'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

