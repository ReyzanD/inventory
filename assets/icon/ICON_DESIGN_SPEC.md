# Icon Design Specifications

## Quick Design Guide untuk Inventory & POS App

### Design Concept

Icon yang menggabungkan konsep **Inventory Management** dan **POS System**

### Recommended Design Elements

#### Option 1: Box with Chart (Recommended)

```
┌─────────────┐
│   📦 BOX    │
│   ┌─────┐   │
│   │ 📊  │   │
│   └─────┘   │
└─────────────┘
```

- Box/container sebagai base
- Chart/graph overlay
- Modern flat design
- Colors: Blue (#0175C2) + Green accent

#### Option 2: Warehouse + Shopping Cart

```
┌─────────────┐
│  🏭 WARE    │
│     🛒      │
│   HOUSE     │
└─────────────┘
```

- Warehouse building
- Shopping cart icon
- Represents both systems
- Professional look

#### Option 3: Clipboard with Checkmark

```
┌─────────────┐
│  📋 CLIP    │
│   ✓ CHECK   │
│   BOARD     │
└─────────────┘
```

- Clipboard with checkmark
- Simple and clean
- Business professional
- Easy to recognize

### Color Scheme

**Primary Palette:**

- Primary Blue: `#0175C2`
- Success Green: `#00C853`
- Warning Orange: `#FF6F00`
- Background: White or `#0175C2`

**Gradient Option:**

- From: `#0175C2` (Blue)
- To: `#00C853` (Green)
- Direction: Diagonal or Vertical

### Design Principles

1. **Simplicity**: Icon harus jelas dan mudah dikenali
2. **Scalability**: Harus terlihat baik dari 16x16 hingga 1024x1024
3. **Contrast**: Cukup kontras untuk visibility
4. **Brand Identity**: Mencerminkan fungsi aplikasi

### Technical Specs

- **Size**: 1024x1024 pixels (minimum)
- **Format**: PNG with transparency
- **Background**: Transparent or solid color
- **Padding**: 10-15% margin (safe area)
- **Style**: Flat design, modern, professional

### Quick Icon Creation Steps

1. **Choose Design Tool:**

   - Canva (easiest)
   - Figma (professional)
   - Adobe Illustrator (advanced)

2. **Create 1024x1024 Canvas**

3. **Add Design Elements:**

   - Main icon (box, warehouse, clipboard)
   - Secondary element (chart, cart, checkmark)
   - Background (solid or gradient)

4. **Apply Colors:**

   - Use primary color scheme
   - Ensure good contrast

5. **Export:**

   - PNG format
   - 1024x1024 size
   - Save as `app_icon.png`

6. **Place in:**

   - `assets/icon/app_icon.png`

7. **Generate:**
   ```bash
   flutter pub run flutter_launcher_icons
   ```

### Online Icon Generators (Quick Solution)

Jika tidak ingin membuat dari scratch:

1. **AppIcon.co**

   - Upload any image
   - Auto-generate all sizes
   - Download and extract

2. **Icon Kitchen**

   - https://icon.kitchen
   - Upload 1024x1024 image
   - Generate adaptive icons

3. **MakeAppIcon**
   - https://makeappicon.com
   - Professional icon generation

### Free Icon Resources

**Download Ready-made Icons:**

- Flaticon: Search "inventory" or "warehouse"
- Icons8: Business & Finance category
- Material Icons: inventory_2, warehouse, point_of_sale

**License:** Pastikan menggunakan icon dengan license yang sesuai (Free for commercial use atau atribusi)

### Example Icon Ideas

1. **📦 Box with Bar Chart**

   - Modern, professional
   - Represents data + inventory

2. **🏭 Warehouse with Shopping Cart**

   - Clear dual purpose
   - Easy to understand

3. **📋 Clipboard with Checkmark & Chart**

   - Management + tracking
   - Professional appearance

4. **📊 Dashboard Icon**
   - Analytics focus
   - Modern tech look

### Testing Checklist

- [ ] Icon terlihat jelas di Android launcher
- [ ] Icon terlihat jelas di Windows taskbar
- [ ] Icon terlihat jelas di iOS home screen (jika applicable)
- [ ] Adaptive icon works (Android)
- [ ] Icon tidak blurry di berbagai ukuran
- [ ] Colors match app theme

---

**Next Steps:**

1. Buat atau download icon 1024x1024
2. Simpan sebagai `assets/icon/app_icon.png`
3. Run: `flutter pub run flutter_launcher_icons`
4. Test di device/emulator
