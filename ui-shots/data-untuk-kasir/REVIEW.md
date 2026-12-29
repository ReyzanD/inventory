Review frame: `data-untuk-kasir-light-top.png` (light, 1440×900).

**Spacing**
- Store info card y162–244 (~82px tall), stats/CTA card y268–467 (~198px tall); both x=264..1424 with ~20–24px padding and ~16px gaps between cards.
- Stats are 2 centered columns; CTA spans ~1,112px wide with ~42px height; helper line centered beneath.
- Rest of 900px viewport (~430px) is empty.

**Typography**
- Title 22px w700 / subtitle 13px; store name 18px w700; description 13px muted.
- Stat numbers 24px w700, labels 12px muted; helper 12px muted. Labels/helper are small.

**Contrast**
- Muted text 6.3:1 on white, body 17.1:1, white on green 10.0:1 — all pass AA.
- Card boundary is low contrast (1.34:1 border on mint), but white-on-mint separation is adequate.

**Fix next**
Center a max-width ~640px column (16px vertical gaps), keep store card 16px padded, make stats 20px numbers + 13px labels, limit CTA to ~240px wide (or full width inside a 480px card), and raise helper copy to 13px. Use the empty lower area for a 3-step "how sharing works" row rather than leaving ~430px blank.
