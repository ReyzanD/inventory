Review frame: `backup-restore-light.png` (light, 1440×900).

**Spacing**
- Full-bleed stack of 5 cards at x=16..1424 (~1,408px wide); cards have ~20px padding and ~16px vertical gaps.
- Each card stretches ~1,400px while its content is a short label, one sentence and a button — large dead right side.
- Last `Status` card is empty (~80px of blank card).

**Typography**
- Standalone header title 22px w700; card titles ~16px w600; body 14px; helper/metadata ~12px muted.
- Button labels ~14px w600; fine, but the 12px `Backup terakhir` line is below desktop minimum.

**Contrast**
- Text meets AA: body `#1A1C1B` on white 17.1:1; muted helper 6.3:1; white on green button 10.0:1.
- Borders at 1.34:1 are barely visible around 20px-radius cards on mint `#F3F8F5`.

**Fix next**
Center a max-width ~880px column, arrange Backup/Restore as 2 columns on ≥1100px, give each card 24px padding and 16px gaps; raise helper text to 13px. Remove the empty `Status` card or show real status rows; make `Backup Otomatis` a real toggle/link instead of static copy.
