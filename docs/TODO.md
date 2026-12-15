# Daftar pekerjaan BonInv

Keadaan per 15 Desember 2026, versi `1.7.2+12`.

Berkas ini menggantikan daftar lama. Daftar lama menyebut `firebase_auth`,
WebSocket, dan layanan server sebagai "selesai", padahal aplikasi ini
**offline**: tanpa akun, tanpa server, tanpa cloud. Jangan kerjakan item seperti
itu. Semua data tetap di HP dan berpindah lewat berkas JSON.

## Sudah selesai

| Rilis | Isi |
|---|---|
| 1.7.0 | Void/refund, catat limbah (waste), laporan bersih, struk (model + ESC/POS + PDF), referensi pembayaran, QRIS, diskon cepat, produk favorit, daftar belanja, analitik penjualan, riwayat harga beli, ekspor CSV akuntan, serah-terima shift yang lebih aman |
| 1.7.1 | Cetak struk langsung ke printer thermal Bluetooth yang sudah dipasangkan |
| 1.7.2 | Foto produk (disimpan di perangkat, tampil di daftar produk dan kartu POS) |

Ide lama yang sudah tidak berlaku: `riverpod_inventory_provider` sudah dihapus
(sekarang satu sumber data inventori, `InventoryProvider`), `auth_service.dart`
sudah tidak ada (tidak ada layar login), printer thermal (D) dan foto produk (F)
sudah dikerjakan.

## Terbuka — urut dari yang paling berdampak

1. **Satu koneksi database (sedang, agak berisiko).** `LocalDatabaseService`
   bukan singleton. 54 berkas memanggil `LocalDatabaseService()` dan tiap objek
   membuka koneksi sendiri ke `InventoryManagement.db`. Jadikan satu instance
   bersama. Perhatikan `lib/test_database.dart` dan test yang memakai dua berkas
   database terpisah.
2. **Teks UI yang belum masuk l10n (sedang, bertahap).** Ada sekitar 168 teks
   ditulis langsung di kode (`Text('...')`), padahal 88 berkas sudah memakai
   `AppLocalizations`. Pindahkan yang sering muncul dulu: judul kartu, tombol,
   pesan kosong. Setiap teks wajib masuk `app_id.arb` **dan** `app_en.arb`.
3. **Pecah `lib/screens/pos_screen.dart` (sedang).** Satu berkas 2.069 baris
   menangani grid produk, keranjang, shift, barcode, impor, open bill, dan
   struk. Pisahkan per tanggung jawab supaya lebih mudah diuji.
4. **Catat limbah dan void sudah ada, tetapi belum ada tombol "ulangi transaksi
   terakhir" di POS (kecil).** Berguna untuk pesanan yang sama berulang.
5. **Simpan pilihan terakhir POS (kecil).** Kategori, pajak, dan nama pelanggan
   terakhir supaya kasir tidak mengisi ulang.
6. **Notifikasi stok (kecil–sedang).** `NotificationService.getUnreadCount()`
   masih kerangka kosong, dan peringatan hanya dihitung saat data dimuat. Tambah
   pemeriksaan harian dan badge jumlah belum dibaca.
7. **Produk lambat laku (kecil).** `AnalyticsService` sudah menghitung penjualan
   per produk, tetapi belum tampil sebagai daftar di dasbor.
8. **Aksi dari layar inventori (kecil).** Tombol "jual sekarang" (buka POS
   dengan item di keranjang) dan "atur barcode" dari detail item.
9. **Backup otomatis (sedang).** Pengingat backup berkala dan salinan harian ke
   folder aplikasi. Layanan backup sudah ada.
10. **Kepala struk (kecil).** Header, footer, logo, dan QRIS struk sudah bisa
    diatur. Tambah alamat dan telepon toko bila diperlukan.
11. **Saring daftar printer di Android (kecil).** Dialog menampilkan semua
    perangkat Bluetooth yang dipasangkan. Saring supaya hanya printer yang
    tampil, bila plugin menyediakan jenis perangkatnya.
12. **Uji cetak Bluetooth di perangkat fisik.** Windows sudah memakai port COM
    Bluetooth klasik (SPP) lewat Win32, tetapi baru diuji dengan backend palsu;
    perlu uji cetak fisik. Di iOS dan macOS plugin masih memakai pemindaian BLE,
    bukan printer Bluetooth klasik. Belum ada perangkatnya untuk mencoba.

## Harus dicoba di perangkat

Belum pernah dilihat berjalan. Bukan bug yang diketahui, hanya belum terbukti:

- Cetak ke printer thermal 58 mm dan 80 mm yang sudah dipasangkan. Hanya test
  dengan transport palsu yang sudah jalan.
- Kartu foto di form produk dan di POS.
- Dialog pilih printer Bluetooth.

## Kebersihan dokumen

- `docs/improvement-ideas.md` sudah tidak dipakai sebagai daftar kerja. Isinya
  dipindah ke berkas ini; simpan hanya sebagai catatan sejarah.
- Catatan perbaikan lama (`docs/*_FIX*.md`, `docs/OPTIMIZATION_REPORT.md`)
  adalah arsip. Boleh dihapus bila tidak ada yang merujuk.
