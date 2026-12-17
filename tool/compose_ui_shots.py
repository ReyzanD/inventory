#!/usr/bin/env python3
"""Gabungkan 4 screenshot mentah (tool/shots_raw/<screen>/1..4.png) menjadi
satu gambar 2x2 di ui-shots/<screen>/<screen>-1.png."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW = os.path.join(ROOT, "tool", "shots_raw")
OUT = os.path.join(ROOT, "ui-shots")

for screen in sorted(os.listdir(RAW)):
    src = os.path.join(RAW, screen)
    if not os.path.isdir(src):
        continue
    files = [os.path.join(src, f"{i}.png") for i in range(1, 5)]
    if not all(os.path.exists(f) for f in files):
        print("skip (incomplete):", screen)
        continue
    imgs = [Image.open(f).convert("RGB") for f in files]
    w, h = imgs[0].size
    grid = Image.new("RGB", (w * 2, h * 2), "white")
    for idx, img in enumerate(imgs):
        if img.size != (w, h):
            img = img.resize((w, h))
        grid.paste(img, ((idx % 2) * w, (idx // 2) * h))
    dst_dir = os.path.join(OUT, screen)
    os.makedirs(dst_dir, exist_ok=True)
    dst = os.path.join(dst_dir, f"{screen}-1.png")
    grid.save(dst, optimize=True)
    print("wrote", os.path.relpath(dst, ROOT))
