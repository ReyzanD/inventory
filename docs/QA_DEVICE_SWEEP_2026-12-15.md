# QA Sweep Perangkat Android — 15 Desember 2026

Pengecekan langsung semua layar dan alur utama BonInv di perangkat ADB.

- Perangkat: Redmi 22101316G (`orsspz7tfybmfmjb`), Android 14, 1080×2400
- Aplikasi: `com.bonanno.boninv` v1.7.3+13 (skema database 26)
- Metode: alur nyata lewat UI (data benar-benar dibuat lewat aplikasi), dump
  `uiautomator`, tangkapan layar, dan pantauan logcat (`E flutter` /
  `EXCEPTION CAUGHT`).
- Artefak sementara: `/tmp/opencode/boninv-verify/` (`drive.py`, tangkapan layar
  `00_launch.png`–`269_*`, salinan DB `db.sqlite`–`db11.sqlite`).
  Folder ini sementara; tangkapan layar yang dirujuk di bawah ada di sana.

## Ringkasan status

- Sebagian besar alur inti berjalan tanpa error Flutter: inventori, resep,
  produk, varian, add-on, penjualan, void/refund, shift, laporan keuangan,
  backup, peran kasir, PIN.
- Ditemukan 1 layar merah fatal yang belum bisa direproduksi, beberapa bug
  fungsional, celah lokalisasi, dan masalah tata letak/teks.
- Pengecekan yang belum selesai ada di bagian akhir.

---

## Bug terkonfirmasi

### Fungsional

1. **Dashboard "Ekspor PDF" tidak melakukan apa-apa.**
   - PDF dibuat di memori, tetapi `savePdf()` di
     `lib/screens/pdf_report_generator.dart` hanya memanggil
     `LoggingService.info`; tidak ada file yang disimpan atau dibagikan.
   - Tombol di `lib/screens/dashboard_screen.dart` memanggil jalur itu.
   - Ekspor PDF dari Laporan Keuangan sudah benar (memunculkan pratinjau cetak
     Android).

2. **Toolbar POS meluap ke kanan ±95 px di lebar HP.**
   - Tujuh aksi terpotong; tombol terakhir **"Opsi Lainnya"** hanya terlihat
     selebar 46 px dan tidak bisa ditekan (tidak membuka menu di potret).
   - Di lanskap menu terbuka dan berisi: Perbarui Produk, Sinkronkan dengan
     Inventori (berhasil), Hapus Semua Produk (dialog konfirmasi terbuka;
     dibatalkan).
   - Toolbar **Produk** juga meluap ±30 px; tombol "Tambah Produk" terpotong.

3. **Mode lanskap di HP merusak tata letak POS.**
   - Pada lebar ≥800 px aplikasi beralih ke kerangka desktop: judul menjadi
     `"Siste..."`, muncul garis `BOTTOM OVERFLOWED BY 14 PIXELS`, teks
     `"Batasan tata letak tidak valid"`, dan ikon header menumpuk dengan teks
     status/akun.
   - Rotasi layar aktif, jadi pengguna HP bisa masuk ke kondisi ini.

4. **Layar merah fatal saat menyimpan referensi Transfer (belum direproduksi).**
   - Setelah menyimpan pembayaran Transfer dengan referensi `TRF-001`, muncul
     assertion Flutter:
     `'package:flutter/src/widgets/framework.dart': Failed assertion: line 6268 pos 12: '_dependents.isEmpty': is not true.`
   - Transaksi tetap tersimpan (Rp 10.000, Transfer, `TRF-001`). Percobaan ulang
     dengan referensi kosong berhasil. Stack trace hilang karena buffer logcat
     berputar; buffer sudah diperbesar ke 16 MB tetapi belum diuji ulang.

### Lokalisasi (UI Indonesia menampilkan teks Inggris)

5. Dialog varian dan add-on POS: `Select Variant`, `Cancel`,
   `Select Add-ons`, `Confirm`.
6. Dialog struk transaksi: `Transaction Completed`, `Items:`, `Close`,
   `Undo Transaction`. Tombol Cetak struk / Cetak Bluetooth / Bagikan struk
   sudah Indonesia.
7. Dialog konfirmasi Reset: `Are you sure you want to reset all settings to
   default values?` (tombol sudah benar).
8. Judul snackbar sukses `Success` saat sinkronisasi POS.
9. Lembar Inventory Cost Tracking (Detail Biaya): `Period/Month`, `Total Cost`,
   `Average`, `Monthly Cost`.
10. Notifikasi stok rendah: `Low Stock Alert / ... has low stock`.
11. Form tambah stok: label checkbox `Record as Expense`.

### Konten dan tampilan

12. **Satuan `pieces` mentah** di UI Indonesia — "98.00 pieces",
    "Rp 500/pieces", "1.00 pieces" pada inventori, stock opname, limbah, dan
    pemilih bahan supplier.
