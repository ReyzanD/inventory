Review frame: `pos-pengeluaran-manual-light.png` (light, 1440×900; expense dialog).

**Spacing**
- Modal 484×407px at x=478..962, y=247..654, 20px radius, ~24px padding.
- Title, helper 2 lines, then three 48px fields with 8px gaps; actions right (`Batal` text, `Simpan Pengeluaran` 42px) at y589.

**Typography**
- Title 22px w500/600; helper 12–13px muted; field text 15px; labels 11px on focused field (`Keterangan`), other fields placeholder-only (`Nominal`, `Kategori`); actions 14px w600.
- Placeholder-only fields hide labels after typing; 11px floating label small.

**Contrast**
- Text passes; muted 6.3:1; white on green 10.0:1; focused border 2px green strong.
- Unfocused fields border 1.34:1 faint.

**Fix next**
Make all three fields use persistent 12–13px labels (not placeholders); increase field-to-field gap to 12px, helper to 13px, actions height to 44px; keep modal 480–520px wide with 24px padding; strengthen unfocused border ≥3:1; consider suffix `Rp` in nominal field.
