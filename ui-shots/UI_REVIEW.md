# BonInv UI Review — per-screen frame feedback

Each `ui-shots/<screen>/REVIEW.md` reviews one full-resolution 1440×900 light frame for spacing, typography, and contrast. Dark frames use the same layout with `AppColors.dark`; token contrast passes except where noted.

## Cross-screen issues seen repeatedly
- **Disabled controls fail AA**: `#6B7772` on `#E4EAE7` = 3.82:1 in light (`pos`, `pos-mulai-shift`, `stock-opname`). Raise foreground to `#55635E` (~5.4:1) or darken surface.
- **Input borders fail WCAG 1.4.11**: `#D8E0DC` on white = 1.34:1 (and `#3D5450` on `#2A3F3C` = 1.38:1 in dark). Aim for ≥3:1 on form outlines.
- **Placeholder-only forms**: add forms hide labels once filled (`tambah-bahan`, `tambah-pengeluaran`, `tambah-produk`, `supplier-tambah`, POS dialogs). Use persistent 12–13px labels.
- **Centered forms vs full-bleed forms**: `edit-bahan`, `edit-produk`, `tambah-bahan`, `tambah-produk` use 816px centered columns; `edit-pengeluaran` / `tambah-pengeluaran` stretch to 1,408px and use oversized rows. Unify.
- **Header inconsistency**: `laporan`, `laporan-tab-kasir` use a 48px centered green AppBar instead of the 76px `PageHeader`; several standalone screens have no back arrow (`impor-transaksi-kasir-file`, `saran-restock`, `pelacakan-hpp`).
- **Wide-screen emptiness**: many list cards/CTAs span 1,100–1,408px with tiny content (`data-untuk-kasir`, `impor-transaksi-kasir`, `laporan-tab-kasir`, `supplier`, `saran-restock`). Cap forms/lists near 960px and CTAs near 220px.
- **Fixed footers clip content**: `edit-produk`, `produk-resep`, `tambah-produk` hide rows under the footer at 900px height; add ~96px bottom padding.
- **Tiny type**: many labels/meta/helpers use 11–12px. Minimum 13px for desktop metadata, 14px for body/table rows.
- **Localization leaks**: `notifikasi` (Low Stock Alert), `pos-struk` (Transaction Completed), `pratinjau-impor-transaksi`, `pelacakan-hpp` (Inventory Cost Tracking) mix English.

## Per-screen reviews

- [analisis-penjualan](analisis-penjualan/REVIEW.md)
- [backup-restore](backup-restore/REVIEW.md)
- [daftar-belanja-supplier](daftar-belanja-supplier/REVIEW.md)
- [daftar-transaksi-pos](daftar-transaksi-pos/REVIEW.md)
- [dashboard](dashboard/REVIEW.md)
- [dashboard-keuangan](dashboard-keuangan/REVIEW.md)
- [data-untuk-kasir](data-untuk-kasir/REVIEW.md)
- [detail-kpi-keuangan](detail-kpi-keuangan/REVIEW.md)
- [detail-supplier](detail-supplier/REVIEW.md)
- [detail-transaksi-pos](detail-transaksi-pos/REVIEW.md)
- [edit-bahan](edit-bahan/REVIEW.md)
- [edit-pengeluaran](edit-pengeluaran/REVIEW.md)
- [edit-produk](edit-produk/REVIEW.md)
- [first-run-setup](first-run-setup/REVIEW.md)
- [impor-transaksi-kasir](impor-transaksi-kasir/REVIEW.md)
- [impor-transaksi-kasir-file](impor-transaksi-kasir-file/REVIEW.md)
- [inventori](inventori/REVIEW.md)
- [inventori-buang-stok](inventori-buang-stok/REVIEW.md)
- [inventori-detail](inventori-detail/REVIEW.md)
- [kasir-data-toko](kasir-data-toko/REVIEW.md)
- [kasir-pos](kasir-pos/REVIEW.md)
- [kasir-riwayat-transaksi](kasir-riwayat-transaksi/REVIEW.md)
- [kasir-stok](kasir-stok/REVIEW.md)
- [kasir-tutup-kasir](kasir-tutup-kasir/REVIEW.md)
- [laporan](laporan/REVIEW.md)
- [laporan-detail-shift](laporan-detail-shift/REVIEW.md)
- [laporan-keuangan-lengkap](laporan-keuangan-lengkap/REVIEW.md)
- [laporan-rekap-hari-ini](laporan-rekap-hari-ini/REVIEW.md)
- [laporan-tab-kasir](laporan-tab-kasir/REVIEW.md)
- [notifikasi](notifikasi/REVIEW.md)
- [pelacakan-hpp](pelacakan-hpp/REVIEW.md)
- [pengaturan](pengaturan/REVIEW.md)
- [pengaturan-pin-pemilik](pengaturan-pin-pemilik/REVIEW.md)
- [pengeluaran](pengeluaran/REVIEW.md)
- [pos](pos/REVIEW.md)
- [pos-bill-terbuka](pos-bill-terbuka/REVIEW.md)
- [pos-keranjang](pos-keranjang/REVIEW.md)
- [pos-metode-pembayaran](pos-metode-pembayaran/REVIEW.md)
- [pos-mulai-shift](pos-mulai-shift/REVIEW.md)
- [pos-pengeluaran-manual](pos-pengeluaran-manual/REVIEW.md)
- [pos-penjualan-manual](pos-penjualan-manual/REVIEW.md)
- [pos-referensi-pembayaran](pos-referensi-pembayaran/REVIEW.md)
- [pos-struk](pos-struk/REVIEW.md)
- [pos-tahan-bill](pos-tahan-bill/REVIEW.md)
- [pratinjau-impor-transaksi](pratinjau-impor-transaksi/REVIEW.md)
- [produk](produk/REVIEW.md)
- [produk-resep](produk-resep/REVIEW.md)
- [riwayat-shift](riwayat-shift/REVIEW.md)
- [riwayat-transaksi](riwayat-transaksi/REVIEW.md)
- [saran-restock](saran-restock/REVIEW.md)
- [splash](splash/REVIEW.md)
- [stock-opname](stock-opname/REVIEW.md)
- [supplier](supplier/REVIEW.md)
- [supplier-tambah](supplier-tambah/REVIEW.md)
- [tambah-bahan](tambah-bahan/REVIEW.md)
- [tambah-pengeluaran](tambah-pengeluaran/REVIEW.md)
- [tambah-produk](tambah-produk/REVIEW.md)
