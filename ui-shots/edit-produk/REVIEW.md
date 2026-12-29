Review frame: `edit-produk-light-top.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px; centered form x=312..1128 (816px); fields ~46–48px, 16px column gutter, ~10–12px row gaps.
- Summary card y496–574 (~78px) padding 16px; component row y629–703 (~74px); footer bar fixed at y825.
- Bottom content (`Susu UHT` component row) is visibly clipped under the footer at 900px height.

**Typography**
- Field text 15px; floating labels 11–12px; section heading `Komponen Produk` 16px w700; summary labels 12px muted, values 15px w600; footer buttons 14px w600.
- Summary values 15px are okay; labels too small.

**Contrast**
- Body/muted/accent all pass; green `Rp 15.300 (566.7%)` 10.0:1. Borders 1.34:1 too faint for 3:1 non-text.
- Filled label color muted 6.3:1 passes.

**Fix next**
Add 96px bottom padding to the scroll view so no component row is clipped; make floating labels 12–13px and inputs 48px; strengthen field border to ≥3:1. Keep 16px gaps; align summary card as 3 equal columns with 20px padding, and make footer buttons 40–44px tall, right-aligned.
