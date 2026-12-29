Review frame: `inventori-detail-light.png` (light, 1440×900; item detail dialog).

**Spacing**
- Modal 560×678px at x=440..1000, y=112..790, 20px radius, ~24px padding.
- Filter button 38px tall, stats cards ~100px tall with 16px gap, two info rows ~44px, history section starts y~593, empty icon 48px.
- At 900px height the modal uses 75% of viewport; content fits but is tight at top/bottom (112px/110px margins).

**Typography**
- Title 24px w700, subtitle 14px muted; stats label 12px, value 18px w700, sub 12px; info label 13px + value 16px w600; section title 16px w600; empty copy 14/12px.
- 12px stat labels and caption are small.

**Contrast**
- Success `#1B7A43` on `#E7F6EC` 4.80:1, danger 5.72:1, info 5.35:1 — pass AA (some barely).
- Bottom red snackbar leaks raw exception string `DatabaseException(error database_closed)`; contrast likely fine but message is developer-facing.

**Fix next**
Raise stat labels/captions to 13px, keep body 14px; use 16px gaps between sections, 12px between info rows. Add max-height (e.g. 80–84vh) with internal scroll. Replace the raw snackbar with friendly Indonesian retry copy (`Gagal memuat riwayat. Coba lagi.`) and wire a retry action; don't show internal exception class names.
