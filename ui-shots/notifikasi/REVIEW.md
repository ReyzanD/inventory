Review frame: `notifikasi-light-top.png` (light, 1440×900).

**Spacing**
- PageHeader 76px with `22px` title + 13px subtitle and mark-all-read icon top right.
- Notifications y144–229 (~85px) and y237–322 (~85px) with 8px gap, full-width x=264..1424, 4px red left accent, ~16px padding; icon circle 40px.
- List gap (8px) is tighter than other list screens (12px).

**Typography**
- Notification title 15px w600; body 13–14px; timestamp 12px muted; dismiss icon 20px.
- English copy (`Low Stock Alert`, `Es Batu has low stock: ... (threshold: 5.0 kg)`, `Just now`) in an Indonesian app.
- Timestamp 12px small.

**Contrast**
- Danger red on `#FDECEA` 5.72:1 and on white 6.5:1 passes; body passes 17.1:1; muted 6.3:1 passes.
- 4px red left strip + red icon tile double-encodes severity; acceptable but can be simplified.

**Fix next**
Localize copy to Indonesian (e.g. `Stok Menipis`, `Es Batu tersisa 2,0 kg (batas 5,0 kg)`, `Baru saja`), use 13px timestamp and 14px body; set 12px card gaps and 16px padding; add per-item action (`Tambah stok`) and group by product. Keep 4px accent stripe but use 20px radius consistently.
