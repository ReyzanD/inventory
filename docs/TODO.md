# Daftar pekerjaan BonInv

Keadaan per 29 Desember 2026, versi `1.7.6+16`.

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

Pekerjaan setelah 1.7.2 (masuk rilis berikutnya):

- **Satu koneksi database.** Kode aplikasi memakai `LocalDatabaseService.shared`;
  test tetap bisa membuat instance sendiri.
- **Teks UI masuk l10n.** Sisa teks lepas tinggal label netral (`CSV`, `JSON`,
  `-`, satuan `mm`).
- **Ulangi transaksi terakhir** di menu overflow POS.
- **Pilihan terakhir POS** (kategori dan tarif pajak) disimpan lewat
  `PosPreferencesService`.
- **Notifikasi stok**: status baca dan dismiss sudah tersimpan di preferensi,
  notifikasi dibuat ulang saat data dimuat/berubah dan saat aplikasi dibuka.
  Placeholder `NotificationService` yang tidak dipakai sudah dihapus.
- **Produk lambat laku (30 hari)** tampil di dasbor.
- **Alamat dan telepon toko** bisa diisi di pengaturan struk dan ikut tercetak
  di bawah header struk.
- **Daftar printer Bluetooth disaring** dengan nama yang biasa dipakai printer
  thermal; printer tersimpan selalu ikut tampil.
- **Backup otomatis** berjalan saat aplikasi dibuka (`runAutoBackupIfDue` di
  `main.dart`), dengan jumlah salinan yang dipertahankan (`autoBackupKeepCount`).
- **Update aplikasi**: ikon "Periksa pembaruan" ada di footer sidebar (juga saat
  sidebar diciutkan), plus cek otomatis saat aplikasi dibuka di Windows.
- **POS**: banner "Shift belum dimulai", prompt mulai shift saat checkout,
  dasbor keuangan menampilkan periode aktif dan jumlah transaksi.

## Terbuka — urut dari yang paling berdampak

1. **Pecah `lib/screens/pos_screen.dart` (sedang).** Satu berkas ±2.100 baris
   menangani grid produk, keranjang, shift, barcode, impor, open bill, dan
   struk. Pisahkan per tanggung jawab supaya lebih mudah diuji.
2. **Aksi dari layar inventori (kecil).** Tombol "jual sekarang" (buka POS
   dengan item di keranjang) dan "atur barcode" dari detail item. Barcode saat
   ini hanya bisa dikaitkan ke produk lewat pemindai.
3. **Pengingat backup berkala (kecil).** Backup otomatis sudah berjalan, tetapi
   belum ada banner/pengingat bila backup terakhir sudah lama. Layanan
   `lastBackupAt()` sudah tersedia.
4. **Kepala struk (sudah ada alamat/telepon).** Sisa: pratinjau header di
   pengaturan bila perlu.

## Harus dicoba di perangkat

Belum pernah dilihat berjalan. Bukan bug yang diketahui, hanya belum terbukti:

- Cetak ke printer thermal 58 mm dan 80 mm yang sudah dipasangkan. Hanya test
  dengan transport palsu yang sudah jalan.
- Kartu foto di form produk dan di POS.
- Dialog pilih printer Bluetooth, termasuk saringan nama printer baru.

## Kebersihan dokumen

- `docs/improvement-ideas.md` sudah tidak dipakai sebagai daftar kerja. Isinya
  dipindah ke berkas ini; simpan hanya sebagai catatan sejarah.
- Catatan perbaikan lama (`docs/*_FIX*.md`, `docs/OPTIMIZATION_REPORT.md`)
  adalah arsip. Boleh dihapus bila tidak ada yang merujuk.
