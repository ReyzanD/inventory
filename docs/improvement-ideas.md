# Idea daftar perbaikan

> **Arsip.** Daftar kerja yang berlaku ada di [TODO.md](TODO.md). Berkas ini
> disimpan sebagai catatan sejarah. Item yang sudah selesai di bawah ini tidak
> perlu dikerjakan lagi: A (satu sumber inventori), D (printer thermal),
> F (foto produk). Item B hilang bersama `auth_service.dart` karena aplikasi
> tidak punya layar login.

Catatan ide untuk iterasi berikutnya. Urut dari yang paling berdampak.

Sudah dikerjakan: sumber data produk disatukan (1), cari produk di dialog
item POS (3), panel produk terlaris (4), dan aksi catat pembelian dari saran
restock (5).

## Putaran 2

Hasil pemeriksaan kode terbaru. Urut dari yang paling penting.

### A. Satu sumber data inventori (penting)
Masih ada dua implementasi inventori: `InventoryProvider` (1.426 baris) dan
`riverpod_inventory_provider.dart` (513 baris). Hampir semua layar memakai
yang pertama, tetapi `notification_screen.dart`, `responsive_dashboard_screen.dart`,
dan `main.dart` memakai yang kedua. Dua state bisa berbeda isi (mis. notifikasi
lambat muncul). Sama seperti perbaikan produk: pilih satu, hapus yang lain.

### B. Login masih tiruan (penting)
`lib/services/auth_service.dart` menerima email apa pun dengan password 6
karakter. Tidak ada pemeriksaan ke data tersimpan. Minimal: cek password
terhadap PIN/password pemilik yang tersimpan (pakai hash, bukan teks biasa).
Sekarang siapa pun bisa masuk ke data toko.

### C. Satu koneksi database
Ada 36 tempat memanggil `LocalDatabaseService()` langsung. Tiap objek membuka
koneksi sendiri ke file yang sama. Jadikan satu instance bersama (singleton)
agar hemat memori dan tidak ada konflik saat menulis.

### D. Cetak struk ke printer thermal
Saat ini struk hanya tampil di layar dan bisa diekspor PDF. Untuk toko, cetak
langsung ke printer thermal 58 mm (Bluetooth/USB) lewat package `printing`
yang sudah dipakai. Sekalian tambah alamat dan telepon toko di pengaturan
(`AppSettings` baru punya `storeName`) untuk kepala struk.

### E. Sisa teks yang belum diterjemahkan
Ada 184 teks UI yang ditulis langsung dalam Bahasa Indonesia, padahal sistem
bahasa (l10n) sudah ada. Pindahkan teks yang sering dipakai dulu (judul kartu,
tombol, pesan kosong) supaya pergantian bahasa benar-benar bekerja.

### F. Foto produk
`Product` belum punya kolom gambar. Foto kecil di grid POS membantu kasir
mengenali barang dengan cepat, terutama saat ramai.

### G. Pengingat stok otomatis
Notifikasi stok rendah hanya dihitung saat data dimuat dan hilang saat app
ditutup. Tambah pemeriksaan harian dan badge jumlah notifikasi belum dibaca.

### H. Performa awal
Data inventori dan produk dimuat penuh saat mulai. Aman untuk ratusan item,
tetapi perlu halaman bertahap bila data sudah ribuan. Ukur dulu sebelum ubah.

## 1. Rapikan sumber data produk (kecil, cepat)
Ada dua jalur state untuk produk POS: `PosProductProvider` (package provider)
dan `posProductProvider` (Riverpod, hanya dipakai di `main.dart`). Pilih satu,
hapus yang lain. Ini mencegah data produk tampak basi di satu layar.

## 2. Pecah `pos_screen.dart` (sedang)
Satu file ~1.960 baris menangani grid produk, keranjang, shift, barcode,
impor, open bill, dan struk. Pisahkan per tanggung jawab (mis. controller
checkout, widget header shift, handler barcode) agar lebih mudah diuji dan
rebuild lebih kecil.

## 3. Layar kasir lebih cepat (kecil per bagian)
- Tambah kolom cari/scan barcode langsung di dialog item (sekarang hanya
  pilih dari dropdown produk).
- Tombol "ulangi transaksi terakhir" untuk pesanan yang sama.
- Simpan kategori/pajak terakhir supaya kasir tidak mengisi ulang.

## 4. Manfaatkan data yang sudah dihitung
`AnalyticsService` sudah menghitung `salesMix` dan profit per produk, tetapi
belum tampil sebagai daftar. Tampilkan "produk terlaris" dan "produk lambat
laku" di dashboard. Ini fitur baru dengan biaya kecil.

## 5. Restock jadi aksi, bukan hanya saran
`RestockSuggestionService` hanya menampilkan layar saran. Tambah tombol
"buat pesanan/pengeluaran" dari saran itu supaya stok bisa langsung diisi.

## 6. Barcode dari layar inventori
Saat ini penugasan barcode ada di alur POS. Pindahkan/tambahkan tombol
"atur barcode" di detail item inventori agar bisa disiapkan sebelum jam
ramai.

## 7. Jual langsung dari inventori
Dari item inventori, sediakan aksi "jual sekarang" yang membuka POS dengan
item itu di keranjang. Mengurangi langkah saat menjual barang eceran.

## 8. Keamanan data
- Pengingat backup berkala (service backup sudah ada).
- Backup lokal otomatis harian ke folder aplikasi.

## 9. Kualitas
67 file test sudah ada. Jalankan `flutter test` di CI setiap perubahan, dan
tambahkan test untuk alur baru (item POS dari produk).
