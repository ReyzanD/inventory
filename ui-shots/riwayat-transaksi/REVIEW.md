Review frame: `riwayat-transaksi-light.png` (light, 1440×900).

**Spacing**
- PageHeader 76px; filter toolbar y152–196 (44px) with search + 2 filters, 12px gaps.
- Empty state centered around y490–620: 64px icon, title y581–602, body y614–628; large whitespace around it.

**Typography**
- Title 22px w700 / subtitle 13px; empty-state title 16px w600; body 13px muted; filter text 13–14px.
- Empty-state title uses muted grey instead of onSurface; hierarchy is weak.

**Contrast**
- Muted `#55635E` on mint (`#F3F8F5`) ≈6.0:1 passes, but headline should be `#1A1C1B` (17.1:1). Body muted passes.
- Toolbar white fields vs mint: border 1.34:1 faint.

**Fix next**
Make empty-state title `#1A1C1B` 16px w600, add 13px muted body and a clear primary CTA (`Catat stok`/`Tambah transaksi`); constrain empty block to max-width 360px with 12px gaps; raise filter borders toward 3:1 and keep controls 44px. Vertically center within remaining body minus toolbar (~16px top padding).
