Review frame: `pos-light-top.png` (light, 1440×900; owner POS empty cart).

**Spacing**
- Shell PageHeader 76px; header action cluster of 7 controls + kebab in ~670px with 8px gaps, heights 36–38px.
- Cart pane fixed 384px (x=1056..1440), 1px left border; header 56px; footer docked ~145px. Product grid 4 columns ~182×182px cards, 16px gaps; search 48px; category chips 32px.

**Typography**
- Title 22px w700; subtitle 13px truncated (`...selesaikan pe...`); product title 13px w600; price chip 12px w600; cart header 14px w600; empty state 14px w600 / 13px body; disabled CTA 13px w700.
- Subtitle truncation and 12px price chips are weaknesses.

**Contrast**
- Disabled `PROSES TRANSAKSI` `#6B7772` on `#E4EAE7` = 3.82:1 fails AA; enabled primary white-on-green 10.0:1; body passes.
- Muted empty-state text passes 6.3:1; card borders 1.34:1 subtle.

**Fix next**
Shorten subtitle to one clear line or allow wrap to 2 lines; move secondary actions (`Jual Manual`, `Pengeluaran`, `Riwayat`, `Impor`, `Ekspor`) into labeled overflow menu, keeping `Tutup Shift` + search visible. Raise product title 14px/price chip 13px; use card width min 180px with 16px gaps; fix disabled-state contrast to ≥4.5:1. Keep 384px cart width and docked footer.
