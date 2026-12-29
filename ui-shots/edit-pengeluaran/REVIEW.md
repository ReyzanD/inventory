Review frame: `edit-pengeluaran-light.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px; fields span the full 1,408px width (x=16..1424) — inconsistent with the 816px centered forms elsewhere.
- Leading-icon rows are ~72px tall, plain fields ~52px, gaps ~12–14px. Toggle row and `Simpan` button (48px tall, full width) sit low.

**Typography**
- AppBar 18px w600; field text 15–16px; labels/placeholders 13px; helper 12px; toggle title 14px, subtitle 12px.
- Only focused/selected fields show labels; `Deskripsi`, `Jumlah`, `Catatan (Opsional)` lose their label once filled.

**Contrast**
- Text passes; placeholder muted 6.3:1; button 10.0:1. Selected category orange dot + text fine.
- Input borders 1.34:1 fail 3:1 non-text contrast; card fills over mint provide some separation.

**Fix next**
Reuse the 816px centered form shell from `edit-bahan`; keep persistent 12–13px labels above/inside every field (don't rely on placeholders), normalize heights to 48–56px and gaps to 12–16px; make `Simpan` a right-aligned 160–200px button in a 76px footer (or keep full width only inside the 816px column). Raise helper text to 13px.
