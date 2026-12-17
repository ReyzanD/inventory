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
> ikon simpan sebelum keluar dari halaman. Kalau mencoba keluar dengan perubahan
> yang belum disimpan, aplikasi bertanya dulu: **Batal / Buang / Simpan**.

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

### Supplier dan restock

Menu **Supplier** menyimpan daftar pemasok beserta kontaknya. Data ini ikut
terbawa saat backup database.

1. Tekan **Tambah Supplier**, isi nama (wajib) serta kontak/alamat bila ada.
2. Buka salah satu supplier, lalu tekan **Tambah Stok**.
3. Pilih barang, isi **jumlah** yang datang dan **harga beli per satuan**.
4. Biarkan **Catat sebagai pengeluaran** tercentang bila pembelian ini perlu
   masuk laporan keuangan, lalu tekan **Simpan Stok**.

Setelah disimpan: stok bertambah, **harga beli terakhir dipakai sebagai HPP
baru** (jadi laba dihitung dari harga terkini), barang terkait ke supplier itu,
riwayat stok mencatat *Restock dari <nama supplier>*, dan total belanja supplier
bertambah. Restock tanpa centang pengeluaran tetap menambah stok, hanya tidak
masuk laporan uang keluar.

Pemasok juga bisa dipilih langsung di form barang (**Supplier**) tanpa harus
restock; tabel inventori menampilkan namanya di bawah nama barang.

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

### Foto produk

Di form produk ada kartu **Foto produk**. Tekan **Pilih foto**, ambil gambar
dari penyimpanan HP, lalu simpan produk. Foto tampil di daftar produk dan di
kartu POS pada HP yang sama.

- Foto diperkecil otomatis ke sisi terpanjang 800 px (sekitar 60-120 KB), jadi
  tidak memenuhi penyimpanan.
- Tombol hapus (ikon tempat sampah) melepas foto dari produk.
- Foto **tidak ikut** file `data_toko`. Di HP kasir kartu produk tetap memakai
  ikon biasa. Kalau kasir perlu foto, pasang foto di HP itu juga.
- Menghapus atau mengarsipkan produk tidak menghapus berkas foto.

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

Perubahan **harga**, nama produk, dan produk yang **diarsipkan** pemilik ikut
terbawa di file data toko. File yang sama boleh diimpor berkali-kali.

Setelah impor, HP kasir mencatat **Data terakhir disinkronkan**. Kalau data
lebih tua dari batas jam di Pengaturan (bawaan 24 jam), muncul banner peringatan
di halaman utama dan di POS. Minta file baru dari pemilik saat banner muncul.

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

### Membatalkan (void) atau me-refund penjualan

Transaksi yang salah tidak perlu dihapus. Buka **Daftar Transaksi POS**, tekan
menu titik tiga pada transaksi, lalu pilih:

- **Void** — membatalkan seluruh penjualan. Barang kembali ke stok.
- **Refund** — mengembalikan sebagian barang. Pilih barang dan jumlahnya; hanya
  sisa yang belum di-refund yang bisa dipilih.

Isi **alasan** (pilih salah satu pilihan atau tulis sendiri), lalu tekan tombol
konfirmasi. Di HP kasir, pemilik harus memasukkan PIN lebih dulu.

Transaksi asli tetap tersimpan dengan tanda **VOID** atau **REFUND**, beserta
alasan, waktu, dan siapa yang melakukannya. Laporan, rekap shift, dan uang kas
seharusnya otomatis ikut menyesuaikan: refund tunai mengurangi uang di laci.

**Hapus permanen** tetap ada di menu yang sama, tetapi hanya untuk pemilik dan
butuh PIN. Pakai hanya untuk data uji, bukan untuk pembatalan biasa.

### Mencatat limbah (tumpah, kedaluwarsa, rusak)

Di menu **Stok**, tekan **Catat limbah**.

1. Pilih barang.
2. Isi jumlah yang terbuang.
3. Pilih alasan: **Tumpah**, **Kedaluwarsa**, **Rusak**, **Konsumsi staf**, atau
   **Lainnya**.
