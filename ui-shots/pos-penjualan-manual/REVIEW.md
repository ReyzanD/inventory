Review frame: `pos-penjualan-manual-light-top.png` (light, 1440×900; `Tambah Item Manual` dialog).

**Spacing**
- Modal 484×632px at x=478..962, y=134..766, 20px radius, ~24px padding.
- Search field 53px tall; product picker list area ~190px tall showing 4 rows (~44px each), 4th row `Matcha Latte` clipped mid-line at y~480; then name/price/qty fields and subtotal, actions at y~718.

**Typography**
- Title 24px w600; helper 12–13px muted; list rows 13px; floating labels 11px; field text 15px; subtotal label 12px, value 14px; buttons 14px w600.
- Clipped list row is a visual bug; 11–12px helper/labels small.

**Contrast**
- Text passes; white on green 10.0:1; muted 6.3:1; focused border high contrast; unselected fields border 1.34:1 faint.
- No contrast failures.

**Fix next**
Give the product list a fixed height with clean clipping + scrollbar/fade (e.g., 3.5 rows is odd; use 4×48=192px card with padding), or collapse it behind search; raise labels/helper to 13px and row text to 14px with 48px rows; keep 12px between fields and 20px before actions; shrink modal width? 484–520 is okay, height can hug content better.
