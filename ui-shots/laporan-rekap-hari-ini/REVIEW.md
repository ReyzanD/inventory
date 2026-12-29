Review frame: `laporan-rekap-hari-ini-light.png` (light, 1440×900; `Rekap Hari Ini` dialog).

**Spacing**
- Modal 280×298px at x=580..860, y=302..600, 24px radius, ~24px padding.
- Five label/value lines ~24px apart; closing `Tutup` text button at y553 right aligned.
- 280px width is unusually narrow for desktop; `Rp 112.000` comes close to the right padding.

**Typography**
- Title ~20–22px w500/600; row labels 13px muted; values 13–14px w600; comparison note 12px muted; `Tutup` 14px w600 green.
- Values lack tabular alignment; `4 Transaksi` sits as a plain line without label column.

**Contrast**
- Text passes AA (muted 6.3:1, green button 10.0:1); no ratio failures.
- Dialog readability is limited by cramped width, not color.

**Fix next**
Widen to 360–400px with 20–24px padding; use a two-column label/value grid with 32px row pitch and tabular numbers; make `4 Transaksi` a labeled row or suffix; maintain 16px between title and rows; keep `Tutup` as a 40px text button right-aligned with 24px top margin.
