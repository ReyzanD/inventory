Review frame: `kasir-data-toko-light-top.png` (light, 1440×900).

**Spacing**
- Cashier shell banner y77–134 (~57px) sits above the page header; title block y~150–190; card 1 y231–309 (~78px), card 2 y338–442 (~104px), both full-width x=264..1424 with 16px gaps.
- CTA inside card 2 spans ~1,112px × 42px; helper centered beneath.

**Typography**
- Banner title 13px w600 warning; body 12–13px. Page title 22px w700, subtitle 13px; card title 18px w700; body 13px; CTA 14px w600; helper 12px.
- 12px banner/helper text is too small for desktop.

**Contrast**
- Warning text `#8A5200` on `#FFF4E0` 5.86:1 passes; body 17.1:1; white on green 10.0:1.
- Banner border low-contrast amber but fill/icon carry meaning.

**Fix next**
Bump banner body/helper to 13px and keep 12px only for dense metadata; center a max-width 640px column (cards full-width inside it), replace the 1,112px CTA with ~220px button or drop zone; use 16px vertical gaps and 20px card padding. Keep banner concise and avoid duplicating `Data Toko` instructions in both banner and card.
