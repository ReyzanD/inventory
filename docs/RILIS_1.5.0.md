# BonInv 1.5.0 — Catatan Rilis

Rilis ini memperkuat keamanan PIN pemilik, merapikan temuan review stok dan
keuangan, melokalkan layar shift, serta memberi tampilan hijau yang lebih tegas
pada navigasi tanpa mengorbankan keterbacaan.

**Data lama aman.** Pembaruan tidak menghapus data. Skema database naik dari 17
ke 18; migrasi hanya menambah kolom baru.

## Yang berubah

### Tampilan hijau yang lebih tegas

- Kanvas utama memakai **mint lembut**, sementara kartu tetap putih agar hierarki
  konten lebih jelas.
- Item menu yang sedang aktif di sidebar kini berupa **pill hijau penuh** dengan
  ikon dan teks putih, bukan hanya teks hijau di atas latar putih.
- Label grup menu, nama aplikasi, versi di footer, pencarian, dan garis pemisah
  top bar memakai aksen hijau yang konsisten.
- Mode gelap memakai pill hijau yang lebih terang agar tetap kontras.

### PIN pemilik disimpan sebagai hash

- PIN tidak lagi disimpan sebagai teks biasa di `SharedPreferences` atau backup.
- PIN di-hash dengan **PBKDF2-HMAC-SHA256**, salt acak, dan 20.000 iterasi.
- PIN plaintext dari versi lama otomatis dimigrasikan saat pengaturan dimuat,
  termasuk saat restore backup lama.
- **Mode Kasir tidak bisa ditinggalkan tanpa PIN.** PIN salah ditolak; bila belum
  ada PIN, pemilik diminta membuatnya sebelum kembali ke mode Pemilik.
- Pengaturan PIN memakai dialog **Atur/Ganti PIN**; field teks plaintext dihapus.

### Notifikasi dan dashboard stok

- Klik notifikasi **stok menipis** kini membuka daftar inventori yang sudah
  difilter, bukan hanya menandai notifikasi sebagai dibaca.
- Kartu **Stok Rendah** di dashboard juga membuka filter yang sama, termasuk
  dari daftar stok menipis di dashboard.
- Hitungan stok rendah memakai ambang per item, sama dengan notifikasi dan badge
  stok.

### Ringkasan keuangan yang ikut berubah

- **HPP Penjualan Hari Ini** dan **Laba Kotor Hari Ini** di dashboard dimuat
  ulang otomatis saat stok atau produk berubah, dengan debounce agar tidak
  membanjiri database.
- Biaya per periode (hari/minggu/bulan/tahun) memakai batas tanggal inklusif
  yang benar; item dari hari sebelum/sesudah periode tidak lagi ikut terhitung.
- Dashboard keuangan kini default ke **Hari Ini** dan menyediakan pilihan
  **Minggu Ini**, **Bulan Ini**, **Tahun Ini**, serta **Rentang Tanggal** kustom.

### Lokalisasi Stock Opname dan shift

- Layar **Stock Opname**, dialog mulai shift, rekap shift, berbagi laporan, dan
  dialog kembali ke mode Pemilik mengikuti bahasa aplikasi (Indonesia/Inggris).
- Nilai Bahasa Indonesia dipertahankan agar alur dan tes lama tetap sama.

### Perbaikan dari review

- Edit pengeluaran tidak lagi menghilangkan catatan atau field kas/supplier.
- Parser Rupiah dipakai bersama oleh form, impor, dan dialog POS.
- Pemotongan stok POS dan impor dilakukan lebih dulu; bila gagal, transaksi
  tidak disimpan dan stok dikembalikan.
- Ambang stok rendah konsisten memakai `quantity < threshold`; item tepat di
  batas tidak lagi dianggap menipis.
- Notifikasi stok disegarkan dari database saat stok berubah, dan badge lonceng
  menghitung notifikasi yang belum dibaca.
- HPP historis disimpan per item transaksi sehingga laporan lama tidak berubah
  saat harga beli berubah.
- Stock opname menerapkan semua penyesuaian dalam satu transaksi database.
- Impor/ekspor transaksi kasir mempertahankan varian, add-on, metode pembayaran,
  dan HPP item.

## Catatan teknis

- Skema database: **17 → 18** (kolom `unitCogs` pada item transaksi POS).
- `flutter analyze` bersih dan `flutter test` lulus (324 test).
- Versi: `1.5.0+7` (`pubspec.yaml`). `versionCode` naik dari 6 ke 7.

## Pemasangan

- **Android** — pasang `BonInv-1.5.0-android.apk` di atas versi sebelumnya.
  Kunci penandatanganan harus sama; jika berbeda, copot dulu aplikasi lama (data
  akan hilang, jadi buat cadangan terlebih dahulu).
- **Windows** — jalankan `BonInv-1.5.0-windows-setup.exe`, lalu ikuti wizard.
