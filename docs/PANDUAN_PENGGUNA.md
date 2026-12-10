# Panduan Pengguna BonInv

BonInv dipakai oleh dua orang di dua HP:

- **Pemilik** mengatur stok, produk, dan melihat laporan.
- **Kasir** hanya menjual dan mengirim laporan shift ke pemilik.

Aplikasi yang sama dipasang di kedua HP. Bedanya hanya pada **Peran Perangkat** di
menu Pengaturan. Tidak ada akun, tidak perlu internet, dan data disimpan di HP
masing-masing.

Kedua HP bertukar data lewat **file** yang dikirim dengan WhatsApp, email, atau
Google Drive:

| Dari | Ke | File |
|---|---|---|
| Pemilik | Kasir | `data_toko_....json` (produk + stok) |
| Kasir | Pemilik | `shift_....json` (daftar transaksi) |

---

## 1. Instalasi

1. Kirim file APK BonInv ke HP (WhatsApp, kabel USB, atau Google Drive).
2. Buka file APK tersebut.
3. Jika muncul peringatan, izinkan **Instal aplikasi tidak dikenal** untuk
   aplikasi yang membuka file itu (WhatsApp / Files / Chrome).
4. Selesai. Ikon **BonInv** muncul di layar utama.

Pasang di **kedua HP**. Untuk update di kemudian hari, pasang APK versi baru di
atas aplikasi lama — data tidak hilang.

---

## 2. Menyiapkan HP Pemilik

Buka BonInv, lalu masuk ke **Pengaturan → Peran Perangkat**.

1. **Peran** → pilih **Pemilik**.
2. **Nama Toko / Kafe** → contoh: `Kopi Senja`. Nama ini muncul di laporan.
3. **Nama Kasir** → nama orang yang memakai HP kasir, contoh: `Rina`.
4. **PIN Pemilik (opsional)** → 4 angka, contoh `1234`. PIN diminta saat HP kasir
   dikembalikan ke mode pemilik.
5. Tekan **ikon simpan** di kanan atas (atau tombol Simpan di bawah).

> **Penting:** perubahan di Pengaturan tidak tersimpan otomatis. Selalu tekan
> ikon simpan sebelum keluar dari halaman.

---

## 3. Mengisi Bahan / Stok (Pemilik)

Menu **Inventori**.

1. Tekan tombol tambah, isi:
   - **Nama barang** — contoh `Biji Kopi`
   - **Jumlah** — contoh `10`
   - **Satuan** — contoh `kg`
   - Kategori, batas stok minimum, dan tanggal kedaluwarsa bila perlu.
2. Simpan. Ulangi untuk semua bahan (susu, gula, cup, dll).

Untuk menambah stok barang yang sudah ada, buka barangnya lalu gunakan
**Tambah Stok**. Jangan membuat barang baru dengan nama yang sama.

**Harga beli / modal** hanya terlihat di HP pemilik. Kasir tidak bisa melihat
harga modal maupun mengubah stok.

---

## 4. Mengisi Produk Jual (Pemilik)

Menu **Produk**.

1. Tekan tambah, isi:
   - **Nama produk** — contoh `Espresso`
   - **Harga jual** — contoh `18000`
   - **Komponen** — pilih bahan dan jumlah yang dipakai per porsi, contoh
     `Biji Kopi` sebanyak `0.02 kg`.
2. Simpan.

Komponen inilah yang membuat stok berkurang otomatis setiap ada penjualan. Kalau
produk tidak punya komponen, stok bahan tidak akan berkurang.

Varian (misalnya *Panas / Dingin*) dan tambahan (*add-on*) boleh dikosongkan.

---

## 5. Mengirim Data Toko ke Kasir

Di HP pemilik: menu **Data untuk Kasir**.

1. Pastikan jumlah **Bahan / stok** dan **Produk jual** sudah benar.
2. Tekan **Bagikan Data Toko**.
3. Pilih cara mengirim (WhatsApp ke nomor kasir, email, atau simpan ke Drive).

Di HP kasir:

