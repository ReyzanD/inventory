Review frame: `laporan-light-top.png` (light, 1440×900; tab `Laporan Penjualan`).

**Spacing**
- Breaks shell PageHeader: uses a 48px centered green AppBar (`Laporan` ~16px w600) at y68–116 instead of the 76px left-aligned 22px header.
- Tab row 36px tall, 16px side margins; summary card y188–315 (~127px); comparison strip 28px; 7-day card y359–507 (~148px); history card y522–882 (~360px). Cards full-width x=264..1424 with 16px gaps, ~20px padding.

**Typography**
- AppBar title ~16px w600 white centered; tabs 13px w600; summary labels 12px muted, numbers 14–16px w700; comparison strip 13px w600; section headings 14px w700; row text 12–13px; buttons 14px w600.
- 12px labels/meta are too small and there are three title treatments (shell nav, green AppBar, tabs).

**Contrast**
- Text passes; green active tab white-on-green 10.0:1; inactive tab muted on grey surface maybe ~5.6:1 fine; comparison strip accent green on mint 8.69:1.

**Fix next**
Replace the custom green AppBar with the shared PageHeader (22px title, 13px subtitle, refresh in actions, 76px height); use 40px tabs with 16px gaps; raise meta to 13px and table rows to 32–36px. Unify card radius/padding (20px/20px) and keep 16px gaps; trim the full-width outlined buttons to 40px.
