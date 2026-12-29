Review frame: `tambah-produk-light-top.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px (`Buat Produk`, 18px w600 white); centered form x=312..1128 (816px); fields 46–48px tall with ~10–12px gaps; 2-column rows 16px gutter.
- Photo card 82px tall; summary card y496–574 (~78px); component row y630–703 (~73px) with 12px inner padding; footer bar fixed at y825, clipping the `Varian Produk` card at the bottom edge.
- Need ≥96px bottom scroll padding so fixed footer never covers content.

**Typography**
- Field text 15px; empty fields are placeholder-only (`Nama Produk`, `Deskripsi`, `Harga Jual`) with no labels; dropdown labels 11–12px; summary labels 12px muted, values 15px w600; warning line 12px; section headings 16px w700; footer buttons 14px w600.
- 11–12px labels/warning are small; labeling is inconsistent with `edit-produk` where filled fields show floating labels.

**Contrast**
- Body/muted pass (17.1:1 / 6.3:1); warning `#8A5200` on white 6.39:1 passes; white on green 10.0:1; placeholder muted 6.3:1 passes.
- Input borders `#D8E0DC` on white 1.34:1 fail 3:1 non-text; fields rely on white fill over mint.

**Fix next**
Always render 12–13px labels above/inside every field in add mode too; set field height 48px, 16px gaps, 24px section gaps; raise warning to 13px; add 96px bottom padding and keep footer buttons 40–44px right-aligned. Strengthen input borders to ≥3:1; keep 816px centered max-width.
