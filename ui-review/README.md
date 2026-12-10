# BonInv UI Review Pack

A snapshot of the app as it exists today, captured from the **real desktop build**
(the same Flutter widget tree that ships on Windows), so you can write a redesign
prompt against something concrete.

## What's inside

| File | What it is |
| --- | --- |
| `APP_OVERVIEW.md` | What BonInv is, the two roles, the owner↔cashier file workflow, a screen-by-screen feature map, platform/data notes and the current design tokens. |
| `UX_AUDIT.md` | The review: prioritised (P0/P1/P2) desktop usability and visual problems, each tied to a screenshot, with a fix direction and a summary of what a desktop-first redesign should cover. |
| `screenshots/` | 14 full-resolution captures (1920×1200 unless noted) of the running app with demo shop data. |

## Screenshot index

| File | Screen |
| --- | --- |
| `screenshots/01-dashboard.png` | Owner dashboard: KPIs, category donut, inventory status, financial summary |
| `screenshots/02-inventory.png` | Inventori — raw material cards, low-stock badges |
| `screenshots/03-products.png` | Produk — product cards with price, COGS, margin, stock filter |
| `screenshots/04-pos.png` | POS — product grid + the broken/clipped cart panel |
| `screenshots/05-financial-dashboard.png` | Dashboard Keuangan — revenue/expense/profit, payment method donut |
| `screenshots/06-expenses.png` | Pengeluaran — list + invisible total (contrast bug) |
| `screenshots/07-transaction-history.png` | Riwayat Transaksi — stock movements |
| `screenshots/08-cashier-data.png` | Data untuk Kasir — export `data_toko_*.json` |
| `screenshots/09-cashier-import.png` | Impor Transaksi Kasir — import `shift_*.json` |
| `screenshots/10-notifications.png` | Notifikasi — repeated low-stock alerts |
| `screenshots/11-settings.png` | Pengaturan — store & role, language, theme |
| `screenshots/12-dialog-variant.png` | Variant picker dialog (oversized, English copy) |
| `screenshots/13-dialog-addons.png` | Add-on picker dialog (oversized, English copy) |
| `screenshots/14-window-1366x768-dashboard.png` | 1366×768 laptop window — Notifikasi/Pengaturan fall off the rail (before) |

### Shell redesign captures (current state)

| File | Screen |
| --- | --- |
| `screenshots/20-shell-dashboard.png` | New shell: grouped rail, top bar with search + store/role, consistent page header |
| `screenshots/21-shell-pos.png` | POS under the new shell |
| `screenshots/22-shell-search.png` | Global search (Ctrl+K) across menus, materials and products |
| `screenshots/23-shell-collapsed.png` | Collapsed icon rail, content reflowed |
| `screenshots/24-shell-1366x768.png` | 1366×768 with the expanded rail: all 11 items visible |

## How the captures were made

- Built the Linux desktop release (`flutter build linux --release`) — the widget tree
  is shared with the Windows build, only the runner differs.
- Seeded the local SQLite database with one realistic shop (10 raw materials,
  8 products with recipes/variants/add-ons, 8 POS transactions, 7 expenses,
  stock movements) so no screen is empty.
- Launched with `GDK_BACKEND=x11`, drove the real UI with synthetic pointer events,
  and captured each window with ImageMagick `import`.
- Two captures were added afterwards: the 1366×768 window check, and the two dialogs
  (`12`, `13`).

Limitations: dark theme only (switching to "Terang" in Settings did not repaint the
UI without saving), and the cashier role could not be activated — selecting *Kasir*
and saving left the owner menu in place, even after a restart. The cashier shell is
therefore described from the code, not photographed.

## Shell redesign — what changed

Implemented in `lib/widgets/shell/` + `lib/screens/responsive_dashboard_screen.dart`:

- **Grouped, collapsible sidebar** — Operasional / Keuangan / Riwayat & Data /
  Sistem (cashier: Kasir / Toko / Shift), scrolls when needed, collapses to a
  76 px icon rail with tooltips (`Ctrl+B`), footer shows the version.
- **Top bar** — global search (`Ctrl+K`) with a command-palette overlay over
  menus, materials and products; notification bell with the low-stock count;
  store name and role chip (Pemilik/Kasir) that opens Settings.
- **One page header for every screen** — `PageHeader` (title + description +
  actions) replaces the 14 different app bars, including the black gradient
  dashboard header and the plain `AppBar`s. The clipped breadcrumb is gone.
- **Navigation cleanup** — the flat 11-item menu is gone; "Dashboard Keuangan"
  and "Pengeluaran" sit under Keuangan, data handoff under Riwayat & Data.

The POS cart was rebuilt as a fixed 384 px pane: its own surface and left border,
a compact header with item count and clear action, and a **docked footer that
always shows totals and the pay button** (disabled while empty, so the layout
never jumps). Captures: `screenshots/25-pos-cart-empty.png`,
`screenshots/26-pos-cart-items.png`.

Still open from the audit: dark-mode contrast on totals/labels, and the oversized
variant/add-on dialogs.

## The five things worth fixing first

1. POS cart pane detached from its panel and clipped at the window edge.
2. Invisible text in dark mode (expense total, settings field labels, margins).
3. Sidebar hides Notifikasi/Pengaturan at 1366×768 and below.
4. Breadcrumb clipped behind every screen header (and the title stated three times).
5. Desktop still uses phone patterns: icon-only actions, card grids instead of
   sortable tables, no keyboard shortcuts, no drag-and-drop for the JSON handoff.

## Writing the redesign prompt

A prompt that lands well for this app usually states:

- **Shell**: grouped collapsible rail, top bar with global search, store name, role
  chip, notification bell, primary action; one consistent screen header.
- **Tables vs cards**: which lists become dense sortable tables (Inventori, Produk,
  Transaksi, Pengeluaran) and at what breakpoint cards return.
- **POS layout**: cart width, totals/pay placement, categories, keyboard behaviour.
- **Design language**: keep the emerald brand or change it, light/dark parity, target
  contrast, spacing scale, dialog sizing.
- **Windows details**: remembered window size, shortcuts, drag-and-drop import,
  printing, where the data folder lives.
- **Scope**: which screens are in the first pass (e.g. shell + POS + Inventori +
  Produk) so the rest can follow.