4. Tambahkan catatan bila perlu, lalu tekan **Simpan**.

Stok langsung berkurang. Harga pokok saat itu disalin ke catatan, jadi laporan
lama tidak berubah ketika harga bahan naik. Total limbah muncul sebagai baris
terpisah di **Laporan Laba Rugi**, tidak dicampur ke HPP penjualan.

Di HP kasir, tombol ini hanya bisa dipakai bila pemilik mengaktifkannya di
**Pengaturan**. Catatan limbah ikut terkirim di file shift dan diterapkan satu
kali di HP pemilik.

### Laporan

Menu **Laporan** punya dua tab:

- **Laporan Penjualan** — ringkasan hari ini (nilai penjualan, modal,
  pendapatan bersih, dan selisih dengan kemarin), daftar penjualan 7 hari
  sebelumnya yang ada transaksinya, lalu **Riwayat Transaksi** per hari.
  Tombol **Download** menyimpan riwayat transaksi sebagai file CSV. Tombol
  **Rekap Hari Ini** membuka ringkasan singkat hari ini. Tombol **Lihat
  Laporan Lengkap** membuka laporan laba rugi dan arus kas.
- **Laporan Kasir** — daftar rekap shift yang sudah ditutup, dikelompokkan
  per tanggal. Setiap kartu menampilkan nama kasir, waktu buka-tutup, kas
  awal, dan kas akhir. Ketuk kartu untuk membuka rinciannya: waktu buka dan
  tutup, transaksi tunai dan non-tunai, total penjualan, metode penjualan,
  ringkasan kas, penyesuaian harga, info transaksi, dan produk terjual.

Di rincian laporan kasir, setiap bagian bisa disembunyikan dengan tombol
**Tidak / Tampil**. Tombol di bawah dipakai untuk mencetak (dialog cetak
sistem), membagikan PDF, atau menyimpan PDF di perangkat.

### Mencetak atau membagikan struk

Setelah transaksi selesai, dialog struk punya tiga tombol:

- **Cetak struk** — membuka dialog cetak sistem (USB, printer jaringan, atau
  simpan sebagai PDF).
- **Cetak Bluetooth** — mengirim struk langsung ke printer thermal 58/80 mm
  yang sudah dipasangkan dengan HP. Lihat bagian berikut.
- **Bagikan struk** — mengirim struk PDF lewat WhatsApp, email, atau aplikasi
  lain.

Header dan footer struk diatur pemilik di **Pengaturan → Struk dan Printer**,
begitu juga logo struk, gambar QRIS (dengan sakelar **Cetak QRIS di struk**),
dan lebar kertas (58 mm atau 80 mm). Logo dan QRIS yang dicentang ikut tercetak
di struk PDF maupun struk thermal. Kalau printer gagal, penjualan tetap
tersimpan; cukup coba cetak lagi dari daftar transaksi.

### Cetak ke printer Bluetooth

1. Pasangkan printer thermal di pengaturan Bluetooth perangkat lebih dulu
   (sekali saja), baik HP maupun komputer. Aplikasi hanya menampilkan printer
   yang sudah dipasangkan.
2. Nyalakan printer dan dekatkan ke HP/komputer.
3. Di dialog struk, tekan **Cetak Bluetooth**.
4. Pilih printer, lalu tekan **Cetak**. Pilihan printer disimpan, jadi cetak
   berikutnya tidak perlu memilih lagi. Di Android, daftar berisi semua
   perangkat Bluetooth yang sudah dipasangkan (headset, audio mobil, dan
   lain-lain); pilih printer berdasarkan namanya.

Di Android 12 ke atas, aplikasi meminta izin **Perangkat di sekitar**. Izinkan,
kalau tidak printer tidak akan terlihat.

Di **Linux desktop**, aplikasi memakai Bluetooth komputer. Pasangkan printer di
pengaturan Bluetooth sistem lebih dulu, lalu pakai langkah yang sama. Komputer
perlu punya `bluetoothctl` (bagian dari BlueZ) dan `python3`; keduanya sudah ada
di Fedora dan Ubuntu desktop biasa. Tidak ada izin yang perlu diatur di aplikasi.