13. **Dialog refund menggandakan akhiran varian**: `Es Kopi Susu (Ice) (Ice)`.
14. **Dialog edit add-on terpotong** — judul "Komponen Terpilih" tertutup
    tombol Batal/Perbarui (dialog tidak bisa digulir).
15. **Kolom harga di form edit menampilkan desimal mentah** — `5000.0`.
16. **Salah ketik** di form item inventori:
    `"Ototomatis buat catatan pengeluaran..."` (seharusnya "Otomatis").
17. **Label "Diciutkan"** di kartu riwayat shift terasa janggal untuk status
    lipat kartu (kemungkinan maksudnya "Ciutkan"/"Ringkas").
18. **"Cetak struk" membuka pratinjau cetak Android dengan ukuran A4**, bukan
    ukuran struk/thermal. Perlu dicek apakah ini perilaku yang diinginkan
    sebelum jalur Bluetooth diuji penuh.

---

## Yang sudah diverifikasi berjalan

- **Inventori**: tambah/edit item (validasi nama kosong muncul), tambah stok
  dengan pengeluaran, stock opname (selisih -Rp 250), catat limbah (Cup 1
  rusak), supplier edit, pengurangan stok resep/varian/add-on dengan konversi
  satuan.
- **Produk**: produk dengan resep, varian Hot/Ice (+Rp 2.000), add-on Extra
  Shot (+Rp 5.000, 9 g Kopi), layar edit, arsip → pulihkan, tabel dengan geser
  horizontal.
- **POS**: penjualan varian + add-on, item manual, Tahan Bill / Bill Terbuka,
  preset diskon 10% (Rp 27.000), pembayaran tunai & transfer dengan referensi,
  daftar transaksi, void (stok kembali), refund qty 1 (stok kembali, nominal
  Rp 32.000), pengeluaran manual Bensin Motor (Rp 20.000).
- **Shift**: mulai dengan modal awal, tutup shift dengan kas dihitung, selisih
  -Rp 10.000, riwayat shift, laporan JSON pending.
- **Ekspor**: transaksi POS CSV (7 baris tersimpan di Download, header dan
  nilai benar), PDF struk dibagikan (`struk_...pdf`), Data untuk Kasir JSON,
  laporan keuangan CSV & PDF.
- **Keuangan**: dashboard, kartu KPI, laporan, tambah pengeluaran (Gas LPG
  Rp 35.000), filter tanggal.
- **Pengaturan**: ganti bahasa, tema, target keuntungan, buat preset diskon,
  lebar kertas 58/80 mm, backup otomatis + interval 3 hari, QRIS picker
  terbuka, printer Bluetooth tertampil, buat PIN + kode pemulihan, reset
  dialog (dibatalkan), backup zip terbentuk
  (`BonInv-backup-20261215-1708.zip`, manifest format 1, skema 26, versi
  1.7.3).
- **Peran kasir**: drawer kasir menyusut ke POS/Stok/Data Toko/Riwayat
  Transaksi/Tutup Kasir; Stok dan Data Toko tampil; kembali ke Pemilik meminta
  PIN; PIN salah ditolak ("PIN salah. Coba lagi."), PIN benar kembali ke
  Pemilik.
- **Notifikasi**: daftar, tandai semua dibaca, ketuk notifikasi membuka
  inventori.
- **Layar lain**: Dashboard, Riwayat Transaksi + detail, Analisis Penjualan,
  Shopping List, daftar/detail Supplier, Produk, Pengaturan semua bagian.
- **Barcode scanner** tidak aktif di build ini (`FLAVOR_PRO=false`), jadi tidak
  berlaku.

---

## Belum dicek / tindak lanjut

- Restore backup sungguhan dari `BonInv-backup-20261215-1708.zip` (dipentaskan
  lalu diterapkan saat peluncuran ulang).
- Impor Transaksi Kasir: pratinjau dan penerapan `shift_20261215_1654.json`.
- Pilih gambar QRIS benar-benar tersimpan dan tampil; uji cetak printer;
  tombol "Lupakan" printer (fisik Bluetooth ditunda).
- Alur "Lupa PIN?" dengan kode pemulihan `862S-TNQL-MDH6`.
- Hapus permanen produk yang diarsipkan (dialog; saat ini belum dicoba).
- Edit/hapus pengeluaran di layar Pengeluaran; layar detail KPI; layar Restock
  Suggestions; tangkapan layar Detail Biaya; cek ulang total pengeluaran di
  laporan.
- Terapkan "Reset ke Default" sungguhan (pastikan dulu cakupannya sebelum
  dijalankan; salinan DB sudah ada).
- Sapuan logcat akhir dan laporan konsolidasi.
- Catatan sesi: perangkat sempat putus dari ADB lalu tersambung lagi setelah
  `adb kill-server`/`start-server`; aplikasi tetap berjalan. Saat ini perangkat
  berada di pratinjau cetak Android ("Simpan sebagai PDF") dari tombol
  "Cetak struk".
