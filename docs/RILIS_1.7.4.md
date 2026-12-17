# BonInv 1.7.4 — Catatan Rilis

Rilis ini menambah **layar Laporan baru** dengan dua tab, mengikuti tata letak
laporan kasir yang diminta. Tidak ada perubahan skema database; data lama,
backup, dan file shift tetap bisa dibuka.

## Yang berubah

### Laporan Penjualan

- Kartu ringkasan hari ini: **Nilai Penjualan Hari Ini** dan jumlah transaksi,
  **Modal Penjualan** (HPP barang terjual), **Pendapatan Bersih** (penjualan
  dikurangi modal), dan chip selisih terhadap penjualan kemarin.
- **Penjualan 7 hari sebelumnya**: hari yang punya penjualan, dengan nominal.
- **Lihat Laporan Lengkap** membuka laporan laba rugi dan arus kas seperti
  sebelumnya.
- **Riwayat Transaksi**: tombol **Download** (menyimpan CSV transaksi) dan
  **Rekap Hari Ini** (ringkasan singkat hari ini), lalu daftar transaksi per
  hari dengan jam, jumlah produk/item, total, dan metode pembayaran.

### Laporan Kasir

- Daftar rekap shift yang sudah ditutup, dikelompokkan per tanggal: nama
  kasir, waktu buka-tutup, label **Selesai**, kas awal, dan kas akhir.
- Ketuk kartu shift untuk membuka rincian: waktu buka dan tutup, transaksi
  tunai dan non-tunai, total penjualan, metode penjualan, ringkasan kas
  (**untuk customer**: kas awal, transaksi tunai, pengeluaran kas, kas akhir,
  selisih, dan rumusnya), penyesuaian harga (pajak, penambahan, pengurangan),
  info transaksi, dan produk terjual dengan **QTY**.
- Bagian metode penjualan, penyesuaian harga, dan info transaksi punya tombol
  **Tidak / Tampil** untuk menyembunyikannya sebelum dicetak atau dibagikan.
- Tombol bawah: cetak (dialog cetak sistem), bagikan PDF, dan **Download**
  (menyimpan PDF di folder dokumen aplikasi).

## Catatan data

- Metode penjualan mengikuti lima metode di BonInv: Tunai, Kartu, Transfer,
  E-Wallet, dan Lain-lain. Baris seperti GoFood, GrabFood, atau VA bank tidak
  dibuat karena aplikasi tidak mencatatnya.
- Produk terjual per shift dihitung dari transaksi pada rentang waktu shift.
- Semua teks baru ada di `app_id.arb` dan `app_en.arb`.

## Migrasi

Tidak ada. Versi database tetap 26.

## Pengujian

- `test/sales_reports_screen_test.dart` — data contoh: ringkasan penjualan
  hari ini, penjualan kemarin, riwayat transaksi, dialog Rekap Hari Ini, tab
  Laporan Kasir, rincian shift, dan tombol Tidak/Tampil.
- `test/reports_screen_layout_test.dart` — menu Laporan membuka layar baru dan
  tombol Lihat Laporan Lengkap membuka laporan keuangan.
- `flutter analyze` bersih dan seluruh test lulus.
