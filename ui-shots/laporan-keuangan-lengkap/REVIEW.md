Review frame: `laporan-keuangan-lengkap-light-top.png` (light, 1440×900).

**Spacing**
- Standalone 54px green AppBar with title + icon actions + `Pilih tanggal` + `Export PDF`; tab row y73–125 (~52px tall, 4px outer margins, 16px gap).
- Centered report heading at y175–230; main card y269–593 (~324px) x=16..1424, ~24px padding; section list below with ~16px gaps.

**Typography**
- AppBar 18px w600; tab labels 14px w600; report title 20px w700 uppercase; subtitle 13px muted; row labels 14px, subtotal labels 14px w700; net loss 16px w700 red; section heading 14px w600.
- Reasonable sizes; row labels could be 14px consistent (some appear 13px).

**Contrast**
- Text passes; danger red `#B3261E` on white 6.5:1 and on pale strip passes; active tab border/text green 10.0:1.
- Inactive tab uses muted on `#E?` grey fill; likely passes AA (~6.3:1).
- Divider 1.34:1 subtle.

**Fix next**
Keep this as standalone only if it is a print-like report; otherwise adopt shell PageHeader. Reduce stacked chrome: 56px header + 40px tabs only. Center report max-width ~1000px with 16–20px card padding, raise all table rows to 14px and 36–40px pitch; right-align values with tabular figures; use danger token for negative rows and muted for neutral subtotals.
