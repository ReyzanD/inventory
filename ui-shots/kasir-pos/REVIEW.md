Review frame: `kasir-pos-light-top.png` (light, 1440×900).

**Spacing**
- Cashier banner ~57px + PageHeader 76px; header action row packs 6 controls + kebab into ~670px with 8px gaps at 36–40px height.
- Cart pane x=1056..1440 (384px) with 1px left border; header 56px; empty state centered; footer pinned bottom ~145px.
- Product grid 4 columns, cards ~182×182px, 16px gaps; search 48px; chips 32px.

**Typography**
- Title 22px w700; subtitle 13px truncated with ellipsis (`...selesaikan pe...`).
- Product card title 13px w600, price chip 12px w600; cart empty title 14px w600, body 13px; disabled button 13px w700.
- Subtitle truncation hides meaning; 12px price chip is small.

**Contrast**
- Disabled `PROSES TRANSAKSI` text `#6B7772` on `#E4EAE7` is 3.82:1 — fails AA for 13px text.
- Banner warning passes; product initial colors (red/teal/purple/magenta) are decorative with white text, mostly fine for large glyphs but inconsistent semantics.

**Fix next**
Shorten/rewrap subtitle or move the long instruction to a tooltip; move secondary actions (`Impor`, `Ekspor`, `Riwayat`, `Pengeluaran`, `Jual Manual`) into an overflow menu or labeled toolbar to relieve crowding. Raise product title to 14px and price chip to 13px; fix disabled button foreground to ≥4.5:1 (e.g. `#55635E` on `#E4EAE7`). Keep cart width 384px and 16px grid gaps.
