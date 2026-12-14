# BonInv 1.7.0 — Catatan Rilis

Rilis ini menambah pembatalan penjualan yang aman (void/refund), catatan limbah,
dan serah-terima data yang lebih kuat. Semua data lama tetap bisa dibuka.

**Data lama aman.** Skema database naik dari 21 ke 25. Migrasi hanya menambah
kolom dan tabel baru; backup, file `data_toko`, dan file `shift_*.json` lama
tetap bisa diimpor.

## Yang berubah

### Void dan refund (bukan hapus)

- **Void** membatalkan seluruh penjualan; **Refund** mengembalikan sebagian
  barang. Transaksi aslinya tetap tersimpan.
- Alasan wajib diisi (pilihan cepat atau teks bebas), beserta waktu dan pelaku.
- Stok dikembalikan satu kali. Refund kedua untuk barang yang sama ditolak.
- Laporan, dashboard, rekap shift, dan **uang kas seharusnya** ikut menyesuaikan:
  void bernilai nol, refund mengurangi total, dan refund tunai mengurangi uang
  laci.
- Di HP kasir, void/refund meminta **PIN pemilik**. **Hapus permanen** masih ada,
  tetapi hanya untuk pemilik dan ditampilkan sebagai pilihan kedua.
- Void/refund ikut di file shift dan diterapkan satu kali saat pemilik mengimpor
  ulang.

### Limbah

- Menu **Stok → Catat limbah**: pilih barang, jumlah, alasan (tumpah,
  kedaluwarsa, rusak, konsumsi staf, lainnya), dan catatan.
- Harga pokok disalin saat kejadian dicatat, jadi laporan lama tidak berubah.
- Limbah tampil sebagai baris terpisah di **Laporan Laba Rugi** dan tidak
  dicampur ke HPP penjualan.
- Kasir hanya bisa mencatat limbah bila pemilik mengizinkan di Pengaturan.
- Catatan limbah ikut di file shift dan diterapkan satu kali per catatan.

### Ringkasan harian

- Saat tutup shift, aplikasi menyimpan file laporan lebih dulu, lalu menawarkan
  **Bagikan ringkasan**: teks singkat siap WhatsApp berisi tanggal, penjualan,
  jumlah transaksi, selisih kas, tiga produk terlaris, jumlah stok menipis, dan
  total limbah.
- Laba hanya disertakan bila pemilik mengaktifkan opsi tersebut.

### Struk dan pembayaran

- Model struk baru: header/footer toko, item, varian/add-on, diskon, pajak,
  metode bayar, nomor referensi, kembalian, kasir, dan nomor transaksi.
  Void/refund ditandai jelas.
- **Cetak struk** memakai dialog cetak sistem; **Bagikan struk** mengirim PDF.
  Lebar kertas 58/80 mm diatur di Pengaturan.
- Penyusun ESC/POS murni dan diuji (baris dan byte). Cetak langsung Bluetooth
  belum disertakan karena belum ada paket yang terverifikasi untuk Flutter/AGP
  saat ini; PDF dan cetak sistem tetap tersedia.
- Nomor referensi opsional untuk Transfer/E-Wallet/Kartu, tersimpan dan ikut di
  file shift.
- Gambar QRIS dari Pengaturan tampil layar penuh saat checkout E-Wallet/Transfer.
- Preset diskon (persen/rupiah, opsi PIN) dan produk favorit di POS. Tab
  kategori menyaring daftar produk.
- Foto produk belum disertakan pada rilis ini.

### Serah-terima data yang lebih aman

- File `data_toko` membawa perubahan stok, **perubahan harga**, edit produk, dan
  produk yang diarsipkan. Setiap perubahan stok diterapkan satu kali per ID.
- Produk yang diarsipkan pemilik ikut terarsip di HP kasir.
- File format lama tetap bisa diimpor, dan impor ulang tidak mengubah apa pun.

### Daftar laporan shift belum terkirim

- Setiap file laporan shift yang disimpan di HP kasir dicatat.
- Halaman **Tutup Kasir** menampilkan daftar file yang belum dikirim, dengan
  tanggal dan tombol **Bagikan**.
