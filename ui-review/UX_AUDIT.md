# BonInv Desktop UI/UX Audit

Reviewed on the real desktop build (Linux/Windows widget tree, 1920×1200 maximised,
plus a 1366×768 laptop check), dark theme, with demo data loaded.
Screenshots: `screenshots/`.

The overall impression is the one you described: it works, but it still reads like a
phone inventory app stretched onto a desktop. Features are there, yet several are
hard to find, hard to scan, or actively misleading once the window is wide.

---

## P0 — Looks broken / blocks the user

### 1. POS cart panel is visually detached and clipped
`04-pos.png` — the cart header renders as a floating dark box ("Keranjang / 0 items")
that overlaps the POS body instead of sitting on the panel, the panel is the same
colour as the page (no edge, no shadow), and the empty-state line "Tambah produk untuk
memulai transaksi" runs off the right window edge. This is the screen a cashier stares
at all day.

**Fix direction:** one opaque cart column with a fixed 360–400 px width, a real header
row, item list, totals block pinned to the bottom and a full-width "Bayar" button.
Give it a distinct surface colour + 1 px border so it reads as a separate pane.

### 2. Invisible text in dark mode (contrast failure)
- `06-expenses.png` — the screen total (**Rp 10.850.000**) is near-black on the dark
  background; effectively unreadable.
- `11-settings.png` — the form fields show as empty outlined boxes: labels/hints
  (`Nama Toko / Kafe`, `Nama Kasir`, `PIN`) are invisible until focused. On desktop the
  user cannot tell what each box is for.
- `03-products.png` — secondary numbers ("COGS: Rp 34.270", "-34.7% keuntungan") are
  grey on grey and a **negative** margin is not coloured as a warning.

**Fix direction:** drive colours from theme tokens (`onSurface`, `onSurfaceVariant`)
instead of hard-coded `Colors.black87` / `Colors.grey`; enforce WCAG AA (4.5:1) in both
themes; always-visible labels (floating label above the field, not inside it).

### 3. Sidebar hides features on a normal laptop screen
`14-window-1366x768-dashboard.png` — at 1366×768 the rail ends at "Impor Transaksi
Kasir"; **Notifikasi and Pengaturan are below the fold** with no scrollbar, no fade,
no indication. Window default is 1280×720, i.e. features are hidden out of the box.

**Fix direction:** group the rail into sections, allow it to scroll with a visible
thumb, collapse to icons on narrow widths, or move low-frequency items into a pinned
footer ("Pengaturan", profile/store block).

### 4. Breadcrumb is clipped by every screen header
All screenshots (e.g. `01-dashboard.png`, `05-financial-dashboard.png`): the
"Beranda › **Dashboard**" strip is overlapped by the screen's app bar, so the second
crumb is half-hidden. The shell also repeats the same title three times
(rail item, breadcrumb, app bar).

**Fix direction:** either remove the breadcrumb (only two levels exist, the rail
already shows position) or render it inside the header as a subtitle. One title,
one place.

---

## P1 — Usable, but makes features hard to find or use

### 5. Flat 11-item rail with no hierarchy
Daily tasks (POS, Inventori), money (Keuangan, Pengeluaran), data transfer (Data untuk
Kasir, Impor Transaksi Kasir) and system (Notifikasi, Pengaturan) all look identical.
New users have no idea where the "send data to cashier" loop starts or ends.

**Fix direction:** 3–4 labelled groups, e.g. **Operasional** (POS, Inventori, Produk),
**Keuangan** (Dashboard Keuangan, Pengeluaran, Laporan), **Tukar Data** (Data untuk
Kasir, Impor Transaksi Kasir), **Sistem** (Notifikasi, Pengaturan) — plus a small
onboarding hint on the two transfer screens.

### 6. No desktop affordances
- Icon-only app-bar actions with no labels or tooltips (PDF, import, export, refresh,
  sync, clear) — `04-pos.png` has five ambiguous icons in one row.
- No keyboard path: no Ctrl+K search, no shortcuts for new product / pay / save,
  no visible focus rings, Enter/Esc do nothing in dialogs.
- Inventory and products are **card grids**, not tables: cannot sort by column,
  compare costs side by side, multi-select, or bulk-edit — the things a shop owner
  does on a PC.
- No right-click context menus, no drag-and-drop for the JSON files the app is built
  around, no remembered window size/position.

**Fix direction:** table view for Inventori/Produk/Transaksi above ~1100 px (sortable
headers, sticky header, row actions on hover), card view below. Add a global search /
command palette, a shortcut cheat-sheet, labelled icon buttons with tooltips, and
drop zones on the two import screens.

### 7. Layout has no maximum width or density
`01-dashboard.png`, `05-financial-dashboard.png` — cards stretch to 500 px with large
empty interiors; the profit-margin number is ~60 px tall; chart cards leave half their
height blank; KPI tiles use blue/green/purple/amber with no meaning attached.
Nothing tells the eye where to start.

