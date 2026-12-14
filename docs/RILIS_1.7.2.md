# BonInv 1.7.2 — Catatan Rilis

Rilis ini menambah **foto produk**. Skema database naik dari 25 ke 26 dengan
satu kolom baru; data lama, backup, dan file shift tetap bisa dibuka.

## Yang berubah

### Foto produk

- Form tambah/edit produk punya kartu **Foto produk**: **Pilih foto** membuka
  penyimpanan HP, lalu foto disalin ke folder dokumen aplikasi.
- Foto diperkecil ke sisi terpanjang 800 px dan disimpan sebagai JPEG kualitas
  82, jadi ukurannya sekitar 60-120 KB, bukan beberapa MB.
- Foto tampil di kartu POS pada HP tempat foto itu dipasang.
- Tombol hapus melepas foto dari produk dan menghapus berkasnya.
- Produk tanpa foto tetap memakai ikon produk seperti sebelumnya.

### Batasan yang disengaja

- Foto **tidak ikut** file `data_toko`. Hanya path-nya yang ikut; di HP kasir
  berkas itu tidak ada, jadi kartu produk memakai ikon biasa. Ini menjaga file
  serah-terima tetap kecil dan cepat dikirim lewat WhatsApp.
- Foto lama tidak dihapus saat produk diarsipkan atau dihapus. Berkasnya kecil,
  dan produk yang dipulihkan tetap punya fotonya.

## Migrasi

| Versi | Perubahan |
|---|---|
| 26 | Kolom `photoPath` pada `products` dan `pos_products` |

Migrasi memeriksa dulu apakah tabel dan kolomnya sudah ada, jadi database yang
dibuat baru maupun yang naik dari versi lama sama-sama aman.

## Pengujian

- `test/product_photo_test.dart` — foto diperkecil ke 800 px, simpan sebagai
  JPEG, batal pilih, hapus berkas, gambar rusak ditolak, dan `photoPath` ikut
  di map produk.
- `test/product_photo_field_test.dart` — pilih foto menampilkan pratinjau,
  tombol hapus membersihkannya.
- `test/migration_v26_test.dart` — database v25 naik ke v26, produk lama utuh,
  kolom foto bisa diisi di kedua tabel.
- `flutter analyze` bersih dan seluruh test lulus.
