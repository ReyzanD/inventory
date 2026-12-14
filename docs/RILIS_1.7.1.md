# BonInv 1.7.1 — Catatan Rilis

Rilis ini menambah **cetak struk langsung ke printer thermal Bluetooth**.
Tidak ada perubahan skema database: data lama, backup, dan file shift tetap
bisa dipakai.

## Yang berubah

### Cetak Bluetooth

- Dialog struk sekarang punya tombol **Cetak Bluetooth** di samping **Cetak
  struk** dan **Bagikan struk**.
- Aplikasi menampilkan printer yang **sudah dipasangkan** di pengaturan
  Bluetooth HP. Pemilihan printer disimpan, jadi cetak berikutnya langsung ke
  printer yang sama.
- Byte struk disusun oleh penyusun ESC/POS yang sudah ada dan diuji
  (`EscPosBuilder`), lalu dikirim apa adanya ke printer. Lebar kertas mengikuti
  pengaturan 58 mm atau 80 mm.
- Pesan kesalahan dibedakan: Bluetooth mati, izin ditolak, gagal terhubung,
  printer menolak data, atau belum ada printer yang dipasangkan.
- Printer yang tersimpan bisa dilupakan di **Pengaturan → Struk dan Printer**.
- Kalau cetak gagal, penjualan tetap tersimpan. Ini sama dengan perilaku cetak
  sistem dan PDF.

### Izin dan platform

- Android 12 ke atas meminta izin **Perangkat di sekitar** (`BLUETOOTH_CONNECT`)
  saat pertama kali dipakai. Aplikasi tidak meminta izin lokasi.
- iOS dan macOS mendapat keterangan pemakaian Bluetooth di `Info.plist`, dan
  macOS mendapat entitlement `com.apple.security.device.bluetooth`.
- Paket baru: `print_bluetooth_thermal` 1.2.5 (Android, iOS, macOS, Windows).

## Pengujian

- `test/bluetooth_printer_service_test.dart` — cetak ke printer tersimpan,
  menyambung saat belum tersambung, dan lima jenis kegagalan.
- `test/bluetooth_printer_dialog_test.dart` — daftar printer, pilih lalu cetak,
  pesan saat Bluetooth mati, dan keadaan kosong.
- `flutter analyze` bersih dan seluruh test lulus.

## Yang belum disertakan

- Layar untuk memasangkan printer baru dari dalam aplikasi. Pasangkan lewat
  pengaturan Bluetooth HP.
- Cetak gambar, logo, atau QR di struk. Struk saat ini teks ESC/POS.