1. Terima file `data_toko_....json` tersebut.
2. Buka BonInv → menu **Data Toko**.
3. Tekan **Pilih File dari Pemilik**, pilih file tadi.
4. Muncul konfirmasi, contoh: *Data toko diterima: 1 bahan, 1 produk.*

Setelah itu daftar produk langsung muncul di menu **POS** kasir, dan menu **Stok**
menampilkan sisa stok (hanya bisa dilihat, tidak bisa diubah).

> Mengirim ulang data toko aman: stok yang sudah ada di HP kasir **tidak
> ditimpa**, jadi barang yang sudah terjual tidak kembali ke gudang.

---

## 6. Menyiapkan HP Kasir

Di HP kasir, buka **Pengaturan → Peran Perangkat**:

1. **Peran** → pilih **Kasir**.
2. **Nama Toko** dan **Nama Kasir** diisi sama seperti di HP pemilik (nama kasir
   akan tercetak di laporan shift).
3. Tekan ikon simpan.

Setelah mode kasir aktif, menu yang tersedia hanya:

**POS · Stok · Data Toko · Riwayat Transaksi · Tutup Kasir**

Kasir tidak bisa membuka Inventori, Produk, Pengeluaran, atau laporan keuangan.

---

## 7. Kasir Menjual

Menu **POS**.

1. Ketuk produk untuk memasukkannya ke keranjang. Ketuk lagi untuk menambah
   jumlah; gunakan ikon hapus untuk membatalkan satu item.
2. Periksa total di keranjang.
3. Tekan tombol bayar, lalu pilih metode: **Tunai**, **Kartu**, **Transfer**,
   **E-Wallet**, atau **Lainnya**.
4. Masukkan uang yang diterima bila tunai; kembalian dihitung otomatis.
5. Selesaikan transaksi. Struk dapat ditampilkan/dibagikan ke pembeli.
6. Stok bahan langsung berkurang sesuai komponen produk. Cek di menu **Stok**.

Riwayat penjualan shift bisa dilihat kapan saja di menu **Riwayat Transaksi**.

---

## 8. Tutup Kasir (Akhir Shift)

Menu **Tutup Kasir**.

1. Periksa ringkasan: jumlah **Transaksi**, **Item terjual**, dan
   **Total penjualan shift**.
2. Tekan **Bagikan Laporan Shift**.
3. Kirim file `shift_....json` ke pemilik (WhatsApp / email / Drive).
4. Setelah file terkirim, muncul pertanyaan *Tandai shift ini selesai?*
   - **Tutup Shift** — transaksi berikutnya dihitung sebagai shift baru.
   - **Nanti** — shift tetap berjalan; transaksi masih ikut shift ini.

> Kirim laporan **sebelum** menutup shift. Kalau lupa, transaksi tetap tersimpan
> dan bisa dibagikan lagi dari menu Tutup Kasir selama shift belum ditutup.

---

## 9. Pemilik Menerima Laporan Shift

Di HP pemilik: menu **Impor Transaksi Kasir**.

1. Tekan **Pilih File Laporan Shift**, pilih file `shift_....json` dari kasir.
2. Periksa pratinjau: daftar transaksi, item, dan total.
3. Tekan **Impor**.
4. Muncul konfirmasi, contoh: *1 transaksi diimpor.*

Setelah impor:

- Transaksi masuk ke **Riwayat Transaksi** / **Daftar Transaksi POS**.
- Stok bahan di HP pemilik berkurang sesuai penjualan kasir.
- **Laporan dan dashboard pemilik ikut terisi.**

Mengimpor file yang sama dua kali aman — transaksi yang sudah ada dilewati dan
dilaporkan sebagai *dilewati (sudah ada)*; stok tidak berkurang dua kali.

---

## 10. Mengembalikan HP ke Mode Pemilik

Kalau HP kasir harus dipakai pemilik (misalnya toko tutup atau kasir pulang):

1. Buka menu **Tutup Kasir**.
2. Tekan **Kembali ke Mode Pemilik**.
3. Masukkan **PIN Pemilik** yang dibuat di langkah 2 (kalau PIN kosong, cukup
   konfirmasi).

