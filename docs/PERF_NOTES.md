# Catatan Performa

Semua angka di bawah berasal dari pengukuran nyata yang dijalankan di mesin
pengembangan (Linux, `flutter test`), bukan perkiraan.

Cara mengukur: `flutter test test/perf_startup_test.dart`. Tes itu memakai
layanan palsu (tanpa database) untuk mengisolasi biaya logika provider:

- 500 bahan inventori, 100 produk.
- Stopwatch per tahap, satu kali jalan.

Hasil terakhir:

| Tahap | Waktu |
| --- | --- |
| Muat pertama (database palsu) | 7 ms |
| Muat berikutnya (cache) | 0 ms |
| Hitung peringatan (`checkNotifications`) | 35 ms |
| Jumlah peringatan hasil hitung | 350 |

Tes ini tidak mengukur startup aplikasi di perangkat. Angka startup butuh
profiler di perangkat dan belum diambil.

## Analisis penjualan (20.000 transaksi)

Cara mengukur: `RUN_PERF=1 flutter test test/analytics_perf_test.dart`. Tes itu
mengisi 20.000 transaksi (masing-masing satu baris barang) ke database SQLite
sementara, lalu mengukur satu panggilan
`SalesAnalyticsService.load()` untuk rentang 365 hari.

| Versi | Waktu |
| --- | --- |
| Versi pertama (muat semua transaksi dan barang ke Dart) | 347 ms |
| Versi sekarang (agregasi di SQLite) | 71 ms |

Perubahannya: total, penjualan per jam/hari, dan statistik produk dihitung
dengan `SUM(...) GROUP BY` di SQLite. Hanya transaksi yang punya refund yang
dibaca ulang, untuk mengoreksi jumlah dan margin barang yang dikembalikan.
Tes menuntut di bawah 200 ms; angka 71 ms berasal dari satu kali jalan di mesin
pengembangan, bukan rata-rata beberapa jalan.

## Perubahan yang memengaruhi kecepatan

1. **Hapus jeda buatan di provider inventori.** Versi lama menunda pengiriman
   data ke UI dengan `postFrameCallback` + timer 250 ms, dan memeriksa
   peringatan lewat timer 150 ms. Total jeda buatan sebelum daftar peringatan
   diperbarui: 400 ms. Sekarang provider mengirim perubahan langsung; hanya
   menunggu frame berjalan bila dipanggil di tengah build. Jeda itu hilang,
   tetapi angka 400 ms adalah nilai tetap dari kode lama, bukan hasil ukur
   perangkat.
2. **Satu sumber data inventori.** `riverpod_inventory_provider.dart`
   (duplikat 513 baris) dihapus. Dashboard tidak lagi memuat ulang notifikasi
   dari database tiap ada perubahan stok (timer 300 ms), karena layar dan POS
   kini memakai instance `InventoryProvider` yang sama.
3. **Startup.** Pengaturan dan versi aplikasi dimuat bersamaan dengan
   `Future.wait`. Inisialisasi layanan koneksi (plugin platform) tidak lagi
   menahan startup karena aplikasi bekerja offline.
4. **Grafik.** Label sumbu tidak lagi memakai `Transform.rotate` di dalam
   `LayoutBuilder`; rotasi ditangani `SideTitleWidget(angle:)` milik fl_chart.
   Ini menghapus satu sumber galat layout, bukan peningkatan kecepatan yang
   terukur.

## Catatan cache

`CacheService` adalah singleton dengan masa berlaku 5 menit. Muat kedua dari
cache selesai di bawah 1 ms pada benchmark di atas. Cache dibersihkan di
`setUp` beberapa tes karena kebocoran antar-tes (bukan masalah produksi).

## Pekerjaan yang belum diukur

- Waktu startup nyata di Windows/Android (butuh DevTools/profiler).
- Waktu render dashboard dengan data besar di perangkat.
