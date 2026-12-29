# BonInv 1.7.7 — Catatan Rilis

Rilis ini memperbaiki pemeriksaan pembaruan otomatis di Windows dan membawa
perubahan yang sudah terkumpul setelah 1.7.6.

## Yang berubah

### Pembaruan otomatis (Windows)

- Pemeriksaan pembaruan kini mengikuti proksi dari variabel lingkungan maupun
  pengaturan proksi Windows (`Internet Settings`), jadi tidak lagi dianggap
  "tidak ada internet" saat laptop memakai proksi/VPN.
- Bila koneksi Dart gagal karena sertifikat/TLS Windows, aplikasi mencoba jalur
  cadangan memakai PowerShell/.NET yang memakai sertifikat dan proksi sistem.
- Pesan kegagalan sekarang menyebut penyebab sebenarnya (tidak ada koneksi,
  habis waktu, sertifikat/TLS, proksi, batas GitHub, atau kode server), bukan
  selalu "periksa koneksi internet".

### Struk dan POS

- Nomor struk harian dan tata letak tiket barista.
- Penyegaran tampilan desktop dan penutupan item TODO: aksi cepat inventori
  (jual sekarang dan atur barcode), pengingat backup di dasbor, pratinjau
  header struk di pengaturan, transaksi terakhir POS, serta pemecahan layar POS
  menjadi bagian-bagian yang lebih rapi.
