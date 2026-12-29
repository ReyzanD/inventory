Review frame: `analisis-penjualan-light-top.png` (light, 1440×900).

**Spacing**
- Chart sits directly on the canvas with no card padding; the `Penjualan per jam` heading touches the top border and the `142K` tick collides with it (heading baseline ~y180, plot border y192).
- Plot area is only ~120px tall across ~1,160px width — a 10:1 aspect ratio that wastes the desktop canvas.
- List cards use ~16px padding with ~24px row pitch; value column hugs the right edge inconsistently.

**Typography**
- Page title 22px w700 / subtitle 13px is consistent with the shell.
- Chart title ~14px w500; tick labels ~12px; list item text 13px regular. All are 1–2px under a comfortable desktop reading size.
- Numbers should use tabular figures so `3×`, `2×`, `1×` align.

**Contrast**
- Axis/frame uses a hard 1px near-black stroke; gridlines are very pale (~1.3:1) and nearly vanish. Tick labels are muted (`#55635E`, 6.3:1 — passes).
- Cyan bar does not use the semantic accent token.

**Fix next**
Wrap the chart in a 20px-radius card with 20px padding, 16px w600 title, 240px plot height and muted 13px ticks; drop the black frame, use `AppColors.accent` for bars, and increase row height to 32px with 14px text. Also cap content width or add a second column for the three lists.
