Review frame: `inventori-buang-stok-light.png` (light, 1440×900; dialog `Catat limbah`).

**Spacing**
- Modal 468×512px at x=486..954, y=194..706, 24px radius, ~24px padding.
- Fields 52px tall with 8px gaps; chip group 36px high with 8px gaps; note field 52px; counter right aligned; footer actions at y659.
- ~55px gap between counter y603 and actions y659; acceptable but slightly loose vs 8px field rhythm.

**Typography**
- Title 24px w400/500-ish; field text 15px; chips 13px; counter 12px; actions 14px w600.
- Dropdown `Barang` and `Jumlah` have no persistent labels; placeholder-only fields hide meaning after entry.

**Contrast**
- Text passes; selected chip uses accent on accentSurface 8.69:1; primary button 10.0:1.
- White fields on `#F3F8F5` use 1.34:1 outlines — faint.

**Fix next**
Add 12–13px persistent labels above select/quantity/note; set 48px field height and 12px gaps; keep chips at 40px height; tighten footer to 16–20px from content. Strengthen field borders to ≥3:1; make destructive? (this is waste, not destructive) primary `Simpan` 40–44px.
