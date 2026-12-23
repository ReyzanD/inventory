# BonInv 1.7.6 — Catatan Rilis

Rilis ini menambah rincian barang per metode pembayaran saat tutup shift, chatbot
offline **Tanya BonInv**, dan pembaruan otomatis untuk aplikasi Windows. Database
naik ke versi 27 (kolom `itemsByPayment` di `shift_reports`); data lama, backup,
dan file shift tetap bisa dibuka.

## Yang berubah

### Tutup shift

- Layar tutup shift dan dialog hitung uang sekarang menampilkan **Rincian per
  Metode Pembayaran**: total tiap metode, lalu barang yang dibayar dengan metode
  itu (contoh: `Lain-lain Rp 120.000` → `kopi ×1`). Penjualan batal dilewati;
  barang yang direfund dikurangi.
- Rincian disimpan di laporan shift (`itemsByPayment`).
- Laporan Kasir (layar dan PDF) menampilkan barang di bawah tiap metode
  pembayaran. Laporan lama dihitung dari transaksinya.
- Riwayat Shift menampilkan rincian yang sama untuk laporan baru.

### Tanya BonInv

- Chatbot offline baru di sidebar **SISTEM → Tanya BonInv** (khusus Pemilik).
  Jawaban dihitung dari data lokal; tidak perlu internet dan data tidak keluar
  dari perangkat.
- 19 pertanyaan siap pakai: penjualan hari ini, 7 hari terakhir, bulan ini,
  produk terlaris hari ini dan bulan ini, rata-rata per transaksi, diskon,
  pembayaran, laba kotor, pengeluaran hari ini dan bulan ini, limbah bulan ini,
  transaksi terakhir, ringkasan shift, barang terjual di shift, uang kas
  seharusnya, stok menipis, bahan mendekati kedaluwarsa, dan nilai inventori.

### Pembaruan otomatis (Windows)

- Saat dibuka, BonInv di Windows memeriksa rilis terbaru di GitHub. Bila ada
  versi lebih baru, muncul dialog **Pembaruan tersedia**. Tekan **Unduh &
  Pasang**; installer dijalankan tanpa pertanyaan dan aplikasi terbuka lagi
  dalam versi baru. Data toko tetap.
- Ikon ⬇ di samping nomor versi pada sidebar untuk memeriksa pembaruan secara
  manual. Tanpa internet, pemeriksaan dilewati.
- Hanya untuk Windows. APK Android masih dipasang manual.

### Tampilan dan laporan

- Halaman **Inventori** didesain ulang untuk desktop dengan sidebar, top bar
  (termasuk tombol tema), tabel dengan header tetap, angka rata kanan, dan
  dukungan tema Light/Dark.
- **Stock opname** memakai tabel yang lebih rapi dengan kolom stok sistem,
  stok fisik, selisih, dan status.
- Kartu **Produk Teratas** di dasbor sekarang mengurutkan produk berdasarkan
  unit yang benar-benar terjual dalam 30 hari terakhir dan menampilkan jumlah
  terjual.
- Tautan **Item Inventori Teratas**, **Produk Teratas**, dan **Produk Terlaris**
  membuka halaman laporan khusus yang hanya bisa dibaca (tanpa tambah, ubah,
  atau hapus), bukan layar kelola produk/inventori.

### Untuk pengembang

- `.github/workflows/ci.yml`: job `release` membuat GitHub Release berisi
  installer Windows, file `.sha256`, dan APK setiap kali tag `v*` didorong.
  Catatan rilis diambil dari `docs/RILIS_<versi>.md`.
