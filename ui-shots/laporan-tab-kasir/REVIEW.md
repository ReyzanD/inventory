Review frame: `laporan-tab-kasir-light-top.png` (light, 1440×900; tab `Laporan Kasir`).

**Spacing**
- Same custom 48px centered green AppBar as `laporan`; 36px tab row; date strip 32px at y196–228; shift card y244–368 (~124px) full-width with ~20px padding; ~500px empty below.
- Only one shift card exists but it stretches the full 1,160px.

**Typography**
- AppBar title 16px w600 centered; tabs 13px w600; date strip 13px w600; shift name 16px w700; time range 12px muted; totals 12–13px; badge 12px w600.
- 12px key financial summary (`Total Kas Awal/Akhir`) is too small.

**Contrast**
- Text passes; success badge 4.80:1 passes AA; inactive tab muted on grey passes; border 1.34:1 subtle.

**Fix next**
Replace custom AppBar with shared PageHeader; bump tab labels and financial rows to 13–14px; format card as a compact table row with aligned totals (tabular figures) and 16px padding; cap content width ~960px or add empty-state copy when no shifts. Keep 16px gaps.
