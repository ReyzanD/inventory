# BonInv 1.3.0 — Catatan Rilis

Rilis ini menambahkan **target keuntungan**: menentukan berapa laba yang ingin
dicapai, melihat progresnya di mana saja, dan mengetahui produk mana yang
menutup target paling cepat — atau yang justru tidak akan pernah bisa.

**Data lama aman.** Pembaruan tidak menghapus apa pun. Target disimpan sebagai
preferensi baru; toko yang belum mengatur target akan melihat kartu petunjuk di
dashboard, bukan angka nol yang menyesatkan.

## Yang berubah

### Target keuntungan (Harian / Mingguan / Bulanan)

- **Pengaturan → Target Penjualan**: pilih periode (**Harian**, **Mingguan**,
  atau **Bulanan**) lalu isi nominal target. Bawaannya bulanan, jadi siapa pun
  yang tidak menyentuhnya tetap mendapat perilaku lama.
- **Minggu dihitung Senin–Minggu.** Hari Minggu tetap masuk minggu berjalan,
  bukan minggu berikutnya. Periode harian berjalan 00:00–23:59 hari itu.
- Target dan periodenya dipakai konsisten di seluruh aplikasi: dashboard utama,
  dashboard keuangan, dan tabel Produk.

### Progres target di dashboard

- **Dashboard utama** menampilkan kartu progres tepat di bawah empat kartu KPI:
  persentase, bar progres, sisa nominal, dan perkiraan jumlah unit yang masih
  harus terjual (dihitung dari rata-rata laba bersih per unit pada periode itu).
- **Dashboard keuangan** memakai kartu yang sama dan memakai laba periode target
  sebagai capaian, sehingga angkanya tidak tertukar dengan filter periode lain.
- Kartu hanya muncul setelah datanya terbaca; dashboard tidak pernah tertahan
  loading karena penyimpanan preferensi yang lambat.

### Chip target di top bar

- Chip kecil di kanan atas menampilkan persentase dan bar progres target, dengan
  tooltip berisi nominal capaian dan targetnya. Berubah jadi ikon trofi saat
  target terlampaui, dan hilang bila belum ada target.
- **Klik chip** membuka Dashboard Keuangan dengan filter periode **sudah**
  disetel ke rentang target (Bulan Ini untuk target bulanan, Rentang Tanggal
  untuk harian/mingguan).
- Chip ikut diperbarui begitu target atau periodenya disimpan di Pengaturan.
- Pada peran **Kasir** chip tetap tampil tetapi tidak bisa diklik, karena
  dashboard keuangan tidak ada di menu kasir.

### Produk: unit ke target, urutan, dan ringkasan kontribusi

- Tabel **Produk** mendapat kolom **Unit ke Target**: `ceil(sisa target ÷ laba
  per unit)`, memakai HPP resep dan harga jual.
- Opsi urut baru: **Unit Target Terendah** dan **Unit Target Tertinggi**.
  Produk yang angkanya tak bisa dihitung diletakkan di bawah, diurutkan menurut
  nama.
- Baris produk yang dibuka kini menampilkan ringkasan kontribusi: laba per unit,
  margin, dan `≈ N unit untuk target`.

### Peringatan margin produk

- Produk beresep yang **harga jualnya sama atau di bawah HPP** kini muncul di
  halaman Notifikasi sebagai **Margin Produk Tidak Sehat**, berisi harga jual,
  HPP, dan kerugian per unit.
- Produk yang sama diberi badge **Tak capai target** di kolom Unit ke Target,
  karena berapa pun unit terjual tidak akan menambah laba.
- Peringatan ikut disegarkan setiap kali produk dimuat, jadi produk yang baru
  diubah harganya langsung terlihat tanpa membuka ulang aplikasi.

### Perbaikan tampilan

- Kartu notifikasi memakai warna tema (`onSurface` / `onSurfaceVariant`), jadi
  judul dan isinya tetap terbaca di mode gelap.
- Kotak pencarian di top bar kini menyusut lebih dulu saat jendela sempit,
  sehingga chip target dan ikon notifikasi tidak meluber.

## Catatan teknis

- `AppSettings.monthlyProfitTarget` diganti menjadi `profitTarget` +
  `profitTargetPeriod`. Kunci preferensi lama tidak dipakai lagi; target yang
  belum diatur ulang akan dibaca sebagai 0 (fitur nonaktif), bukan error.
- Tipe notifikasi baru ditambahkan **di akhir** enum agar `type.index` data
  notifikasi lama tidak bergeser.
- Tidak ada perubahan skema database pada rilis ini; versi database tetap 13.
- Versi: `1.3.0+5` (`pubspec.yaml`). `versionCode` naik dari 4 ke 5 sehingga APK
  dapat dipasang di atas versi 1.2.0.

## Pemasangan

- **Android** — pasang `BonInv-1.3.0-android.apk` di atas versi sebelumnya.
  Kunci penandatanganan harus sama; jika berbeda, copot dulu aplikasi lama
  (data akan hilang, jadi ekspor cadangan terlebih dahulu).
- **Windows** — jalankan `BonInv-1.3.0-windows-setup.exe`, lalu ikuti wizard.

## Yang belum termasuk

- Target hanya untuk laba keseluruhan toko; belum ada target per produk atau
  per kategori.
- Belum ada riwayat capaian target antar periode (hanya periode berjalan).
- Peringatan margin belum dikirim sebagai notifikasi sistem/desktop; hanya
  tampil di halaman Notifikasi aplikasi.
