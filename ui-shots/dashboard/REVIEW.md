Review frame: `dashboard-light-top.png` (light, 1440×900).

**Spacing**
- PageHeader ends at y140; KPI row starts y162 (22px gap). Four KPI cards: ~276px wide × ~114px tall, ~16px gaps, ~20px padding.
- Chart cards start y403 with ~16px gap, ~20px padding, 20px radius; right card rows are ~47px apart.
- Lower row starts y857 so only its top edge is visible at 900px viewport.

**Typography**
- Title 22px w700, subtitle 13px; KPI label 13px, KPI value 24px w700; section titles 16px w700 with 4px accent bar.
- Finance rows 14px labels / 14px w600 values; period mini-cards 12px label + 13px w600 value. 12px is small for desktop.

**Contrast**
- KPI cards pair pastel fills with saturated values; blue/green/purple/amber are decorative rather than semantic (e.g. `Total Nilai` purple).
- Success green on white 5.4:1 passes; `+288.2%` chip on `#E7F6EC` is 4.80:1 (AA only at normal text). Others are fine. `Lihat Semua ›` is 12px accent green (10.0:1).

**Fix next**
Raise KPI card padding to 20px+ (keep 16px gaps), enforce 12-column alignment and 220–260px chart heights; bump micro-labels to 13px. Replace decorative KPI colors with semantic tokens (neutral tile, danger/warning only for `Stok Rendah`). Add enough bottom padding/scroll room so the third row is not clipped at 900px.
