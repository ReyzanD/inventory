#!/bin/bash

# Script untuk setup app icon
# Usage: ./scripts/setup_icon.sh

echo "=========================================="
echo "  Inventory App Icon Setup"
echo "=========================================="
echo ""

# Check if app_icon.png exists
if [ ! -f "assets/icon/app_icon.png" ]; then
    echo "❌ Icon file tidak ditemukan!"
    echo ""
    echo "📝 Langkah-langkah:"
    echo "1. Buat atau download icon 1024x1024 pixels"
    echo "2. Simpan sebagai: assets/icon/app_icon.png"
    echo ""
    echo "💡 Quick Options:"
    echo "   - Canva: https://www.canva.com (Template: App Icon)"
    echo "   - Flaticon: https://www.flaticon.com (Search: inventory)"
    echo "   - Icons8: https://icons8.com (Business category)"
    echo ""
    echo "📋 Design Specs:"
    echo "   - Size: 1024x1024 pixels"
    echo "   - Format: PNG"
    echo "   - Background: Transparent or #0175C2"
    echo "   - Style: Modern, professional"
    echo ""
    exit 1
fi

echo "✅ Icon file ditemukan: assets/icon/app_icon.png"
echo ""

# Check image dimensions (if ImageMagick available)
if command -v identify &> /dev/null; then
    dimensions=$(identify -format "%wx%h" assets/icon/app_icon.png)
    echo "📐 Ukuran icon: $dimensions"
    
    if [[ ! "$dimensions" == "1024x1024" ]]; then
        echo "⚠️  Warning: Ukuran tidak 1024x1024. Disarankan 1024x1024 untuk hasil terbaik."
    fi
fi

echo ""
echo "🔄 Generating icons untuk semua platform..."
echo ""

# Run flutter_launcher_icons
flutter pub run flutter_launcher_icons

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Icons berhasil di-generate!"
    echo ""
    echo "📱 Check hasil:"
    echo "   - Android: android/app/src/main/res/mipmap-*/ic_launcher.png"
    echo "   - iOS: ios/Runner/Assets.xcassets/AppIcon.appiconset/"
    echo "   - Windows: windows/runner/resources/app_icon.ico"
    echo "   - macOS: macos/Runner/Assets.xcassets/AppIcon.appiconset/"
    echo "   - Web: web/icons/"
    echo ""
    echo "🧪 Test icon:"
    echo "   flutter run -d android"
    echo "   flutter run -d windows"
    echo ""
else
    echo ""
    echo "❌ Error saat generate icons"
    echo "   Pastikan:"
    echo "   1. assets/icon/app_icon.png ada dan valid"
    echo "   2. flutter pub get sudah dijalankan"
    echo "   3. flutter_launcher_icons terinstall"
    exit 1
fi

