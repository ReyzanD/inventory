# Cara Install BonInv di Komputer (Windows)

BonInv untuk Windows dipasang lewat **wizard installer** (`BonInv-1.2.0-windows-setup.exe`).
Fungsinya sama dengan versi Android: pemilik mengatur stok dan produk, kasir
menjual. Data disimpan di komputer, tanpa internet dan tanpa akun.

## Yang dibutuhkan

- Windows 10 atau Windows 11, 64-bit
- Tidak perlu internet, tidak perlu akun

## Kalau muncul "VCRUNTIME140_1.dll was not found"

Pesan ini berarti komputer belum punya **Microsoft Visual C++ 2015-2022
Redistributable (x64)** yang dipakai BonInv; Windows tidak menyertakannya.
Muncul paling sering tepat setelah wizard selesai, saat BonInv pertama kali
dicoba dibuka.

- **Installer terbaru sudah membawa `vc_redist.x64.exe` dan memasangnya sendiri**
  saat instalasi. Windows akan meminta izin administrator (UAC) untuk langkah
  ini - tekan **Yes**.
- Kalau izin itu ditolak, wizard akan menampilkan pesan berisi nama dan versi
  komponen yang harus dipasang. Pasang **Microsoft Visual C++ 2015-2022
  Redistributable (x64)** (<https://aka.ms/vs/17/release/vc_redist.x64.exe>),
  lalu jalankan installer BonInv lagi.
- Sudah dipasang tetapi BonInv tetap gagal? Restart komputer (pemasangan
  runtime kadang meminta restart), lalu buka BonInv dari ikon Start Menu - tidak
  perlu memasang ulang aplikasinya.

## Langkah instalasi

1. Klik dua kali `BonInv-1.2.0-windows-setup.exe`.
2. Kalau muncul **Windows protected your PC**, tekan **More info** lalu
   **Run anyway** (installer tidak ditandatangani sertifikat komersial).
3. Ikuti wizard:
   - **Selamat datang** → **Next**
   - **Panduan Singkat** — halaman teks ringkasan pemakaian, bisa langsung dibaca
   - **Pilih folder instalasi** — bawaan `C:\Program Files\BonInv` (atau folder
     pengguna bila tidak memakai hak administrator)
   - **Ikon tambahan** — centang *Create a desktop shortcut* bila ingin pintasan
   - **Install**
   - **Finish** — centang *Launch BonInv* untuk langsung membuka aplikasi
4. Ikon **BonInv** dan **Panduan Pengguna** tersedia di Start Menu (ikon
   aplikasi juga di desktop bila dicentang). Ikon panduan membuka file HTML di
   browser.

Saat dibuka, BonInv menampilkan splash (layar pembuka) sebentar, lalu masuk ke
dashboard.

## Setelah instalasi

Buka **Pengaturan → Peran Perangkat**:

- Komputer pemilik → peran **Pemilik**
- Komputer kasir → peran **Kasir**

Isi **Nama Toko** dan **Nama Kasir**. Pengaturan sederhana tersimpan otomatis;
perubahan **Peran** dan **PIN** meminta konfirmasi lebih dulu.

Saat pertama dibuka, BonInv menampilkan wizard singkat (peran, nama toko, nama
kasir, PIN opsional). Wizard tidak muncul lagi setelah selesai atau dilewati.

Langkah pemakaian lengkap ada di `docs\PANDUAN_PENGGUNA.html` di folder
instalasi (buka dengan browser), atau lewat ikon **Panduan Pengguna** di Start
Menu. Versi Markdown tetap disimpan di `docs\PANDUAN_PENGGUNA.md`.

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

- **Runtime VC++ diperiksa dan dipasang oleh wizard, bukan disalin ke folder
  aplikasi.** Bagian `[Code]` di `BonInv.iss` mengecek registry
  `HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64` (harus versi
  **14.20+**, karena `vcruntime140_1.dll` baru ada sejak versi itu) atau
  keberadaan `vcruntime140_1.dll` di System32. Bila belum ada, wizard
  mengekstrak `vc_redist.x64.exe` yang dibungkus ke setup (`Flags: dontcopy`)
  dan menjalankannya senyap (`/install /quiet /norestart`, dengan UAC bila
  setup tidak berjalan sebagai admin). Bila itu tetap gagal, muncul pesan yang
  menyebutkan versi yang dibutuhkan beserta tautan unduhannya.
- **`installer/windows/vc_redist.x64.exe` tidak disimpan di repo.** CI
  mengunduhnya dari <https://aka.ms/vs/17/release/vc_redist.x64.exe> sebelum
  `iscc`. Untuk build lokal, unduh berkas itu ke `installer\windows\` lebih
  dulu; tanpa berkas tersebut setup tetap bisa dibuat (`skipifsourcedoesntexist`),
  tetapi wizard hanya bisa menampilkan pesan tanpa bisa memasangnya otomatis.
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

- Aplikasi: **BonInv 1.2.0**
- Platform: Windows x64
- Application ID: `com.bonanno.boninv`
- Dibuat: Desember 2026
