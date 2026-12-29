Review frame: `daftar-belanja-supplier-light.png` (light, 1440×900).

**Spacing**
- Only a single 14px sentence sits dead-center in a ~1,160×760px empty body.
- No icon, max-width container, or action; the empty state reads like a rendering failure rather than a state.

**Typography**
- Shell PageHeader 22px w700 / 13px subtitle is correct.
- Empty-state copy ~14px regular muted; no heading or supporting line to establish hierarchy.

**Contrast**
- Muted `#55635E` on mint background passes (~6.0:1), but using the same muted weight for the only message lowers emphasis.
- No interactive element is present.

**Fix next**
Add a centered empty-state block (max-width 360px, ~48px icon, 16px w600 `#1A1C1B` title, 13px muted body, primary button `Lihat inventori`), vertically centered in the content area. Keep 24px/16px gutters and ensure the block does not inherit the full-page blankness.