**Fix direction:** content max-width (~1440 px) centred, 12-column grid, 3–4 KPI tiles
per row at fixed 180–220 px height, charts at 220–260 px, semantic colours
(green = good, amber = attention, red = bad) rather than decorative ones.

### 8. Two "histories" and overlapping names
Menu **Riwayat Transaksi** = stock movements; **Daftar Transaksi POS** (hidden behind
an icon in POS) = sales. "Data untuk Kasir" vs "Impor Transaksi Kasir" are also easy
to mix up. Nothing in the UI says which direction the files travel.

**Fix direction:** name by object and direction — "Riwayat Stok", "Transaksi
Penjualan", "Kirim Data ke Kasir →", "Terima Laporan dari Kasir ←" — and show the
same naming in the empty states and dialogs.

### 9. Dialogs are mobile-sized for desktop content
`12-dialog-variant.png` — a ~900×600 sheet for four choices, most of it empty, no
pre-selected option and no explicit confirm button (tapping a row is the only path).
`13-dialog-addons.png` — same shell for a single checkbox, with **English** buttons
("Confirm", "Cancel") inside an Indonesian app.

**Fix direction:** max 420–520 px wide, height hugged to content, radio list with the
first option pre-selected, right-aligned Batal / Tambah buttons, Enter = confirm,
Esc = cancel.

### 10. Mixed languages and inconsistent headers
"Select Variant", "Select Add-ons", "Confirm", "Cancel", "Search products...",
"Total Inventory Value", "Low Stock Alert", "No transaction history found" appear in
an otherwise Indonesian app. Headers alternate between green (`05`), black (`01`,
`11`), and near-black gradient with a shadow, so screens feel like different apps.

**Fix direction:** all copy through `AppLocalizations`; one toolbar component with the
title, a one-line description and the primary action on the right.

---

## P2 — Polish that would make it feel finished

11. **Notifications** (`10-notifications.png`): nine near-identical "Low Stock Alert"
    blocks with full timestamps, no grouping by product, no "mark all read", no
    per-item action. Group by item, show one row per product with the latest state,
    add "Tambah stok" directly on the row.
12. **Empty states** (`09-cashier-import.png`, POS cart): icon + one line of text and
    a tiny hint. Add the primary button ("Pilih File Laporan Shift", "Lihat produk
    contoh") and a short explanation of what the file is.
13. **Dashboard semantics** (`01-dashboard.png`): "Total Biaya Inventori (Semua Waktu)"
    and "Total Biaya Inventori" show the same number; "Keuntungan Potensial" is
    negative without explanation. Add periods and tooltips, or drop duplicates.
14. **Financial dashboard** (`05`): "Profit Margin -1060.43%" is technically right but
    reads as a bug. Show "Rugi Rp 9.915.000" with the margin as secondary text.
15. **Role visibility:** the shell never shows the store name or the active role, and
    switching *Peran* to Kasir + save did not change the rail in this session (not even
    after restart). A desktop used by cashiers needs an always-visible role chip and a
    working, immediate switch.
16. **Theme switching:** selecting "Terang" changed the radio but not the UI; it only
    takes effect after saving. Preview instantly.
17. **Native window chrome:** light GTK/Windows title bar above a dark app; title
    "BonInv" duplicates the in-app brand. No tray/minimise behaviour, no print/receipt
    printer selection, no "where is my data" info in Settings.
18. **Missing but expected on desktop:** supplier management (screen exists, no entry
    point), user/profile (exists, unreachable), barcode field usable when no scanner
    (manual entry is available but hidden behind the same button that disappears).

---

## What a desktop-first redesign should cover

1. **Shell:** collapsible grouped rail + top bar (global search, store name, role chip,
   notification bell, primary action) + content area with max-width and consistent
   toolbar. One title per screen, no clipped breadcrumb.
2. **Density:** tables for Inventori / Produk / Transaksi / Pengeluaran above 1100 px,
   cards only on small windows; sticky headers, sortable columns, row actions, bulk
   selection.
3. **POS as a till:** fixed cart with totals and pay button always visible, product
   categories as tabs, keyboard-first, large touch targets, receipt preview.
4. **Data exchange made obvious:** the two transfer screens should mirror each other
   with arrows, drag-and-drop, last-transfer date and a clear "what happens next".
5. **One design language:** theme tokens for colour/type/spacing, semantic colours,
   AA contrast in both themes, one dialog pattern, all strings localised.
6. **Feedback:** skeletons instead of blank cards, toasts with Undo, explicit empty
   states, inline validation on forms, unsaved-changes warning on Settings.
7. **Windows specifics:** remembered window geometry, real menu/keyboard shortcuts,
   print + PDF output path, data folder shown in Settings, tray/hide behaviour.

Use the three documents together: this file for the problems, `APP_OVERVIEW.md` for
the feature map, `README.md` for the screenshot index.
