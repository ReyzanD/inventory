Review frame: `tambah-bahan-light.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px; centered form x=312..1128 (816px); fields ~46–48px tall with ~10–12px gaps; 2-column rows 16px gutter; summary total line; checkboxes and expiry row; footer bar 76px with Batal/Simpan Item right.

**Typography**
- AppBar 18px w600; field text 15px; placeholders 15px; no persistent labels on empty `Nama Item`, `Deskripsi`, `Jumlah`, `Biaya per Satuan`; dropdown labels `Kategori`, `Batas Stok Rendah`, `Supplier`, `Satuan` render 11–12px; checkboxes 15px titles + 12px helper; total 13px w600; footer 14px w600.
- Inconsistent labeling vs `edit-bahan` (where fields have labels because they are filled).

**Contrast**
- Text passes; total green 10.0:1; white on green 10.0:1; placeholder muted 6.3:1.
- Field outlines 1.34:1 fail 3:1 non-text; checkbox outline grey ~3:1? check.

**Fix next**
Always show 12–13px labels on every field (add mode and edit mode parity), field height 48px, 16px gaps/24px section gaps; strengthen outlines ≥3:1; keep form max-width 816px and footer 76px with 40–44px buttons; raise checkbox helper to 13px.
