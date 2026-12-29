Review frame: `produk-resep-light-top.png` (light, 1440×900; Edit Produk — resep kosong / scrolled).

**Spacing**
- Standalone green AppBar 56px with back arrow; centered 816px form (x=312..1128); inputs 46–48px, 16px column gutter, ~10–12px gaps.
- Summary card y496–574; `Komponen Produk` section y630–702; `Varian Produk` card starts y772 and is clipped by fixed footer at y825.
- Fixed footer 76px overlays content; no bottom scroll room visible.

**Typography**
- AppBar 18px w600; labels 11–12px; field text 15px; section headings 16px w700; summary labels 12px, values 15px w600; warning text 12px; footer buttons 14px w600.
- 11–12px labels and warning small; heading sizes good.

**Contrast**
- Warning orange `#8A5200` on white 6.39:1 passes; body/muted pass; white on green 10.0:1.
- Field border 1.34:1 below 3:1 non-text.

**Fix next**
Add ≥96px bottom padding so `Varian Produk` is not obscured by the footer; raise labels to 12–13px and warning to 13px; increase row gap to 12px and section gap to 24px; strengthen input borders to ≥3:1; keep footer buttons 40–44px. Keep form max-width 816px for parity with `edit-produk`.
