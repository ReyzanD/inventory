Review frame: `laporan-detail-shift-light-top.png` (light, 1440×900; shift detail modal).

**Spacing**
- Modal 512×756px at x=464..976, y=72..828 — 84% of viewport height with no visible scroll indicator.
- Sections separated by 1px dividers; header 24px padding; bottom action bar uses two 36px circular icons + one wide 36px button.
- Dense vertical stack: ~16 sections/rows between y150 and y760.

**Typography**
- Title 20px w700 + 12px `Kasir` label + 12px badge; section labels/rows 12–13px; values 13px w600; section headings 14px w700; toggle `Tidak/Tampil` 12px; formula caption 12px.
- 12px is used heavily for critical financial rows — too small.

**Contrast**
- Text passes AA; success badge `#1B7A43` on `#E7F6EC` 4.80:1 borderline; formula strip muted green text on mint passes.
- Dividers 1.34:1 very faint.

**Fix next**
Cap modal height at 80vh with a scrollable body; raise financial row labels/values to 13–14px and captions to 13px; give the `Tidak/Tampil` segmented control 32–36px height; make footer buttons 40px tall (icon buttons 40×40) with 12–16px gaps. Widen modal slightly to 520–560px and add 16–20px section padding.
