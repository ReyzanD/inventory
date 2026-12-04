# Cara Install BonInv di Komputer (Windows)

BonInv untuk Windows dipasang lewat **wizard installer** (`BonInv-1.0.0-windows-setup.exe`).
Fungsinya sama dengan versi Android: pemilik mengatur stok dan produk, kasir
menjual. Data disimpan di komputer, tanpa internet dan tanpa akun.

## Yang dibutuhkan

- Windows 10 atau Windows 11, 64-bit
- Tidak perlu internet, tidak perlu akun

## Langkah instalasi

1. Klik dua kali `BonInv-1.0.0-windows-setup.exe`.
2. Kalau muncul **Windows protected your PC**, tekan **More info** lalu
   **Run anyway** (installer tidak ditandatangani sertifikat komersial).
3. Ikuti wizard:
   - **Selamat datang** → **Next**
   - **Panduan Pengguna** — halaman ringkasan pemakaian, bisa langsung dibaca
   - **Pilih folder instalasi** — bawaan `C:\Program Files\BonInv` (atau folder
     pengguna bila tidak memakai hak administrator)
   - **Ikon tambahan** — centang *Create a desktop shortcut* bila ingin pintasan
   - **Install**
   - **Finish** — centang *Launch BonInv* untuk langsung membuka aplikasi
4. Ikon **BonInv** tersedia di Start Menu (dan desktop bila dicentang).

Saat dibuka, BonInv menampilkan splash (layar pembuka) sebentar, lalu masuk ke
dashboard.

## Setelah instalasi

Buka **Pengaturan → Peran Perangkat**:

- Komputer pemilik → peran **Pemilik**
- Komputer kasir → peran **Kasir**

Isi **Nama Toko** dan **Nama Kasir**, lalu tekan **ikon simpan** di kanan atas.
Pengaturan tidak tersimpan otomatis.

Langkah pemakaian lengkap ada di `docs\PANDUAN_PENGGUNA.md` di folder instalasi.

## Menghapus (uninstall)

**Settings → Apps → Installed apps → BonInv → Uninstall**, atau lewat
**Start Menu → BonInv → Uninstall**.

Data toko disimpan terpisah di `%APPDATA%\com.bonanno.boninv` dan **tidak**
dihapus saat uninstall, jadi memasang ulang akan memakai data yang sama. Hapus
folder itu secara manual hanya bila data benar-benar ingin dibuang.

## Catatan khusus desktop

- **Pertukaran data tetap lewat file.** File `data_toko_....json` dan
  `shift_....json` dikirim lewat email, WhatsApp Web, atau Google Drive, lalu
  dibuka dengan tombol **Pilih File** di menu **Data Toko** / **Impor Transaksi
  Kasir**.
- **Scan barcode tidak tersedia di desktop.** Masukkan kode barang secara manual.
- Lakukan **Pengaturan → Backup & Restore → Export Data** secara rutin.

## Update ke versi berikutnya

Jalankan installer versi baru; folder instalasi yang sama akan ditimpa dan data
toko tetap. Tutup aplikasi sebelum memasang versi baru.

## Catatan untuk membangun installer

- Pakai **Flutter 3.44.9** untuk `flutter build windows --release`. Versi ini yang
dipakai membuat rilis dan dikunci di `.github/workflows/ci.yml`; Flutter 3.50
ke atas mendeprekasi `package:flutter/material.dart` sehingga `flutter analyze`
gagal.
- **`installer/windows/Indonesian.isl` ikut disimpan di repo.** Inno Setup tidak
menyertakan terjemahan Bahasa Indonesia, jadi `BonInv.iss` membacanya dari
folder itu (`MessagesFile: "{#SourcePath}\Indonesian.isl"`). Kalau berkas ini
hilang, compiler akan berhenti dengan pesan *Couldn't open include file ...
Indonesian.isl*.

## Versi

- Aplikasi: **BonInv 1.0.0**
- Platform: Windows x64
- Application ID: `com.bonanno.boninv`
- Dibuat: Desember 2026
