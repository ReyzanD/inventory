import 'package:flutter/material.dart';
import '../services/audit_service.dart';

/// Pemberitahuan non-blocking bahwa riwayat stok tidak tersimpan lengkap.
///
/// Sengaja tidak menutupi layar dan tidak punya tombol tutup: kegagalan audit
/// harus tetap terlihat selama sesi berjalan. Transaksi stok sendiri tidak
/// pernah dibatalkan karena kegagalan ini.
class AuditFailureBanner extends StatelessWidget {
  const AuditFailureBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AuditService().failedWriteCount,
      builder: (context, failedCount, _) {
        if (failedCount == 0) return const SizedBox.shrink();

        return Container(
          color: const Color(0xFFFFF4E5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: Color(0xFF8A5300),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  // Bahasa Indonesia tidak membedakan bentuk tunggal/jamak.
                  '$failedCount entri riwayat stok gagal disimpan',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8A5300),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
