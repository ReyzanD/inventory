Review frame: `pos-metode-pembayaran-light.png` (light, 1440×900; payment dialog).

**Spacing**
- Modal 560×580px at x=440..1000, y=160..740, 20px radius, ~24px padding.
- Header icon 36px + title; total box 80px tall; payment method chips 36px high in a wrap (4 chips + orphan `Lain-lain` on row 2); quick-amount chips 36px; amount field 48px; change strip 44px; footer buttons 44px with 12px gap.

**Typography**
- Title 18–20px w700; total label 12px, amount 30px w700 green; chips 13px w600; field label 12px + value 15px; change label 13px + value 16px w700; buttons 14px w600.
- `Uang diterima` floating label 12px; chips 13px acceptable but 12px label small.

**Contrast**
- Text passes; green amount/total `#014D2F` 10.0:1; selected chip accent border/text 10.0:1; disabled? none. White fields on mint with 1.34:1 outline faint.
- Green fills on total/change strips use accentSurface with accent text 8.69:1 — strong.

**Fix next**
Replace wrapping chips with an equal-width 3×2 grid (min 40px height) so `Lain-lain` is not orphaned; raise total to 32px, field label to 13px; keep 12px chip gaps and 16px between blocks; strengthen field border ≥3:1; keep footer buttons 44px and 12px gap.
