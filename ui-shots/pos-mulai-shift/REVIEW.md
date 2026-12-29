Review frame: `pos-mulai-shift-light-top.png` (light, 1440×900; shift not started).

**Spacing**
- Cashier? owner POS shell with banner y148–190 (42px) inserted below PageHeader, pushing search/grid down; header primary `Mulai Shift` 38px; banner pill `Mulai Sekarang` ~30px; cart footer disabled CTA 44px + 12px helper at bottom.
- Three independent prompts for the same action: header `Mulai Shift`, banner `Mulai Sekarang`, footer helper.

**Typography**
- Banner text 13px; helper 12px muted; disabled CTA 13px w700; same PageHeader/cart sizes as `pos`.
- Helper at 12px is too small for a blocking instruction; banner uses info icon with warning-amber surface (semantic mismatch).

**Contrast**
- Banner warning colors 5.86:1 pass; disabled `PROSES TRANSAKSI` `#6B7772` on `#E4EAE7` = 3.82:1 fails AA; enabled header `Mulai Shift` 10.0:1 passes.
- Disabled `Tahan Bill` text likely similarly low contrast.

**Fix next**
Keep one primary path: make header `Mulai Shift` the filled primary, remove the duplicate banner pill (keep a compact info line if needed) or have banner CTA replace header button; raise footer helper to 13px. Fix disabled button/foreground to ≥4.5:1. Use 16px spacing between banner and search; keep 42px banner height or use standard 48px.
