# Cara Install BonInv di Komputer (Linux)

BonInv juga tersedia sebagai aplikasi desktop Linux. Fungsinya sama dengan versi
Android: pemilik mengatur stok dan produk, kasir menjual. Data disimpan di
komputer, tanpa internet dan tanpa akun.

## Pilihan paket

| File | Untuk apa |
|---|---|
| `BonInv-1.0.0-linux-installer.run` | **Disarankan.** Installer dengan wizard: memilih folder, membuat ikon menu, bisa di-uninstall. |
| `BonInv-1.0.0-linux-x64.tar.gz` | Versi portabel. Ekstrak lalu jalankan tanpa instalasi. |

Keduanya berisi aplikasi yang sama.

## Cara 1 — lewat installer (disarankan)

1. Beri izin jalan pada file installer (sekali saja):

   ```bash
   chmod +x BonInv-1.0.0-linux-installer.run
   ```

2. Jalankan:

   ```bash
   ./BonInv-1.0.0-linux-installer.run
   ```

   Atau klik dua kali filenya, lalu pilih **Run**.

3. Ikuti wizard:
   - **Selamat datang** → **Lanjut**
   - **Pilih folder instalasi** — bawaan `~/.local/share/`, aplikasi dipasang di
     subfolder `BonInv`
   - **Pilihan instalasi** — centang ikon menu aplikasi, pintasan desktop, dan
     jalankan setelah selesai
   - Progres penyalinan berjalan otomatis
   - **Selesai** — aplikasi bisa langsung dibuka

4. Buka lewat ikon **BonInv** di menu aplikasi.

Installer tidak perlu akses administrator: semua dipasang di folder pengguna.
Kalau mau memasang untuk semua pengguna, jalankan dengan `sudo` dan pilih folder
seperti `/opt`.

### Menghapus (uninstall)

Di folder instalasi ada `uninstall.sh`:

```bash
~/.local/share/BonInv/uninstall.sh
```

Wizard akan menanyakan apakah data toko (stok, produk, transaksi) ikut dihapus.
Pilih **Tidak** kalau berencana memasang ulang dan memakai data yang sama.

## Cara 2 — versi portabel (tanpa instalasi)

1. Ekstrak:

   ```bash
   tar -xzf BonInv-1.0.0-linux-x64.tar.gz
   ```

2. Jalankan:

   ```bash
   cd BonInv-1.0.0-linux-x64
   ./app/boninv
   ```

Jangan memisahkan berkas `boninv` dari folder `data/` dan `lib/` — aplikasi tidak
akan jalan kalau dipisah.

## Yang dibutuhkan

- Linux 64-bit (x86_64), Ubuntu 20.04 / 22.04 / 24.04 atau distro setara
- Desktop GTK 3 (GNOME, XFCE, KDE — hampir semua distro sudah punya)
- `zenity` untuk tampilan wizard grafis (bawaan GNOME/Ubuntu). Tanpa itu installer
  tetap jalan lewat pertanyaan di terminal.
- Tidak perlu internet, tidak perlu akun

Kalau ada pesan library kurang:

```bash
sudo apt install libgtk-3-0
```

## Setelah aplikasi terbuka

Saat dibuka, BonInv menampilkan splash (layar pembuka) sebentar, lalu masuk ke
dashboard. Buka **Pengaturan → Peran Perangkat**:

- Komputer pemilik → peran **Pemilik**
- Komputer kasir → peran **Kasir**

Isi **Nama Toko** dan **Nama Kasir**, lalu tekan **ikon simpan** di kanan atas.
Pengaturan tidak tersimpan otomatis.

Langkah pemakaian lengkap ada di `PANDUAN_PENGGUNA.md`.

## Catatan khusus desktop

- **Pertukaran data tetap lewat file.** File `data_toko_....json` dan
  `shift_....json` dikirim lewat email, WhatsApp Web, atau Google Drive, lalu
  dibuka dengan tombol **Pilih File** di menu **Data Toko** / **Impor Transaksi
  Kasir**.
- **Scan barcode tidak tersedia di desktop.** Fitur kamera hanya ada di HP;
  di komputer masukkan kode barang secara manual.
- **Database** tersimpan di `~/.local/share/com.bonanno.boninv/`. Jangan dihapus.
  Tetap lakukan **Pengaturan → Backup & Restore → Export Data** secara rutin ke
  Google Drive.

## Update ke versi berikutnya

Jalankan installer versi baru dan pilih folder instalasi yang sama; berkas lama
ditimpa, data toko tetap. Atau, untuk versi portabel, ekstrak ke folder baru —
data tetap terbaca karena disimpan di folder data aplikasi.

## Jika ada masalah

| Gejala | Penyebab | Solusi |
|---|---|---|
| `Permission denied` | Berkas belum bisa dieksekusi | `chmod +x BonInv-1.0.0-linux-installer.run` atau `chmod +x app/boninv` |
| Wizard tidak muncul, hanya teks di terminal | `zenity` belum terpasang / tidak ada sesi grafis | `sudo apt install zenity`, atau ikuti pertanyaan di terminal |
| Gagal membuka jendela, pesan GTK | GTK 3 belum terpasang | `sudo apt install libgtk-3-0` |
| Ikon menu tidak muncul | Cache menu belum diperbarui | Logout lalu login, atau jalankan `update-desktop-database ~/.local/share/applications` |
| Aplikasi tidak mau terbuka | Paket diekstrak sebagian | Unduh ulang installer / ekstrak ulang seluruh isi `.tar.gz` |

## Versi

- Aplikasi: **BonInv 1.0.0**
- Platform: Linux x86_64
- Application ID: `com.bonanno.boninv`
- Dibuat: Desember 2026