Di **Windows**, pasangkan printer thermal Bluetooth klasik (seperti RPP02N) di
**Windows Settings → Bluetooth & devices**. Windows akan membuat port serial
virtual *Standard Serial over Bluetooth link* (COM). Aplikasi menampilkan port
Bluetooth tersebut di dialog **Cetak Bluetooth**; pilih port yang sesuai, lalu
tekan **Cetak**. Tidak perlu memasang driver tambahan bila printer sudah
terpasang sebagai port serial Bluetooth di Windows.

Printer yang sudah disimpan bisa dilupakan di **Pengaturan → Struk dan
Printer**. Pesan kesalahan yang muncul:

| Pesan | Arti |
|---|---|
| Bluetooth mati | Nyalakan Bluetooth HP |
| Izin Bluetooth ditolak | Izinkan "Perangkat di sekitar" untuk BonInv |
| Tidak bisa terhubung ke printer | Printer mati, jauh, atau sedang dipakai HP lain |
| Printer tidak menerima data | Coba lagi, atau pakai PDF |
| Belum ada printer yang dipasangkan | Pasangkan printer di pengaturan Bluetooth perangkat (di Windows: pastikan port *Standard Serial over Bluetooth link* muncul) |

### Nomor referensi dan QRIS

- Untuk **Transfer**, **E-Wallet**, dan **Kartu**, aplikasi menanyakan **nomor
  referensi** (opsional). Nomor ini tersimpan di transaksi, ikut di file shift,
  dan tercetak di struk.
- Kalau pemilik mengunggah gambar QRIS di **Pengaturan → Struk dan Printer**,
  gambar itu tampil layar penuh saat kasir memilih **E-Wallet** atau
  **Transfer**, supaya pembeli bisa langsung memindai. Aktifkan **Cetak QRIS
  di struk** bila gambar yang sama juga ingin tercetak di struk PDF dan thermal.
- Rekap shift dan riwayat shift menampilkan total per metode pembayaran, jadi
  pemilik bisa mencocokkan dengan mutasi bank atau e-wallet.

### Diskon cepat dan favorit

- Pemilik dapat membuat **preset diskon** (persen atau rupiah, dan pilihan
  "perlu PIN pemilik") di **Pengaturan**.
- Preset muncul sebagai tombol kecil di keranjang POS. Kasir cukup menekan
  tombolnya, tanpa mengetik nominal.
- Produk **favorit** tampil lebih dulu di POS. Daftar favorit disimpan di
  pengaturan perangkat.
- Tab **kategori** di atas daftar produk menyaring produk dengan satu ketukan.

### Mencatat pengeluaran mendadak dari kasir

Kalau uang kas dipakai membeli sesuatu di luar alur restock (misalnya beli es
batu, gas, atau plastik), catat supaya uangnya tidak terlihat hilang:

1. Di menu **POS**, tekan ikon **Pengeluaran manual** (ikon uang di kanan atas).
2. Isi **keterangan** (contoh `Beli es batu`), **nominal**, dan **kategori**
   (bawaannya *Bahan baku*).
3. Tekan **Simpan Pengeluaran**.

Pengeluaran langsung masuk ke menu **Pengeluaran** dan laporan keuangan, serta
**mengurangi uang kas seharusnya** di rekap shift — jadi saat tutup shift uang
fisik tetap cocok. Pengeluaran ini **tidak menambah stok**; kalau barangnya
memang menambah stok, gunakan **Supplier → Tambah Stok** (pemilik).

---

## 8. Mulai dan Tutup Kasir (Shift)

Menu **Tutup Kasir** (di menu kasir namanya **Shift Kasir**).

### Mulai shift

1. Sebelum melayani pembeli, isi **Modal awal (Rp)** — jumlah uang tunai yang
   ada di kasir saat itu.
2. Tekan **Mulai Shift**.

Selama shift berjalan, halaman ini menampilkan modal awal, HPP barang terjual,
laba kotor, dan **uang kas seharusnya**. Transaksi sebelum shift dimulai tidak
ikut dihitung.

