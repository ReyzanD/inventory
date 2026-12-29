Review frame: `tambah-pengeluaran-light.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px; fields full-bleed x=16..1424 (~1,408px) — inconsistent with centered 816px forms. Description/amount rows 52–72px; gaps ~12–14px; category/date/notes/attachment blocks; recurring toggle; full-width `Simpan` button 48px at y703–751.

**Typography**
- AppBar 18px w600; field text 15px; placeholders 15px (`Deskripsi`, `Jumlah`, `Catatan (Opsional)` — no labels); dropdown label `Kategori` 11–12px; row helper 12–13px; toggle title 14px + 12px helper; button 14px w600.
- Matches `edit-pengeluaran` styling; placeholder-only fields are inconsistent across states.

**Contrast**
- Text passes; muted 6.3:1; white on green 10.0:1; input border 1.34:1 below 3:1 non-text.
- Toggle off state grey on mint low emphasis; okay.

**Fix next**
Reuse 816px centered form shell with persistent labels on all fields, 48–56px field heights, 12–16px gaps; make `Simpan` a 160–200px right-aligned button in 76px footer (or full width only inside the 816px column); strengthen borders ≥3:1; raise toggle helper to 13px.
