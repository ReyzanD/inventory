Review frame: `detail-transaksi-pos-light.png` (light, 1440×900; dialog over list).

**Spacing**
- Modal 600×604px at x=420..1020, y=148..752, 20px radius, ~24px padding.
- Info rows ~24px apart; inner product box and inventory box 12px padded with 12px gap; footer text buttons at y~658, ~20px from bottom.

**Typography**
- Dialog title ~20px w700; info labels 13px muted, values 14px w600; box headers 14px w600; item line 13px + 12px muted; `TOTAL` 16px w700 green.
- `-0.150 liter` danger red 13px; danger action 13px.

**Contrast**
- Semantic boxes use info `#1D5FBF` on `#E8F1FC` 5.35:1 and warning `#8A5200` on `#FFF4E0` 5.86:1 — pass.
- Danger red on white 6.5:1 passes; all body text passes.

**Fix next**
Reduce modal to ~560px wide / hug height with 20px padding, put label/value rows on a 32px pitch, increase box padding to 14–16px and item meta to 13px. Right-align footer actions in a row (`Tutup` secondary, `Hapus Transaksi` danger) with 40px height and 12px gap.
