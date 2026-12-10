# BonInv 1.4.0 — Catatan Rilis

Rilis ini menggenapkan alur uang toko: laporan laba rugi yang bisa diandalkan,
shift kasir dengan modal awal dan rekap uang kas, supplier yang benar-benar
tersimpan beserta restock, serta backup seluruh database dalam satu file.

**Data lama aman.** Pembaruan tidak menghapus apa pun. Skema database naik dari
13 ke 16; ketiga migrasi hanya menambah tabel dan kolom baru, baris lama dibiarkan
apa adanya.

## Yang berubah

### Laporan laba rugi dan dashboard keuangan

- Menu **Laporan** (sebelumnya halaman laporan terpisah) kini menjadi satu layar
  keuangan: pendapatan, **HPP barang terjual**, **laba kotor**, dan arus kas,
  lengkap dengan filter periode dan ekspor **PDF**.
- Dashboard utama ikut menampilkan HPP dan laba kotor dari transaksi POS, bukan
  hanya nilai stok.
- HPP produk dihitung dari komponen resep, sehingga laba mencerminkan bahan yang
  benar-benar terpakai.

### Bill POS ditahan (open bill) — skema 14

- Keranjang bisa **ditahan** dengan label (mis. `Meja 3`) lalu dibuka lagi nanti.
- Bill menyimpan item, varian, tambahan, pajak, dan diskon; nomor bill yang
  sedang ditahan tampil di keranjang.

### Backup & Restore seluruh database

- Backup sekarang membuat **satu file `.zip`** berisi file database SQLite dan
  pengaturan aplikasi — bukan lagi ekspor CSV per tabel.
- Restore disiapkan dulu lalu dipakai saat aplikasi dibuka ulang, jadi database
  yang sedang terbuka tidak ditimpa di tengah sesi. Salinan pengaman dibuat
  otomatis sebelum restore.
- **Backup otomatis** berjalan saat aplikasi dibuka sesuai interval di Pengaturan.
- Di desktop, file backup langsung tersimpan di folder **Download**.

### Notifikasi yang tidak berulang

- ID peringatan kini mengikuti item/produknya, bukan waktu, sehingga status
  **sudah dibaca** dan **dismiss** bertahan setelah aplikasi ditutup.
- Ada aksi **Tandai semua dibaca**.
- Status lama dibersihkan otomatis: begitu stok pulih lalu menipis lagi,
  peringatannya muncul kembali.

### Pengaturan tidak lagi hilang diam-diam

- Meninggalkan halaman Pengaturan dengan perubahan yang belum disimpan kini
  memunculkan pilihan **Batal / Buang / Simpan**.

### Shift kasir dengan modal awal

- **Mulai Shift** mencatat **modal awal** (uang tunai di kasir saat shift mulai).
- Selama shift berjalan, ringkasan menampilkan modal, HPP, laba kotor, dan uang
  kas seharusnya.
- **Akhiri Shift & Lihat Rekap** menampilkan rekap: modal awal, pendapatan shift,
  HPP, laba kotor, penjualan tunai, dan **uang kas seharusnya** untuk dicocokkan
  dengan uang fisik sebelum shift ditutup.
- Shift yang belum dimulai tidak lagi menghitung transaksi sejak tengah malam.

### Pengeluaran manual di POS

- Tombol **Pengeluaran manual** di POS menerima **keterangan, nominal, dan
  kategori** untuk uang kas yang dipakai membeli sesuatu di luar alur restock
  (mis. beli es batu atau gas mendadak).
- Pengeluaran langsung masuk ke menu **Pengeluaran** dan laporan keuangan,
  ditandai *"Dicatat dari POS"*.
- Karena uangnya keluar dari kasir, pengeluaran ini **mengurangi "uang kas
  seharusnya"** di rekap shift, jadi kas tidak terlihat kurang saat tutup shift.
  Baris **Pengeluaran dari kas** muncul di rekap hanya bila ada nominalnya.

### Supplier dan restock — skema 15 & 16

- **Supplier** kini benar-benar tersimpan di database dan punya menu sendiri:
  daftar dengan pencarian, tambah/ubah, hapus (item tidak ikut terhapus, hanya
  kaitannya dilepas), dan halaman detail.
- **Tambah Stok** dari supplier melakukan satu pembelian sekaligus: stok naik,
  **harga beli terakhir menjadi HPP baru**, item terkait ke supplier, jejak audit
  dicatat, dan pembelian bisa dibukukan sebagai pengeluaran **Bahan baku** yang
  menunjuk item tersebut.
- Halaman detail supplier menampilkan **total belanja** dan lima pembelian
  terakhir (skema 16 menyimpan `supplierId` pada pengeluaran).
- Form item inventori punya pilihan **Supplier**, dan tabel inventori menampilkan
  nama supplier di bawah nama bahan.

### APK rilis dibuat di CI

- Job `android-apk` memulihkan keystore dari secret repositori, membangun APK
  rilis, memverifikasi tanda tangannya bukan debug key, lalu mengunggah
  `BonInv-<versi>-android.apk` bersama artefak desktop.

## Catatan teknis

- Skema database: **13 → 17**.
  - 14: tabel `pos_open_bills`.
  - 15: tabel `suppliers` + kolom `inventory.supplierId`.
  - 16: kolom `expenses.supplierId`.
  - 17: kolom `expenses.paidFromDrawer` (pengeluaran tunai dari kasir yang
    mengurangi uang kas di rekap shift).
- Migrasi memeriksa keberadaan tabel sebelum `ALTER TABLE`, sehingga file
  database yang tidak lengkap tidak menggagalkan pembukaan aplikasi.
- ID notifikasi berubah menjadi stabil (`low_stock_<id>`, `expiry_<id>`,
  `expired_<id>`, `margin_<productId>`).
- Nama dan konstanta database dibuka (`databaseName`, `databaseVersion`) agar
  layanan backup bisa memakai file yang sama.
- `flutter analyze` bersih dan `flutter test` lulus (275 test).
- Versi: `1.4.0+6` (`pubspec.yaml`). `versionCode` naik dari 5 ke 6.

## Pemasangan

- **Android** — pasang `BonInv-1.4.0-android.apk` di atas versi sebelumnya.
  Kunci penandatanganan harus sama; jika berbeda, copot dulu aplikasi lama (data
  akan hilang, jadi buat cadangan terlebih dahulu).
- **Windows** — jalankan `BonInv-1.4.0-windows-setup.exe`, lalu ikuti wizard.

## Yang belum termasuk

- Pengeluaran manual POS tidak menambah stok dan tidak terhubung ke supplier;
  untuk pembelian yang menambah stok, pakai **Supplier → Tambah Stok**.
- Supplier belum ikut file handoff pemilik → kasir, dan belum ada purchase order,
  termin, atau utang supplier.
- Belum ada laporan performa supplier (harga naik/turun, ketepatan kirim) di
  luar total belanja.
- Target keuntungan masih untuk laba toko keseluruhan, belum per produk/kategori.
