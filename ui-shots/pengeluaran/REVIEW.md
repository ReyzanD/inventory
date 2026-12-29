Review frame: `pengeluaran-light-top.png` (light, 1440×900).

**Spacing**
- PageHeader 76px with filter icon at far right. Total card y156–246 (~90px) x=264..1424 with ~16–20px padding; list cards y276–360 (~84px) and y368–452 (~84px) with 8px gaps, ~16px padding.
- Floating `+` FAB 64×64px at bottom-right (x=1364..1428) with 16px radius; overlaps potential content area.

**Typography**
- Title 22px w700; total label 13px muted + value ~26px w700 green; row title 15px w600; category 13px colored; date 12px muted; icons 18px.
- Date uses ISO `2026-12-17` while other screens use Indonesian `17 Desember 2026`; 12px date small.

**Contrast**
- Text passes; orange category `#8A5200`-ish on white ~6.4:1, green category ~5.4:1; button/total green 10.0:1.
- Icon-only edit/delete actions have no labels (color red delete pops, fine). Border 1.34:1 faint.

**Fix next**
Replace floating FAB with a labeled `Tambah Pengeluaran` button in PageHeader actions (36–40px) to remove content overlap; format date `17 Des 2026` at 13px; raise row meta to 13px; use 12px gaps and 16px padding; cap list width ~960px or add category/date columns. Keep total 26–28px.