### Tutup shift

1. Periksa ringkasan shift: jumlah **Transaksi**, **Item terjual**, dan
   **Total penjualan shift**.
2. Tekan **Bagikan Laporan Shift**, lalu kirim file `shift_....json` ke pemilik
   (WhatsApp / email / Drive).
3. Tekan **Akhiri Shift & Lihat Rekap**. Muncul rekap: modal awal, pendapatan
   shift, HPP, laba kotor, penjualan tunai, pengeluaran dari kas (bila ada), dan
   **uang kas seharusnya**.
4. Cocokkan *uang kas seharusnya* dengan uang fisik di kasir, lalu tekan
   **Tutup Shift**. Transaksi berikutnya dihitung sebagai shift baru.

Setelah shift ditutup, aplikasi menyimpan file laporan lebih dulu, lalu
menawarkan dua tombol: **Bagikan file** (untuk pemilik) dan **Bagikan
ringkasan** (teks singkat untuk WhatsApp: tanggal, penjualan, jumlah transaksi,
selisih kas, tiga produk terlaris, jumlah stok menipis, dan total limbah). Teks
ringkasan di HP kasir tidak memuat laba, kecuali pemilik mengaktifkan
**sertakan laba di ringkasan kasir**.

> Kirim laporan **sebelum** menutup shift. Kalau lupa, transaksi tetap tersimpan
> dan bisa dibagikan lagi dari menu Tutup Kasir selama shift belum ditutup.

Setiap kali file laporan dibuat, aplikasi juga menyimpannya di HP kasir. Daftar
**Laporan shift belum terkirim** di halaman Tutup Kasir menunjukkan file yang
belum dikirim, lengkap dengan tanggal dan tombol **Bagikan**. Jadi laporan tidak
hilang walau WhatsApp ditutup atau HP mati.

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

Kalau kasir melakukan **void** atau **refund** setelah transaksi sudah pernah
diimpor, impor ulang file shift akan memperbarui status transaksi itu dan
mengembalikan stoknya satu kali. Catatan **limbah** dari kasir juga ikut masuk
satu kali per catatan.

---

## 10. Daftar Belanja, Analisis, dan Ekspor (Pemilik)

### Daftar belanja per supplier

Menu **Daftar Belanja** mengumpulkan bahan yang sarannya "perlu restock", lalu
mengelompokkannya menurut supplier. Bahan tanpa supplier masuk grup
**Tanpa supplier**.

- Setiap baris menampilkan jumlah yang disarankan.
- Tombol **Terima stok** langsung mencatat stok masuk untuk bahan itu.
- Tombol **Bagikan** mengirim daftar sebagai teks (siap WhatsApp) ke supplier
  atau ke orang yang belanja.

### Analisis penjualan

Menu **Analisis Penjualan** menampilkan:

- **Produk terlaris** dan **paling sedikit terjual** (5 teratas).
- **Margin terendah**: produk yang paling tipis untungnya.
- **Penjualan per jam** dan **per hari** untuk melihat jam dan hari tersibuk.

Pilih rentang tanggal di bagian atas. Bawaan 30 hari terakhir. Void tidak
dihitung; refund mengurangi jumlah dan nilai barang yang dikembalikan.
Panel ini hanya ada di mode pemilik.

### Riwayat harga beli

Buka detail sebuah bahan (menu **Stok**), lalu lihat kartu **Riwayat harga
beli**. Kartu ini menampilkan 5 harga beli terakhir dan selisih naik/turun dari
harga sebelumnya.

Harga tercatat otomatis setiap kali restock lewat menu **Stok → Terima stok**.
Dengan begitu kenaikan harga dari supplier langsung terlihat, dan laporan lama
tetap memakai harga pokok saat penjualan terjadi.

### Ekspor untuk akuntan

Di **Laporan Keuangan** ada tombol **Ekspor untuk akuntan**. Tombol ini membuat
satu file zip untuk bulan dari tanggal mulai filter, misalnya
`boninv_202612.zip`. Isinya file CSV:

