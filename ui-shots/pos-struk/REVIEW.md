Review frame: `pos-struk-light.png` (light, 1440×900; transaction success dialog).

**Spacing**
- Modal 500×544px at x=470..970, y=178..722, 20px radius, ~24px padding; icon tile 40px; rows ~32–48px pitch; total block y508–552; print/share row 32px actions; bottom actions y652–696.
- Generous spacing; no clipping.

**Typography**
- Title `Transaction Completed` ~20px w700; date 12px muted; labels/values 12–13px; item title 13px w600; TOTAL 18px w700 green; action labels 12–13px.
- Almost all copy is English/Indonesian mixed: `Transaction Completed`, `Transaction ID`, `Items`, `Subtotal`, `TOTAL`, `Payment: Tunai`, `Cetak struk`, `Close`, `Undo Transaction`. 12px is small.

**Contrast**
- Text passes AA; green total 10.0:1; danger undo red 6.5:1; icon/text buttons green 10.0:1.
- No ratio failures; semantic colors clear.

**Fix next**
Localize all strings to Indonesian (`Transaksi Selesai`, `ID Transaksi`, `Item`, `Subtotal`, `Total`, `Pembayaran: Tunai`, `Tutup`, `Batalkan Transaksi`) and use 13–14px for row labels/values with 14–15px action labels; keep 24px padding, 20px radius, 12px section gaps. Use 14px for date (currently 12px).
