# BonInv 1.1.0 — Catatan Rilis

Rilis ini memperbaiki beberapa hal yang paling sering dikeluhkan saat memakai
aplikasi sehari-hari: angka dashboard yang berubah saat produk dihapus,
transaksi yang bisa terhapus tanpa pengaman, daftar transaksi yang sulit dibaca,
dan produk yang hilang bersama resepnya.

**Data lama aman.** Pembaruan tidak menghapus apa pun. Di Windows data tetap di
`%APPDATA%\com.bonanno.boninv`, dan database lama otomatis diperbarui saat
aplikasi pertama kali dibuka.

## Yang berubah

### 1. Perhitungan Potensi Laba & Pendapatan Hibrida Berbasis Produk
Sebelumnya, perhitungan sempat dipindahkan ke nilai jual stok bahan mentah karena penghapusan produk dapat menurunkan angka dasbor secara mendadak. Namun, untuk bisnis F&B/resep yang bahan bakunya tidak dijual eceran (`sellingPricePerUnit` kosong), model tersebut membuat keuntungan potensial bahan resep terbaca Rp 0.

Dengan hadirnya **soft-delete (`archivedAt`)** pada produk (produk yang dihapus hanya diarsipkan dan mudah dipulihkan), perhitungan **Keuntungan Potensial** dan **Pendapatan Potensial** dikembalikan ke **model hibrida berbasis resep produk aktif (`archivedAt == null`)**:
- **Alokasi bahan bersama (*sales-mix*):** Stok bahan yang dipakai lebih dari satu produk dibagi sesuai rasio unit terjual 30 hari terakhir. Jika belum ada riwayat penjualan, sistem memakai estimasi *greedy* (produk dengan laba per satuan bahan tertinggi diprioritaskan).
- **Item retail & hibrida:** Item non-resep yang memiliki `sellingPricePerUnit` dihitung langsung (`quantity × sellingPricePerUnit − totalCost`), sedangkan item tanpa harga jual berkontribusi `0`. Untuk item hibrida, stok dialokasikan ke resep terlebih dahulu lalu sisanya dihitung sebagai penjualan langsung.
- **Batasan yang perlu diperhatikan:**
  - **Bahan pembatas (*bottleneck*):** Jika satu bahan habis lebih dulu, sisa stok bahan lain yang berpasangan dengannya bisa menganggur dan tidak ikut menghasilkan unit produk (namun tetap masuk ke Total Biaya Inventori).
  - **Penghapusan transaksi permanen:** Karena penghapusan transaksi POS menghapus data transaksi secara permanen, rasio penjualan 30 hari terakhir dapat bergeser apabila ada transaksi yang dihapus.

### 2. Hapus transaksi wajib PIN pemilik
Menghapus transaksi mengembalikan stok yang terjual, jadi sekarang selalu butuh
**PIN Pemilik** (Pengaturan → Toko & Peran). Kalau PIN belum pernah dibuat,
aplikasi meminta membuatnya lebih dulu — tidak ada lagi penghapusan tanpa PIN.

### 3. Daftar transaksi lebih mudah dibaca
Baris transaksi sebelumnya hanya menampilkan `Transaction ID: t8`. Sekarang:

```
#8   Cappuccino ×2, Es Teh Manis ×3            Rp 88.000  🗑
     07/12/2026 · 13:12 · Tunai · 2 item
```

Nomor transaksi, isi pesanan, tanggal, metode bayar, jumlah item, dan total
terlihat langsung; tombol hapus ada di tiap baris (tetap meminta PIN).

### 4. Produk diarsipkan, bukan dihapus
Tombol hapus pada produk sekarang **mengarsipkan**: produk hilang dari daftar
produk dan dari POS, tetapi **resep dan riwayat penjualannya tetap tersimpan**
dan bisa dipulihkan kapan saja lewat tombol **Arsip (n)** di halaman Produk.
Hapus permanen hanya bisa dilakukan dari daftar arsip, sehingga tidak ada lagi
resep yang hilang tanpa sengaja. Arsip juga ikut tersimpan di file backup.

### 5. Produk dengan nama sama
Nama produk boleh sama (mis. dua varian "Roti Bakar" dengan harga berbeda).
Keduanya tersimpan dan tampil sebagai dua baris terpisah; formulir menampilkan
catatan *"Nama ini sudah dipakai produk lain"* supaya tidak dikira gagal simpan.

### 6. Perbaikan lain
- **Produk baru langsung muncul.** Sebelumnya penyegaran daftar yang bertabrakan
  dengan proses lain bisa dibuang, sehingga produk baru baru terlihat setelah
  aplikasi dibuka ulang.
- **Komponen produk.** Pilihan bahan yang sudah terlihat di dropdown kini benar-
  benar terpakai; dulu tombol *Tambah Komponen* menolak dengan pesan "Silakan
  pilih item inventori". Semua komponen yang dipilih juga tampil seluruhnya
  (sebelumnya hanya ±2 baris terlihat di kotak kecil).
- **Kartu inventori**: label Bahasa Indonesia (`Jual:`, `Ditambahkan:`),
  status stok `Aman` / `Stok Menipis` / `Habis`, harga jual selalu tampil, dan
  kontras mode gelap diperbaiki.
- **Tombol kembali** tersedia di semua halaman yang dibuka dari menu.

## Cara memasang

- **Windows** — jalankan `BonInv-1.1.0-windows-setup.exe`, lalu ikuti wizard.
  Data dan pengaturan lama tetap dipakai.
- **Android** — pasang APK baru di atas aplikasi lama (kunci tanda tangan sama,
  `versionCode` naik dari 1 ke 2).

## Catatan teknis

- Versi: `1.1.0+2` (`pubspec.yaml`)
- Skema database: 12 (menambah kolom `products.archivedAt`)
- `flutter analyze` bersih, 152 tes lulus
