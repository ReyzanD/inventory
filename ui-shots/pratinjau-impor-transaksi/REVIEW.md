Review frame: `pratinjau-impor-transaksi-light-top.png` (light, 1440×900).

**Spacing**
- Standalone 44px green bar (`Review & Edit Transactions`, 18px w600 white); summary card only 208px wide centered at top (x=616..824, y=71–209, ~138px tall, 16px padding).
- Transaction card full-width x=16..1424 at y229–299 (~70px tall); huge blank middle; bottom bar 87px tall with `Cancel` ~462px wide and `Import Transactions` ~932px wide.

**Typography**
- English copy throughout (`Review & Edit Transactions`, `Summary`, `Transactions: 1`, `Total Items: 1`, `Total Value`, `Transaction 1`, `Cancel`, `Import Transactions`) in Indonesian app.
- Summary title 18–20px; body 13px; transaction title 14px w600 + 12px meta; buttons 14px w600. `Total Value: Rp 36.000` 15px w600 green.

**Contrast**
- Text passes; green/white 10.0:1; red delete icon 6.5:1; muted 6.3:1.
- No ratio failures.

**Fix next**
Localize all labels to Indonesian; turn summary into a horizontal 4-stat strip at max-width ~900px (or card width 320–400px) and constrain transaction list width; raise meta to 13px; move bottom actions into right-aligned 160–200px buttons with 12px gap rather than two huge full-width buttons. Use 16px padding and 12px card gaps, keep 44–48px bar.
