Review frame: `inventori-light-top.png` (light, 1440×900).

**Spacing**
- PageHeader 76px; header action row 3 buttons (~38px tall, 8px gaps). Filter toolbar y154–198 (~44px tall) with ~12px gaps; table card y211–885 with 20px radius.
- Table header row ~42px; 4 data rows ~64px pitch, 16px padding; huge empty table body from y509 to y885 (~376px blank inside bordered card).

**Typography**
- Table header 12–13px w600 muted; name 14px w600 + 12px sub; chips 12px w500; amounts 14px; row action icons 18px.
- 12px sub-labels/meta are too small; `Harga Jual & Margin` column shows only `-` for every row.

**Contrast**
- Warning chip `#8A5200` on `#FFF4E0` 5.86:1 passes; success `#1B7A43` on `#E7F6EC` 4.80:1 passes AA only; muted 6.3:1 passes.
- Borders 1.34:1 are faint; row hover/selection not visible in static frame.

**Fix next**
Increase meta/chip text to 13px, table header 13px; remove or populate the empty `Harga Jual & Margin` column; let the table card hug rows or fill with an empty-state rather than 380px blank. Keep 64px rows and 12px cell gutters; strengthen table outline/borders toward 3:1 where they carry structure.
