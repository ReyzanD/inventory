Review frame: `dashboard-keuangan-light-top.png` (light, 1440×900).

**Spacing**
- Header actions sit right-aligned (`Periode: Hari Ini`, calendar icon, `Ekspor Laporan`) with ~8–12px gaps.
- Active-period strip ~40px tall, 12px radius; KPI grid 3×2: cards ~184px wide × ~122px tall, ~16px gaps, ~20px padding.
- Following Target card ~135px tall, Perlu tindakan ~140px tall; payment chart row starts y799.

**Typography**
- Page title 22px w700; KPI label 13px; value 22px w700; delta 12px w600 with arrow.
- Section titles `Target Keuntungan` / `Perlu tindakan` ~14px w600; body 13px. Deltas at 12px are too small to scan on desktop.

**Contrast**
- Green/danger deltas use tokens on white (success 5.4:1, danger 6.5:1) — pass.
- Problem: `Pengeluaran Rp 0` is colored danger red and `↓ -100.0%` green, mixing "spend" semantics; `Margin Laba` green while HPP black. Color grammar is inconsistent, not a ratio failure.

**Fix next**
Bump delta/meta to 13px and values to 24px; use tabular numbers. Reserve red for actual bad values (e.g. negative profit), keep green for positive profit/revenue deltas; define one KPI tile color system. Add 12px between KPI grid and Target card and keep 16px gaps throughout.
