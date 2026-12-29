Review frame: `edit-bahan-light.png` (light, 1440×900).

**Spacing**
- Green AppBar 56px (title 18px w600 white); form column x=312..1128 (~816px) starting y=82.
- Inputs ~46–48px tall with ~10–12px vertical gaps; 2-column rows use 16px gutter; checkbox rows start y~485; footer bar 76px with actions right.
- Bottom footer sits 4px below content? fine, but scroll area needs extra bottom padding.

**Typography**
- Floating labels ~11–12px; field text 15px; helper/caption 12px; total line 13px w600; footer buttons 14px w600.
- Floating labels at 11px are below comfortable desktop size and hard to scan.

**Contrast**
- Text passes (body 17.1:1, muted labels 6.3:1 on white); total green 10.0:1; button white on green 10.0:1.
- Input outlines `#D8E0DC` on white are 1.34:1 — below the 3:1 non-text requirement; fields rely on white fill over mint.

**Fix next**
Set label text to 12–13px, field height 48px, consistent 16px gaps and 24px section gaps; strengthen input border to at least 3:1 (e.g. `#9AA8A3`) while keeping focus 2px green. Give the scroll view 96px bottom padding so the last checkbox never collides with the fixed footer; align Batal/Perbarui as 40–44px buttons.
