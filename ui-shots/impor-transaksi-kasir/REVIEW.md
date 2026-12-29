Review frame: `impor-transaksi-kasir-light-top.png` (light, 1440×900).

**Spacing**
- Shell PageHeader 76px; single card y162–306 (~144px tall), ~20–24px padding, 20px radius.
- Card contains title row, 13px helper, then a ~42px full-width green button (x=280..1408) and ~55px bottom padding? helper-to-button gap ~18px.
- ~580px of empty canvas below the card.

**Typography**
- Page header 22px w700 / 13px subtitle; card title 15–16px w600 with icon; helper 13px muted; button 14px w600.
- Good sizes except 13px helper on full width is hard to read across ~1,100px.

**Contrast**
- Body 17.1:1, muted 6.3:1, white-on-green 10.0:1 — all pass AA.
- Border 1.34:1 faint but white card on mint reads fine.

**Fix next**
Center a 640px max-width card, 24px padding, wrap helper copy to ~60ch; replace the 1,112px button with a ~220px primary or a full-width drop zone for the shift JSON file, plus 16px vertical gaps. Use the lower area for a simple 3-step explanation (`Kasir tutup → file → impor`).
