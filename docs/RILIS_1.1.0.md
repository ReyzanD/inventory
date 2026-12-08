# BonInv 1.1.0 — Catatan Rilis

Rilis ini memperbaiki beberapa hal yang paling sering dikeluhkan saat memakai
aplikasi sehari-hari: angka dashboard yang berubah saat produk dihapus,
transaksi yang bisa terhapus tanpa pengaman, daftar transaksi yang sulit dibaca,
dan produk yang hilang bersama resepnya.

**Data lama aman.** Pembaruan tidak menghapus apa pun. Di Windows data tetap di
`%APPDATA%\com.bonanno.boninv`, dan database lama otomatis diperbarui saat
aplikasi pertama kali dibuka.

## Yang berubah

### 1. Angka dashboard tidak lagi turun saat produk dihapus
**Potensi Pendapatan** dan **Keuntungan Potensial** sekarang dihitung dari
**nilai jual stok yang ada** (jumlah tersisa × harga jual per satuan), bukan dari
daftar menu. Menghapus atau mengarsipkan produk tidak lagi mengubah angka ini —
hanya pembelian, penjualan, atau perubahan harga stok yang mengubahnya.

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
