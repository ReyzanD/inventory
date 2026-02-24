# 🎨 Panduan Setup Icon Aplikasi

## Quick Start

### Langkah 1: Siapkan Icon
Buat atau download icon dengan spesifikasi:
- **Ukuran**: 1024x1024 pixels
- **Format**: PNG
- **Background**: Transparent atau solid color (#0175C2)

### Langkah 2: Simpan Icon
Simpan icon sebagai:
```
assets/icon/app_icon.png
```

### Langkah 3: Generate Icons
Jalankan salah satu command:

**Windows:**
```bash
scripts\setup_icon.bat
```

**Linux/Mac:**
```bash
chmod +x scripts/setup_icon.sh
./scripts/setup_icon.sh
```

**Manual:**
```bash
flutter pub run flutter_launcher_icons
```

## 🎨 Membuat Icon

### Option 1: Online Tools (Paling Mudah)

#### A. Canva (Recommended untuk Pemula)
1. Kunjungi: https://www.canva.com
2. Buat design baru: **App Icon** (1024x1024)
3. Pilih template atau buat custom
4. Download sebagai PNG
5. Simpan sebagai `assets/icon/app_icon.png`

#### B. Icon Generator
1. Kunjungi: https://www.appicon.co
2. Upload gambar apa saja (akan di-resize otomatis)
3. Download generated icons
4. Gunakan file 1024x1024 sebagai source

#### C. Flaticon (Download Ready-made)
1. Kunjungi: https://www.flaticon.com
2. Search: "inventory", "warehouse", "pos system"
3. Download icon PNG (1024x1024)
4. Pastikan license: Free for commercial use
5. Simpan sebagai `assets/icon/app_icon.png`

### Option 2: Design Software

#### Figma (Free & Professional)
1. Buat file baru
2. Frame: 1024x1024
3. Design icon dengan tools
4. Export sebagai PNG
5. Simpan sebagai `assets/icon/app_icon.png`

#### Adobe Illustrator/Photoshop
1. Create new: 1024x1024 pixels
2. Design icon
3. Export as PNG
4. Simpan sebagai `assets/icon/app_icon.png`

## 🎯 Design Recommendations

### Konsep Icon untuk Inventory & POS App

**Option 1: Box with Chart** ⭐ Recommended
- Box/container sebagai base
- Bar chart atau line graph overlay
- Modern flat design
- Colors: Blue (#0175C2) + Green accent

**Option 2: Warehouse + Shopping Cart**
- Warehouse building icon
- Shopping cart overlay
- Represents both systems
- Professional business look

**Option 3: Clipboard with Checkmark**
- Clipboard icon
- Checkmark symbol
- Simple and clean
- Easy to recognize

**Option 4: Dashboard Icon**
- Modern dashboard/analytics icon
- Tech-forward appearance
- Represents data management

### Color Palette

**Primary Colors:**
- Primary Blue: `#0175C2`
- Success Green: `#00C853`
- Warning Orange: `#FF6F00`
- Background: White atau `#0175C2`

**Gradient Option:**
- From: `#0175C2` (Blue)
- To: `#00C853` (Green)
- Direction: Diagonal atau Vertical

### Design Principles

1. **Simplicity**: Icon harus jelas dan mudah dikenali
2. **Scalability**: Harus terlihat baik dari 16x16 hingga 1024x1024
3. **Contrast**: Cukup kontras untuk visibility di berbagai background
4. **Brand Identity**: Mencerminkan fungsi aplikasi (inventory + POS)

## 📋 Checklist

- [ ] Icon 1024x1024 pixels
- [ ] Format PNG dengan transparansi
- [ ] Disimpan di `assets/icon/app_icon.png`
- [ ] Design sesuai konsep aplikasi
- [ ] Colors match app theme
- [ ] Icon jelas dan mudah dikenali
- [ ] Run `flutter pub run flutter_launcher_icons`
- [ ] Test di Android device/emulator
- [ ] Test di Windows
- [ ] Verify icon muncul dengan benar

## 🔧 Troubleshooting

### Icon tidak muncul setelah generate
```bash
# Clean build
flutter clean
flutter pub get
flutter pub run flutter_launcher_icons

# Rebuild
flutter build apk
flutter build windows
```

### Icon blurry
- Pastikan source image 1024x1024 atau lebih besar
- Gunakan PNG format, bukan JPG
- Check adaptive icon configuration di pubspec.yaml

### Error saat generate
- Pastikan `assets/icon/app_icon.png` ada
- Check path di pubspec.yaml
- Pastikan `flutter_launcher_icons` terinstall

## 📚 Resources

### Icon Libraries (Free)
- **Flaticon**: https://www.flaticon.com
  - Search: inventory, warehouse, pos
  - Filter: Free for commercial use
  
- **Icons8**: https://icons8.com
  - Category: Business & Finance
  - Free with attribution

- **Material Icons**: https://fonts.google.com/icons
  - Search: inventory_2, warehouse, point_of_sale
  - Free to use

### Design Tools
- **Canva**: https://www.canva.com (Easiest)
- **Figma**: https://www.figma.com (Professional, Free)
- **Adobe Illustrator**: (Advanced, Paid)

### Color Tools
- **Coolors**: https://coolors.co (Color palette generator)
- **Material Design Colors**: https://material.io/design/color/

## 🚀 Quick Commands

```bash
# Install dependencies
flutter pub get

# Generate icons
flutter pub run flutter_launcher_icons

# Test di Android
flutter run -d android

# Test di Windows
flutter run -d windows

# Build release
flutter build apk --release
flutter build windows --release
```

## 📝 Notes

- Icon akan otomatis di-generate untuk semua platform (Android, iOS, Windows, macOS, Web)
- Adaptive icon untuk Android akan menggunakan background color yang dikonfigurasi
- Pastikan icon memiliki kontras yang baik untuk visibility
- Test icon di berbagai ukuran untuk memastikan clarity

---

**Setelah icon dibuat dan di-generate, aplikasi akan memiliki icon yang profesional dan sesuai dengan brand!** 🎉

