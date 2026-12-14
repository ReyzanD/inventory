@echo off
REM Buat ulang semua ikon peluncur dari assets\branding\boninv_icon_1024.png
REM Usage: scripts\setup_icon.bat

cd /d "%~dp0.."

where python >nul 2>nul
if errorlevel 1 (
    echo python tidak ditemukan. Pasang Python 3 lebih dulu.
    pause
    exit /b 1
)

python -c "import PIL" >nul 2>nul
if errorlevel 1 (
    echo Pillow belum terpasang. Jalankan: pip install pillow
    pause
    exit /b 1
)

python tools\make_icons.py
pause
