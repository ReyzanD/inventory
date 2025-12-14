@echo off
REM Script untuk setup app icon (Windows)
REM Usage: scripts\setup_icon.bat

echo ==========================================
echo   Inventory App Icon Setup
echo ==========================================
echo.

REM Check if app_icon.png exists
if not exist "assets\icon\app_icon.png" (
    echo [X] Icon file tidak ditemukan!
    echo.
    echo Langkah-langkah:
    echo 1. Buat atau download icon 1024x1024 pixels
    echo 2. Simpan sebagai: assets\icon\app_icon.png
    echo.
    echo Quick Options:
    echo    - Canva: https://www.canva.com (Template: App Icon)
    echo    - Flaticon: https://www.flaticon.com (Search: inventory)
    echo    - Icons8: https://icons8.com (Business category)
    echo.
    echo Design Specs:
    echo    - Size: 1024x1024 pixels
    echo    - Format: PNG
    echo    - Background: Transparent or #0175C2
    echo    - Style: Modern, professional
    echo.
    pause
    exit /b 1
)

echo [OK] Icon file ditemukan: assets\icon\app_icon.png
echo.
echo Generating icons untuk semua platform...
echo.

REM Run flutter_launcher_icons
flutter pub run flutter_launcher_icons

if %errorlevel% equ 0 (
    echo.
    echo [OK] Icons berhasil di-generate!
    echo.
    echo Check hasil:
    echo    - Android: android\app\src\main\res\mipmap-*\ic_launcher.png
    echo    - iOS: ios\Runner\Assets.xcassets\AppIcon.appiconset\
    echo    - Windows: windows\runner\resources\app_icon.ico
    echo    - macOS: macos\Runner\Assets.xcassets\AppIcon.appiconset\
    echo    - Web: web\icons\
    echo.
    echo Test icon:
    echo    flutter run -d android
    echo    flutter run -d windows
    echo.
) else (
    echo.
    echo [X] Error saat generate icons
    echo    Pastikan:
    echo    1. assets\icon\app_icon.png ada dan valid
    echo    2. flutter pub get sudah dijalankan
    echo    3. flutter_launcher_icons terinstall
    pause
    exit /b 1
)

pause

