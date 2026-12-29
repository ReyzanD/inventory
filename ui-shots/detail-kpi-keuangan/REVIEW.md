Review frame: `detail-kpi-keuangan-light.png` (light, 1440×900).

**Spacing**
- Header 22px w700 at x=16 with 13px subtitle; content column x=272..1168 (~896px centered).
- Summary card y92–188 (~96px), padding ~24px; list card y204–452 (~248px), rows ~48–56px with ~12px vertical padding.
- Summary card has ~600px dead space to the right of `Bulan Ini`.

**Typography**
- Big value 28px w700 (blue); label 13px muted; list product 14px w600, meta 12px muted, amount 14px w600; total row 14px w700. Meta 12px is small.

**Contrast**
- Info blue `#1D5FBF` on white is 6.1:1 and on `#E8F1FC` 5.35:1 — passes.
- Body 17.1:1, muted 6.3:1. Dividers at 1.34:1 are intentionally subtle but nearly invisible.

**Fix next**
Keep 896px max-width; raise meta to 13px and row vertical padding to 14–16px; left-align amount column consistently with tabular figures. Convert summary card into a horizontal KPI strip (icon 40px, value 28px, label 13px) and put period/context on the right to use the empty space. Use 24px gap between cards (currently 16px).
