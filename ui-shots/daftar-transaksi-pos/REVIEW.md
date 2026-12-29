Review frame: `daftar-transaksi-pos-light-top.png` (light, 1440×900).

**Spacing**
- Header title at x=24 (22px w700), subtitle 13px; refresh icon 24px at x≈1386.
- Cards run x=16..1424 (~1,408px) with ~68px height and ~12px gaps, ~16px internal padding.
- Amount and kebab sit ~24px apart at the far right; rest of card is empty.

**Typography**
- Row title ~14px w600; meta line ~12px muted (`18/12/2026 · 00:35 · Lain-lain · 1 item`); amount ~14px w600.
- 12px metadata is small; title/meta baseline gap ~4px is fine.

**Contrast**
- Title 17.1:1, meta 6.3:1, amounts 17.1:1 — all pass AA.
- Card boundary relies on subtle fill/border (border 1.34:1); okay as grouping, weak as separation.

**Fix next**
Constrain list to max-width ~960px or present a table with columns (`#`, items, date/time, method, total, action`); raise meta to 13px and amount to 15px semibold; align amounts to the right with tabular figures; add 8px between amount and kebab and make the kebab a 40px hit target.
