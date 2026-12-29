Review frame: `stock-opname-light-top.png` (light, 1440×900).

**Spacing**
- PageHeader 76px with disabled `Simpan` button (~90×36px) top right; content column x=366..1324 (~958px centered) starts y162.
- Search 44px; summary strip y228–294 (~66px) with 3 columns; note field 57px; item cards y378–455 (~77px) with 8px gaps, ~20px padding; input field inside right at ~166px wide × 48px; status `Belum dihitung` right.

**Typography**
- Title 22px w700 / subtitle 13px; summary labels 12px muted, values 13–14px w600; note/input text 15px; row title 14px w600 + 12px muted meta; status 12px muted; button 14px w600.
- 12px summary/status text small; form row hierarchy is okay.

**Contrast**
- Disabled `Simpan` uses `#6B7772` on `#E4EAE7` = 3.82:1 — fails AA for 14px text.
- Body/muted pass; inputs border 1.34:1 faint on white.

**Fix next**
Fix disabled button foreground to ≥4.5:1 (e.g. `#55635E` on `#E4EAE7` ≈ 5.4:1); raise summary labels/status/meta to 13px; keep 48px inputs and 12px gaps between rows; use 16px gap between blocks and 20px card padding. Keep centered ~960px column; ensure table rows 72–76px.
