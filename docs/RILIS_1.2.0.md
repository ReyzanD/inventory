# BonInv 1.2.0 — Catatan Rilis

Rilis ini merapikan tampilan desktop, memperbaiki teks yang tak terbaca di mode
gelap, mengembalikan centang **Catat sebagai Pengeluaran** untuk item lama, dan
membuat perubahan peran Pemilik ↔ Kasir langsung berlaku setelah disimpan.

**Data lama aman.** Pembaruan tidak menghapus apa pun. Di Windows data tetap di
`%APPDATA%\com.bonanno.boninv`, dan database lama otomatis diperbarui saat
aplikasi pertama kali dibuka.

## Yang berubah

### 1. Versi di sidebar dibaca dari aplikasi
Footer sidebar sebelumnya menampilkan angka tetap `v1.0.0`. Sekarang versi
diambil dari build yang benar-benar terpasang, jadi nomor yang terlihat di
aplikasi selalu sama dengan file yang dipasang.

### 2. Tampilan desktop dirapikan
- **Detail item inventori** tampil sebagai dialog di tengah layar
  (lebar maksimum 560, sudut membulat, tinggi maksimum 85% layar) — bukan
  dialog selebar jendela dengan isi melebar.
- **Form tambah/edit** inventori dan produk memakai kolom berpasangan dengan
  lebar maksimum 820 dan tombol aksi rata kanan, sehingga di layar lebar isian
  tidak lagi terpisah jauh.
- **Pencarian bahan** pada form produk kini punya kotak cari sendiri
  (nama atau satuan), bukan dropdown panjang yang harus digulir.

### 3. Teks terbaca di mode gelap
Warna abu-abu tetap yang menyatu dengan latar gelap diganti warna tema:
**total pengeluaran**, daftar pengeluaran, label dan keterangan di **Pengaturan**,
halaman **Notifikasi**, **Riwayat Transaksi**, dan dialog **Tambah Stok**.
Angka total memakai hijau terang, bukan hijau tua di atas latar hitam.

### 4. Peran Kasir langsung berlaku setelah Simpan
Menyimpan peran **Kasir** dulu bisa membiarkan menu Pemilik tetap tampil karena
perubahan state ditunda oleh timer. Sekarang menyimpan pengaturan langsung
memperbarui aplikasi: menu berganti ke Kasir / Toko / Shift seketika, dan peran
tetap tersimpan setelah aplikasi ditutup.

### 5. Centang "Catat sebagai Pengeluaran" kembali untuk item lama
Item yang dibuat di versi sebelumnya kehilangan centangnya karena pengeluaran
pembelian hanya dikenali dari teks deskripsi, dan teks itu berubah antar versi.
Sekarang:

- Pengeluaran punya kolom **`inventoryItemId`** sendiri, jadi kaitannya pasti.
- Baris lama tetap dikenali lewat pencocokan teks, lalu **otomatis ditautkan**
  saat item dibuka — sekali saja, setelah itu permanen.
- Menghapus centang tetap menghapus pengeluaran pembelian itu, dan mencentang
  ulang tidak akan membuat entri ganda.
- Daftar **Pengeluaran** menampilkan nama bahan terkait (mis. `· Gula`) supaya
  asal biaya bisa ditelusuri; item yang sudah dihapus ditandai *bahan dihapus*.

## Cara memasang

- **Windows** — jalankan `BonInv-1.2.0-windows-setup.exe`, lalu ikuti wizard.
  Data dan pengaturan lama tetap dipakai.
- **Android** — pasang APK baru di atas aplikasi lama (kunci tanda tangan sama,
  `versionCode` naik dari 3 ke 4).

## Catatan teknis

- Versi: `1.2.0+4` (`pubspec.yaml`)
- Skema database: 13 (menambah kolom `expenses.inventoryItemId`; baris lama
  bernilai `NULL` dan tidak berubah)
- `flutter analyze` bersih, seluruh tes lulus
