# BonInv 1.7.3 — Catatan Rilis

Rilis ini membuat **cetak struk Bluetooth juga jalan di Linux desktop**. Tidak
ada perubahan skema database; data lama, backup, dan file shift tetap bisa
dibuka.

## Yang berubah

### Cetak Bluetooth di Linux

- Sebelumnya tombol **Cetak Bluetooth** hanya bekerja di Android, iOS, macOS,
  dan Windows. Di Linux tombol itu selalu gagal karena paket
  `print_bluetooth_thermal` tidak punya bagian untuk Linux.
- Sekarang, bila aplikasi berjalan di Linux, daftar printer diambil dari
  pengaturan Bluetooth sistem lewat `bluetoothctl`. Hanya perangkat yang
  ditandai sebagai printer yang ditampilkan.
- Data struk dikirim lewat soket RFCOMM dengan bantuan `python3`. Perintah dan
  format struk tetap sama dengan versi sebelumnya.
- Pilihan printer tetap disimpan di perangkat, jadi cetak berikutnya tidak perlu
  memilih lagi.
- Pesan kesalahan yang menyebut "HP" diganti menjadi "perangkat", supaya cocok
  untuk HP maupun komputer.

### Syarat di Linux

- `bluetoothctl` (bagian dari BlueZ) dan `python3` harus terpasang. Keduanya
  sudah ada di Fedora dan Ubuntu desktop biasa.
- Printer harus dipasangkan lewat pengaturan Bluetooth sistem lebih dulu.
- Bila BlueZ tidak bisa dihubungi atau Bluetooth mati, dialog menampilkan pesan
  **Bluetooth mati**.

## Migrasi

Tidak ada. Versi database tetap 26.

## Pengujian

- `test/linux_bluetooth_printer_transport_test.dart` — daftar hanya berisi
  printer, Bluetooth mati terdeteksi, koneksi lalu kirim byte, kirim ditolak
  sebelum tersambung, kegagalan koneksi dan kirim dilaporkan, dan layanan
  memilih transport Linux di Linux.
- Dicoba langsung di mesin Linux ini dengan printer thermal **RPP02N**
  (`06:09:81:DF:A3:9D`): daftar printer menemukan RPP02N, koneksi berhasil, dan
  541 byte struk terkirim.
- `flutter analyze` bersih dan seluruh test lulus.
