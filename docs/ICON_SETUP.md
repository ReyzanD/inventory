# Ikon dan Logo BonInv

Semua ikon peluncur dibuat dari **satu** berkas sumber:

```
assets/branding/boninv_icon_1024.png   (1024x1024, logo Bonanno Coffee)
```

Jangan mengubah berkas di `android/app/src/main/res`, `ios/...`,
`windows/...`, atau `web/icons` dengan tangan. Jalankan skrip, lalu ikon
platform dibuat ulang dari sumber.

## Cara membuat ulang

```bash
python3 tools/make_icons.py
```

Skrip membutuhkan Python 3 dan Pillow (`pip install pillow`). Langkah yang
dijalankan:

1. Menghapus latar hijau dari logo, lalu menaruh goresan putih di tengah
   kanvas 1024 dengan lebar 60% (zona aman ikon adaptive Android).
   Hasil: `assets/icon/app_icon_foreground.png`.
2. Membuat ikon monokrom untuk ikon bertema Android 13. Hasil:
   `assets/icon/app_icon_monochrome.png`.
3. Menyalin logo penuh (latar hijau) ke `assets/icon/app_icon.png` dan
   `assets/icon/app_icon_background.png`.
4. Menjalankan `dart run flutter_launcher_icons` untuk Android, iOS, Windows,
   macOS, dan web. Konfigurasinya ada di `pubspec.yaml`.
5. Menulis `drawable-*/ic_launcher_foreground.png` dan
   `drawable-*/ic_launcher_monochrome.png`, lalu menambahkan `<monochrome>` ke
   `mipmap-anydpi-v26/ic_launcher.xml`.
6. Memberi padding 80% pada ikon maskable web, supaya logo tidak terpotong.
7. Menulis `linux/runner/resources/app_icon.png` dan memeriksa semua berkas
   ikon utama ada.

## Berkas penting

| Berkas | Dipakai oleh |
| --- | --- |
| `assets/icon/app_icon.png` | Sumber semua ikon peluncur |
| `assets/icon/app_icon_foreground.png` | Lapisan depan ikon adaptive Android |
| `assets/icon/app_icon_monochrome.png` | Ikon bertema Android 13 |
| `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` | Bentuk ikon adaptive |
| `android/app/src/main/res/values/colors.xml` | Warna latar `#014D2F` |
| `assets/branding/boninv_icon.png` | Logo di dalam aplikasi (splash, sidebar) |

Warna merek: hijau gelap `#014D2F`.

Linux mengambil ikon jendela dari
`data/flutter_assets/assets/branding/boninv_icon.png` saat aplikasi berjalan
(`linux/runner/my_application.cc`).

## Kapan mengubah logo

1. Ganti `assets/branding/boninv_icon_1024.png` (persegi, 1024x1024).
2. Jalankan `python3 tools/make_icons.py`.
3. Jalankan `flutter test test/app_icon_assets_test.dart`.
4. Build ulang aplikasi. Ikon lama bisa tersimpan di cache peluncur HP; cabut
   pemasangan lalu pasang lagi bila ikon belum berubah.

## Batasan

- Ikon peluncur tidak bisa diperiksa lewat `flutter test`; tes hanya memeriksa
  berkas, ukuran, tipe warna, dan konfigurasi adaptive icon.
- Ikon Windows berbentuk `.ico`; isinya dibuat generator, bukan skrip ini.
- Linux hanya memakai ikon jendela saat aplikasi berjalan, belum ada berkas
  `.desktop` untuk menu aplikasi.
