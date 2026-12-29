Review frame: `impor-transaksi-kasir-file-light-top.png` (light, 1440×900).

**Spacing**
- Same content as the shell version without the sidebar/top bar: header at x=24, card x=16..1424 y99–244 (~145px tall).
- No back affordance in the header; full-width 42px CTA spans 1,376px.

**Typography**
- Title 22px w700, subtitle 13px; card title 16px w600; helper 13px; button 14px w600.
- Identical copy/typography to `impor-transaksi-kasir`, which is good for parity.

**Contrast**
- Text passes AA (body 17.1:1, muted 6.3:1, white on green 10.0:1).
- Border on card remains 1.34:1 (subtle).

**Fix next**
Add a back arrow in the header (route is pushed without shell chrome). Center max-width 640px card with 24px padding and 16px gaps; shrink CTA to 220px or make a drop zone; add bottom padding. Keep identical copy/sizing to the shell variant.
