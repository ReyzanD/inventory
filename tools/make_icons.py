#!/usr/bin/env python3
"""Bangun aset ikon BonInv dari satu sumber: assets/branding/boninv_icon_1024.png.

Jalankan dari akar proyek:

    python3 tools/make_icons.py

Langkah yang dilakukan:
1. Membuat foreground adaptive Android berlatar transparan, isinya masuk zona
   aman 66% (supaya tidak terpotong bentuk bulat/squircle peluncur).
2. Membuat ikon monokrom untuk ikon bertema Android 13.
3. Menjalankan flutter_launcher_icons untuk semua platform.
4. Menulis ulang ikon maskable web dengan padding, dan menambahkan monokrom
   ke ic_launcher.xml.

Butuh Pillow dan ImageMagick tidak dipakai; semua dikerjakan Pillow.
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets/branding/boninv_icon_1024.png"
ICON_DIR = ROOT / "assets/icon"
ANDROID_RES = ROOT / "android/app/src/main/res"

BRAND_GREEN = (1, 77, 47)
SAFE_ZONE = 0.60  # konten adaptive icon harus di dalam lingkaran aman 61%

DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}


def log(message: str) -> None:
    print(f"[icons] {message}")


def load_source() -> Image.Image:
    if not SOURCE.exists():
        sys.exit(f"Sumber ikon tidak ada: {SOURCE}")
    image = Image.open(SOURCE).convert("RGB")
    if image.size != (1024, 1024):
        image = image.resize((1024, 1024), Image.LANCZOS)
    return image


def remove_green_background(image: Image.Image) -> Image.Image:
    """Buat latar hijau menjadi transparan, sisakan goresan putih logo.

    Goresan logo hampir putih (kanal terkecil tinggi), latar hijau gelap
    (kanal terkecil rendah). Kanal terkecil dipakai sebagai ukuran kecerahan
    supaya tepi gelap gambar tidak ikut menjadi garis putih.
    """
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    width, height = rgba.size
    for y in range(height):
        for x in range(width):
            r, g, b, _ = pixels[x, y]
            brightness = min(r, g, b)
            if brightness >= 170:
                pixels[x, y] = (255, 255, 255, 255)
            elif brightness <= 110:
                pixels[x, y] = (0, 0, 0, 0)
            else:
                alpha = int(255 * (brightness - 110) / 60)
                pixels[x, y] = (255, 255, 255, alpha)
    # Buang tepi gambar yang masih menyisakan bingkai gelap.
    rgba = rgba.crop((6, 6, width - 6, height - 6))
    return rgba


def build_foreground() -> Image.Image:
    """Logo transparan di tengah kanvas 1024, muat di zona aman 66%."""
    logo = remove_green_background(load_source())
    bbox = logo.getbbox()
    if bbox is None:
        sys.exit("Logo kosong setelah latar dihapus; periksa warna latar sumber.")
    logo = logo.crop(bbox)

    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    target = int(1024 * SAFE_ZONE)
    ratio = min(target / logo.width, target / logo.height)
    size = (max(1, int(logo.width * ratio)), max(1, int(logo.height * ratio)))
    logo = logo.resize(size, Image.LANCZOS)
    canvas.paste(
        logo, ((1024 - size[0]) // 2, (1024 - size[1]) // 2), logo
    )
    return canvas


def build_monochrome(foreground: Image.Image) -> Image.Image:
    """Semua piksel yang terlihat menjadi putih (ikon bertema Android 13)."""
    mono = Image.new("RGBA", foreground.size, (0, 0, 0, 0))
    pixels = foreground.load()
    out = mono.load()
    for y in range(foreground.height):
        for x in range(foreground.width):
            _, _, _, alpha = pixels[x, y]
            if alpha > 0:
                out[x, y] = (255, 255, 255, alpha)
    return mono


def build_flat_icon(source: Image.Image) -> Image.Image:
    return source.resize((1024, 1024), Image.LANCZOS)


def write_assets(foreground: Image.Image, monochrome: Image.Image, flat: Image.Image) -> None:
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    flat.save(ICON_DIR / "app_icon.png")
    foreground.save(ICON_DIR / "app_icon_foreground.png")
    monochrome.save(ICON_DIR / "app_icon_monochrome.png")
    background = Image.new("RGB", (1024, 1024), BRAND_GREEN)
    background.save(ICON_DIR / "app_icon_background.png")
    log("assets/icon/app_icon.png, app_icon_foreground.png, app_icon_monochrome.png")


def run_launcher_icons() -> None:
    log("menjalankan flutter_launcher_icons")
    result = subprocess.run(
        ["dart", "run", "flutter_launcher_icons"],
        cwd=ROOT,
        text=True,
        capture_output=True,
    )
    if result.returncode != 0:
        sys.exit(
            "flutter_launcher_icons gagal:\n"
            f"{result.stdout}\n{result.stderr}"
        )
    log("ikon platform dibuat ulang")


def write_android_monochrome(monochrome: Image.Image) -> None:
    written = []
    for density, scale in DENSITIES.items():
        size = int(round(108 * scale))
        directory = ANDROID_RES / f"drawable-{density}"
        directory.mkdir(parents=True, exist_ok=True)
        target = directory / "ic_launcher_monochrome.png"
        monochrome.resize((size, size), Image.LANCZOS).save(target)
        written.append(str(target.relative_to(ROOT)))

    # Foreground adaptive juga harus versi transparan, bukan kotak penuh.
    for density, scale in DENSITIES.items():
        directory = ANDROID_RES / f"drawable-{density}"
        size = int(round(108 * scale))
        foreground = Image.open(ICON_DIR / "app_icon_foreground.png").convert("RGBA")
        foreground.resize((size, size), Image.LANCZOS).save(
            directory / "ic_launcher_foreground.png"
        )

    log(f"monokrom Android: {len(written)} ukuran")


def patch_adaptive_icon() -> None:
    xml = ANDROID_RES / "mipmap-anydpi-v26/ic_launcher.xml"
    if not xml.exists():
        log("ic_launcher.xml tidak ada; monokrom dilewati")
        return
    text = xml.read_text()
    if "monochrome" in text:
        log("ic_launcher.xml sudah memuat monokrom")
        return
    text = text.replace(
        "</adaptive-icon>",
        '  <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n</adaptive-icon>',
    )
    xml.write_text(text)
    log("monokrom ditambahkan ke ic_launcher.xml")


def write_web_maskable() -> None:
    icons = ROOT / "web/icons"
    if not icons.exists():
        return
    source = Image.open(ICON_DIR / "app_icon.png").convert("RGB")
    for size in (192, 512):
        canvas = Image.new("RGB", (size, size), BRAND_GREEN)
        inner = int(size * 0.8)
        art = source.resize((inner, inner), Image.LANCZOS)
        offset = (size - inner) // 2
        canvas.paste(art, (offset, offset))
        canvas.save(icons / f"Icon-maskable-{size}.png")
    log("ikon maskable web diberi padding 80%")


def write_linux_icon(flat: Image.Image) -> None:
    target = ROOT / "linux/runner/resources/app_icon.png"
    target.parent.mkdir(parents=True, exist_ok=True)
    flat.resize((512, 512), Image.LANCZOS).save(target)
    log("ikon Linux: linux/runner/resources/app_icon.png")


def verify() -> None:
    checks = [
        ICON_DIR / "app_icon.png",
        ICON_DIR / "app_icon_foreground.png",
        ANDROID_RES / "mipmap-xxxhdpi/ic_launcher.png",
        ANDROID_RES / "drawable-xxxhdpi/ic_launcher_monochrome.png",
        ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png",
        ROOT / "windows/runner/resources/app_icon.ico",
        ROOT / "web/icons/Icon-512.png",
    ]
    missing = [str(path.relative_to(ROOT)) for path in checks if not path.exists()]
    if missing:
        sys.exit("Ikon belum lengkap: " + ", ".join(missing))
    log("semua berkas ikon utama ada")


def main() -> None:
    source = load_source()
    foreground = build_foreground()
    monochrome = build_monochrome(foreground)
    flat = build_flat_icon(source)

    write_assets(foreground, monochrome, flat)
    run_launcher_icons()
    write_android_monochrome(monochrome)
    patch_adaptive_icon()
    write_web_maskable()
    write_linux_icon(flat)
    verify()
    log("selesai")


if __name__ == "__main__":
    main()
