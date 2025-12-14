# App Icon Setup Guide

## Icon Requirements

Untuk membuat icon aplikasi yang profesional, ikuti panduan berikut:

### 1. Ukuran dan Format

- **Ukuran**: 1024x1024 pixels (square)
- **Format**: PNG dengan transparansi
- **Background**: Transparan atau solid color (#0175C2)

### 2. Desain Icon

Icon yang direkomendasikan untuk aplikasi Inventory Management & POS:

**Konsep Desain:**

- 📦 **Box/Warehouse** - Simbol inventory management
- 📊 **Chart/Graph** - Simbol analitik dan dashboard
- 🛒 **Shopping Cart** - Simbol POS system
- 📋 **Clipboard** - Simbol tracking dan management

**Kombinasi yang Disarankan:**

- Box dengan checkmark atau chart
- Warehouse dengan shopping cart
- Modern flat design dengan gradient
- Minimalist dengan icon inventory

### 3. Warna yang Disarankan

**Primary Colors:**

- Primary: #0175C2 (Blue)
- Secondary: #00C853 (Green)
- Accent: #FF6F00 (Orange)

**Background Options:**

- Solid: #0175C2
- Gradient: Blue to Green
- White dengan border

### 4. Tools untuk Membuat Icon

**Online Tools:**

1. **Canva** - https://www.canva.com
   - Template: App Icon
   - Size: 1024x1024
2. **Figma** - https://www.figma.com

   - Design custom icon
   - Export as PNG

3. **Icon Generator:**
   - https://www.appicon.co
   - Upload 1024x1024 image
   - Generate all sizes

**Design Software:**

- Adobe Illustrator
- Adobe Photoshop
- Sketch
- Inkscape (Free)

### 5. Langkah-langkah

1. **Buat atau Download Icon**

   - Buat icon 1024x1024 pixels
   - Atau download dari icon library (Flaticon, Icons8, dll)
   - Pastikan memiliki license yang sesuai

2. **Simpan sebagai `app_icon.png`**

   - Simpan di folder `assets/icon/app_icon.png`
   - Format: PNG dengan transparansi

3. **Generate Icons**

   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

4. **Verify**
   - Check Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
   - Check iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
   - Check Windows: `windows/runner/resources/app_icon.ico`

### 6. Quick Start dengan Icon Generator

Jika tidak ingin membuat icon sendiri:

1. Kunjungi: https://www.appicon.co atau https://icon.kitchen
2. Upload gambar atau pilih template
3. Download generated icons
4. Extract dan copy ke folder yang sesuai

### 7. Template Icon Ideas

**Option 1: Box with Checkmark**

- Box/container dengan checkmark
- Modern flat design
- Blue gradient background

**Option 2: Warehouse with Chart**

- Warehouse icon dengan chart/graph overlay
- Professional look
- Blue and green colors

**Option 3: Shopping Cart with Box**

- Shopping cart dengan box
- Represents both POS and Inventory
- Modern minimalist

**Option 4: Clipboard with Bar Chart**

- Clipboard dengan bar chart
- Business professional
- Clean design

### 8. Testing

Setelah generate icon:

```bash
# Test di Android
flutter run -d android

# Test di Windows
flutter run -d windows

# Test di iOS (jika ada Mac)
flutter run -d ios
```

### 9. Troubleshooting

**Icon tidak muncul:**

- Pastikan `flutter pub run flutter_launcher_icons` sudah dijalankan
- Clean build: `flutter clean && flutter pub get`
- Rebuild: `flutter build apk` atau `flutter build windows`

**Icon blurry:**

- Pastikan source image 1024x1024 atau lebih besar
- Gunakan PNG format, bukan JPG
- Check adaptive icon configuration

### 10. Resources

- **Icon Libraries:**

  - Flaticon: https://www.flaticon.com
  - Icons8: https://icons8.com
  - Material Icons: https://fonts.google.com/icons

- **Color Palettes:**
  - Coolors: https://coolors.co
  - Material Design Colors: https://material.io/design/color/

---

**Note:** Setelah membuat `app_icon.png`, jalankan:

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```