- Setelah dibagikan, file ditandai terkirim dan keluar dari daftar.

### Waktu sinkron data toko

- Setelah file `data_toko` diimpor, waktu impor disimpan.
- Perangkat kasir menampilkan **Data terakhir disinkronkan** dan memberi
  peringatan bila data lebih tua dari batas jam di Pengaturan (bawaan 24 jam).

### Daftar belanja per supplier

- Menu **Daftar Belanja** mengelompokkan bahan yang perlu dibeli menurut
  supplier, termasuk grup **Tanpa supplier**.
- Setiap baris bisa langsung dicatat sebagai stok masuk, atau seluruh daftar
  dibagikan sebagai teks siap WhatsApp.

### Analisis penjualan

- Menu **Analisis Penjualan** menampilkan produk terlaris, paling sedikit
  terjual, margin terendah, serta penjualan per jam dan per hari.
- Rentang tanggal bisa dipilih. Void tidak dihitung dan refund mengurangi
  barang yang dikembalikan.
- Agregasi dilakukan di SQLite. Pada 20.000 transaksi, satu kali muat turun dari
  347 ms menjadi 71 ms (lihat `docs/PERF_NOTES.md`).

### Riwayat harga beli

- Setiap restock mencatat satu titik harga ke tabel baru
  `ingredient_price_history`.
- Detail bahan menampilkan 5 harga beli terakhir dan selisih naik/turun.
- Harga pokok penjualan lama tetap memakai harga saat penjualan terjadi.

### Ekspor untuk akuntan

- Tombol **Ekspor untuk akuntan** di Laporan Keuangan membuat satu zip per bulan
  (`boninv_YYYYMM.zip`) berisi CSV penjualan, item penjualan, pengeluaran,
  limbah, pergerakan stok, total per metode bayar, dan nilai stok.

### Ikon aplikasi

- Ikon peluncur sekarang memakai logo Bonanno Coffee di semua platform:
  Android (termasuk ikon adaptive dan monokrom untuk Android 13), iOS, Windows,
  macOS, web, dan Linux.
- Lapisan depan ikon adaptive Android sebelumnya masih ikon bawaan Flutter.
  Sekarang logolah yang tampil, di dalam zona aman supaya tidak terpotong
  bentuk bulat atau squircle.
- Semua ikon dibuat dari satu sumber dengan `python3 tools/make_icons.py`.
  Caranya ada di `docs/ICON_SETUP.md`.

## Migrasi

| Versi | Perubahan |
|---|---|
| 22 | Kolom status, void, refund, dan referensi pembayaran pada `pos_transactions` |
| 23 | Tabel `waste_events` |
| 24 | Kolom `wasteTotal` pada `shift_reports` |
| 25 | Tabel `ingredient_price_history` (riwayat harga beli) |

## Pengujian

- `test/transaction_adjustment_test.dart` — void, refund sebagian, refund
  setelah ganti hari, refund ganda ditolak, total laporan, file shift.
- `test/waste_logging_test.dart` — harga pokok tersalin, total per periode,
  impor ulang satu kali.
- `test/migration_v24_test.dart` — database v21 naik ke v24.
- `test/stock_adjustment_handoff_test.dart` — perubahan harga di tengah shift,
  produk terarsip, dan file format lama.
- `test/receipt_escpos_test.dart` — lebar 58/80 mm, tanda void/refund, byte
  ESC/POS.
- `test/discount_preset_test.dart` — hitungan persen/rupiah dan simpan-baca.
- `test/void_refund_and_waste_dialog_test.dart` — alur dialog utama.
- `test/phase_d_services_test.dart` — riwayat harga beli, analisis penjualan,
  ekspor akuntan.
- `test/analytics_perf_test.dart` — benchmark 20.000 transaksi (jalankan dengan
  `RUN_PERF=1`).
- `test/app_icon_assets_test.dart` — berkas ikon tiap platform, tipe warna
  foreground, dan konfigurasi ikon adaptive.

`flutter analyze` bersih dan seluruh test lulus.
