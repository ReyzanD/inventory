#!/bin/bash
# Buat ulang semua ikon peluncur dari assets/branding/boninv_icon_1024.png.
# Usage: ./scripts/setup_icon.sh

set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v python3 > /dev/null; then
    echo "python3 tidak ditemukan. Pasang Python 3 lebih dulu."
    exit 1
fi

if ! python3 -c "import PIL" 2>/dev/null; then
    echo "Pillow belum terpasang. Jalankan: pip install pillow"
    exit 1
fi

python3 tools/make_icons.py