| File | Isi |
|---|---|
| `penjualan.csv` | Satu baris per transaksi |
| `item_penjualan.csv` | Barang per transaksi |
| `pengeluaran.csv` | Pengeluaran dan kategorinya |
| `limbah.csv` | Catatan limbah dan harga pokoknya |
| `pergerakan_stok.csv` | Stok masuk dan keluar |
| `total_pembayaran.csv` | Total per metode bayar |
| `nilai_stok.csv` | Nilai stok saat ini |

Kirim file zip itu ke akuntan lewat WhatsApp atau email.

---

## 11. Mengembalikan HP ke Mode Pemilik

Kalau HP kasir harus dipakai pemilik (misalnya toko tutup atau kasir pulang):

1. Buka menu **Tutup Kasir**.
2. Tekan **Kembali ke Mode Pemilik**.
3. Masukkan **PIN Pemilik** yang dibuat di langkah 2 (kalau PIN kosong, cukup
   konfirmasi).

Semua menu pemilik akan terbuka kembali.

### Lupa PIN pemilik

Saat PIN pemilik dibuat, aplikasi menampilkan **kode pemulihan** satu kali.
Simpan kode itu di tempat aman (catat di kertas atau simpan di ponsel lain).

Kalau PIN lupa:

1. Buka dialog PIN pemilik.
2. Ketuk **Lupa PIN?**.
3. Masukkan kode pemulihan, lalu buat PIN baru.
4. Aplikasi menampilkan kode pemulihan baru. Simpan kode baru ini.

Tanpa PIN dan tanpa kode pemulihan, PIN tidak bisa dipulihkan. Kode pemulihan
hanya berlaku untuk PIN yang sedang aktif; kode lama tidak berlaku lagi setelah
PIN diganti.

**Batas keamanan PIN.** PIN adalah kunci lokal untuk mencegah kasir membuka menu
pemilik. PIN tidak mengenkripsi database. Orang yang bisa membuka file aplikasi
atau memakai alat teknis tetap bisa membaca data. Untuk data yang benar-benar
rahasia, simpan HP di tempat aman dan lindungi HP dengan PIN atau pola layar.

---

## 12. Backup Data (Sangat Disarankan)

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

## 13. Rutinitas Harian

**Pemilik, pagi:**
- [ ] Update stok masuk (**Inventori → Tambah Stok**, atau **Supplier → Tambah
      Stok** bila ingin sekaligus mencatat pengeluaran pembelian).
- [ ] Tambah produk baru bila ada menu baru.
- [ ] **Data untuk Kasir → Bagikan Data Toko** dan kirim ke kasir.

**Kasir, sepanjang hari:**
- [ ] Jual lewat **POS**.
- [ ] Cek sisa stok di menu **Stok**; kabari pemilik kalau menipis.

**Kasir, tutup toko:**
- [ ] **Tutup Kasir → Bagikan Laporan Shift** ke pemilik.
- [ ] Tekan **Akhiri Shift & Lihat Rekap**, cocokkan uang kas seharusnya dengan
      uang fisik, lalu **Tutup Shift** setelah file terkirim.

**Pemilik, malam:**
- [ ] **Impor Transaksi Kasir**, pilih file shift.
- [ ] Periksa laporan penjualan dan sisa stok.

---

## 14. Jika Ada Masalah

**Produk tidak muncul di POS kasir**
Kasir belum mengimpor data toko, atau file yang dipilih bukan `data_toko`. Minta
pemilik membagikan ulang dari menu **Data untuk Kasir**.

**Stok kasir tidak berkurang setelah penjualan**
Produk tersebut belum punya komponen bahan. Perbaiki di menu **Produk** (tambah
komponen dan jumlah pemakaian), lalu bagikan ulang data toko.

**Uang kas tidak cocok saat tutup shift**
Bandingkan **uang kas seharusnya** (modal awal + penjualan tunai − pengeluaran
dari kas) dengan uang fisik. Selisih biasanya berasal dari uang yang diambil tanpa
mencatat **Pengeluaran manual** di POS, penjualan tunai yang belum dimasukkan,
atau shift yang dimulai tanpa mengisi modal awal.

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
