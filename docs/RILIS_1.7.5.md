# BonInv 1.7.5 — Catatan Rilis

Rilis ini merapikan tampilan dan pengalaman pakai, terutama POS dan tema gelap.
Tidak ada perubahan skema database; data lama, backup, dan file shift tetap bisa
dibuka.

## Yang berubah

### POS

- Panel keranjang jadi satu kolom yang jelas dengan header, daftar item, total di
  bawah, dan tombol **Bayar** lebar penuh.
- Kartu produk, kontrol keranjang, dan dialog pembayaran dirapikan. Dialog
  pembayaran punya batas lebar dan tombol yang jelas.
- Ada pintasan papan ketik di POS dan formulir.
- Input rupiah memakai pemisah ribuan saat diketik.
- Satuan resep dan petunjuk foto produk di formulir produk diperbaiki.
- Banner POS yang ganda dihapus.

### Tampilan dan tema

- Warna semantik (aman, perhatian, bahaya) lewat token tema di
  `lib/themes/app_colors.dart`.
- Kontras mode gelap diperbaiki; teks dan label formulir tetap terbaca.
- Tombol nonaktif terlihat nonaktif, dan ukuran teks minimum diterapkan.
- Sidebar dikelompokkan per bagian dan bisa digulir, jadi semua menu tetap
  terjangkau di layar 1366×768.
- Top bar menampilkan nama toko dan peran perangkat.

### Teks

- Beberapa teks POS, pengeluaran, produk, dan pengaturan dipindah ke l10n
  (Indonesia dan Inggris).