Semua menu pemilik akan terbuka kembali.

---

## 11. Backup Data (Sangat Disarankan)

Data hanya ada di HP. Lakukan backup rutin, minimal seminggu sekali, dan sebelum
mengganti HP.

1. **Pengaturan → Backup & Restore**.
2. Tekan **Buat File Backup**, lalu pilih **Simpan File** atau **Bagikan**.
   Simpan ke Google Drive, kirim ke diri sendiri lewat WhatsApp, atau simpan di
   komputer. Di komputer (Windows/Linux/macOS), file backup langsung tersimpan
   di folder **Download**.
3. Untuk memulihkan: tekan **Pilih File Backup**, pilih file `.zip` yang pernah
   dibuat, lalu konfirmasi. Tutup dan buka kembali BonInv — data baru dipakai
   setelah aplikasi dibuka ulang.

Backup berisi **seluruh** database (stok, produk, transaksi, pengeluaran) dan
pengaturan aplikasi (nama toko, peran, PIN, target). Ini berbeda dari file
handoff: `data_toko` dan `shift` hanya untuk pertukaran antara pemilik dan kasir.

**Backup otomatis** (Pengaturan → Backup Otomatis) membuat salinan di folder
aplikasi saat aplikasi dibuka, sesuai interval yang dipilih. Salinan ini
melindungi dari database rusak di perangkat yang sama; tetap buat file backup
manual dan simpan di luar HP.

Sebelum restore, aplikasi otomatis menyimpan salinan pengaman database saat ini.

---

## 12. Rutinitas Harian

**Pemilik, pagi:**
- [ ] Update stok masuk (**Inventori → Tambah Stok**).
- [ ] Tambah produk baru bila ada menu baru.
- [ ] **Data untuk Kasir → Bagikan Data Toko** dan kirim ke kasir.

**Kasir, sepanjang hari:**
- [ ] Jual lewat **POS**.
- [ ] Cek sisa stok di menu **Stok**; kabari pemilik kalau menipis.

**Kasir, tutup toko:**
- [ ] **Tutup Kasir → Bagikan Laporan Shift** ke pemilik.
- [ ] Tekan **Tutup Shift** setelah file terkirim.

**Pemilik, malam:**
- [ ] **Impor Transaksi Kasir**, pilih file shift.
- [ ] Periksa laporan penjualan dan sisa stok.

---

## 13. Jika Ada Masalah

**Produk tidak muncul di POS kasir**
Kasir belum mengimpor data toko, atau file yang dipilih bukan `data_toko`. Minta
pemilik membagikan ulang dari menu **Data untuk Kasir**.

**Stok kasir tidak berkurang setelah penjualan**
Produk tersebut belum punya komponen bahan. Perbaiki di menu **Produk** (tambah
komponen dan jumlah pemakaian), lalu bagikan ulang data toko.

**Stok pemilik tidak berkurang setelah impor shift**
File shift sudah pernah diimpor (transaksi dilewati), atau file yang dipilih
bukan laporan shift. Cek pesan konfirmasi setelah impor.

**Perubahan di Pengaturan hilang**
Pengaturan harus disimpan dengan menekan **ikon simpan**. Ulangi perubahan lalu
simpan.

**File tidak bisa dibuka di HP kasir**
Simpan file ke **Downloads** atau buka langsung dari WhatsApp, jangan dari folder
`Android/data` (folder itu disembunyikan Android 11 ke atas).

**Lupa PIN pemilik**
PIN hanya tersimpan di HP tersebut dan tidak bisa dilihat lagi. Selama HP masih
di mode pemilik, PIN bisa diganti lewat **Pengaturan → Peran Perangkat**. Tapi
kalau HP sudah di mode kasir dan PIN lupa, aplikasi tidak bisa kembali ke mode
pemilik — satu-satunya jalan adalah menghapus data aplikasi atau memasang ulang,
dan data di HP itu hilang.

Jadi: **catat PIN pemilik** di tempat aman. Kalau tidak butuh pembatasan, kosongkan
saja kolom PIN supaya kasir bisa kembali ke mode pemilik dengan konfirmasi biasa.
