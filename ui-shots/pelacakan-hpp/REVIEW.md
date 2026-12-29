Review frame: `pelacakan-hpp-light-top.png` (light, 1440×900).

**Spacing**
- Standalone 56px green AppBar, title English. Dropdown row 54px tall at x=16..1424; two stat cards 50/50 split x=16..712 and 729..1424, ~82px tall, 16px gap; list cards ~68px tall with 8px gaps.
- Everything stretches full 1,408px; stat cards have large internal empty space.

**Typography**
- AppBar title 18px w600 white; dropdown label 11px + value 15px; stat label 12px muted + value 16px w700 (blue/green); list title 14px + sub 12px muted + amount 14px w700 blue.
- English title `Inventory Cost Tracking` and `Total Cost` / `Average` / `Monthly Cost` break localization; 12px labels small.

**Contrast**
- Info blue on `#E8F1FC` 5.35:1, success green on `#E7F6EC` 4.80:1 — pass AA; body passes; borders 1.34:1 faint.

**Fix next**
Localize to `Pelacakan HPP`, `Total Biaya`, `Rata-rata`, `Biaya Bulanan`; add back navigation if pushed; center max-width 900px column; raise stat labels/sub to 13px and values to 20px; use 12px card gaps and 16px padding; use neutral/semantic colors consistently (blue total is informational, green average okay only if defined as positive).
