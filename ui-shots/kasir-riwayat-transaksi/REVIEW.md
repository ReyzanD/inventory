Review frame: `kasir-riwayat-transaksi-light-top.png` (light, 1440×900).

**Spacing**
- Cashier banner 57px; header 22px w700 + 13px subtitle + refresh icon; list cards x=264..1424 with ~68px height, 12px gaps, 16px padding.
- Icon tile 44px; amount and kebab ~24px apart; ~500px empty below list.

**Typography**
- Row title 14px w600; meta 12px muted; amount 14px w600; same pattern as owner `daftar-transaksi-pos`.
- Meta at 12px is small; item count summary is concatenated with dots.

**Contrast**
- Text passes AA (title 17.1:1, meta 6.3:1); warning banner passes.
- Card outlines 1.34:1 faint; grouping relies on white-on-mint.

**Fix next**
Raise metadata to 13px and amount to 15px; use a max-width 960px list or table with date/time, method and item count columns; add 8px spacing before the kebab/40px hit target. Keep 12px card gaps; remove duplicate refresh icon if global top-bar reload exists or label it.
