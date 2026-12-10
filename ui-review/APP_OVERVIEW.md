# BonInv — App Description

> Written for the UI/UX redesign brief. Everything here is based on the code in
> `lib/` and on the running desktop build captured in `screenshots/`.

## 1. What the app is

**BonInv** is an offline inventory + point-of-sale app for small Indonesian shops
(cafés, warungs, small retail). It runs on Android and on Windows desktop from the
same Flutter codebase. There is no account, no server and no internet requirement:
all data lives in a local SQLite database on the device that created it.

The mental model is **one shop, two devices, two roles**:

| Role | Device | Job |
| --- | --- | --- |
| **Pemilik** (owner) | owner's PC / phone | Maintains raw materials (stock), products and recipes, records expenses, reads the numbers. |
| **Kasir** (cashier) | shop till PC / phone | Sells from a fixed price list, checks remaining stock, closes the shift and hands the sales file back. |

Because the two devices never talk to each other directly, they exchange **files**:

```
Owner                     Cashier
─────                     ───────
Products + stock  ──▶     data_toko_<date>.json   (Data untuk Kasir → Data Toko)
                          sells all day
Sales of the shift ◀──    shift_<date>.json       (Tutup Kasir → Impor Transaksi Kasir)
```

The owner's dashboard, stock counts and financial reports only become accurate
after the shift file has been imported. That loop is the core workflow of the
product and is currently not explained anywhere inside the UI.

## 2. Feature inventory (as built)

### Owner shell — 11 destinations

| # | Menu (as shown) | Screen | What the user does there |
| --- | --- | --- | --- |
| 1 | Dashboard | `dashboard_screen.dart` | KPI tiles (items, products, stock value, low stock), category donut, inventory status list, financial summary, top items / top products. PDF export icon. |
| 2 | Inventori | `inventory_screen.dart` | Card grid of raw materials: stock, unit, cost, selling price, expiry and "Low" badges. Search, category filter, sort, add item, per-item sheet with "Tambah Stok" and movement history. |
| 3 | Produk | `product_screen.dart` | Product cards with price, COGS and margin, stock slider filter, search, add/edit product incl. components (recipe), variants and add-ons. |
| 4 | POS | `pos_screen.dart` | Sell screen: product grid + search on the left, cart panel on the right. Variant/add-on dialogs, payment method dialog, receipt dialog with undo, import products, export transactions, sync with inventory. |
| 5 | Dashboard Keuangan | `financial_dashboard_screen.dart` | Revenue / expense / profit strip, profit-margin card, revenue by payment method donut, expenses by category donut, links to financial reports. |
| 6 | Pengeluaran | `expense_management_screen.dart` | Expense list by period with total, categories (rent, utilities, salary, supplies, marketing, maintenance, transport, other), add/edit/delete. |
| 7 | Riwayat Transaksi | `transaction_history_screen.dart` | Stock movement history (additions / deductions / transfers) with filters. |
| 8 | Data untuk Kasir | `store_data_screen.dart` | Shows what will be shared (materials, products), exports `data_toko_*.json` and shares it. |
| 9 | Impor Transaksi Kasir | `cashier_transactions_import_screen.dart` | Picks `shift_*.json` from the cashier, previews it, imports the transactions and reduces stock. |
| 10 | Notifikasi | `notification_screen.dart` | Feed of low-stock and expiry alerts. |
| 11 | Pengaturan | `settings_screen.dart` | Store & role (owner/cashier, store name, cashier name, owner PIN), language, theme, currency, stock thresholds, notifications, auto-backup, backup & restore, other tools. Save is manual (icon in the app bar). |

### Cashier shell — 5 destinations

`POS` · `Stok` (read-only) · `Data Toko` (import owner file) · `Riwayat Transaksi`
(POS transaction list) · `Tutup Kasir` (shift summary, share shift file, back to
owner mode with PIN).

### Reachable only as secondary screens

- **Daftar Transaksi POS** (`pos_transaction_list_screen.dart`) — opened from the
  receipt icon in the POS app bar; a second, separate "history" next to menu #7.
- **Laporan Keuangan / Reports** — from the financial dashboard.
- **Backup & Restore** — from Settings.
- **Barcode scanner** — Android only; on desktop the menu entry disappears.
- **Receipt / payment / variant / add-on dialogs**, product import preview.

### Present in the code but not reachable from the UI

`supplier_screen.dart` (+ supplier model, card, form), `user_profile_screen.dart`,
`login_screen.dart`, `signup_screen.dart`, `enhanced_dashboard.dart`,
`reports_screen.dart` (legacy). Suppliers in particular look like a finished
feature with no entry point.

## 3. Data & platform notes

- **Storage:** SQLite (`InventoryManagement.db`, 11 tables) via `sqflite` /
  `sqflite_common_ffi` on desktop; settings in `shared_preferences`. On Windows the
  database sits in `%APPDATA%\com.bonanno.boninv`; on Linux builds it is written to
  `<app>/.dart_tool/sqflite_common_ffi/databases/`.
- **State:** Riverpod (`settingsProvider`, inventory/POS product providers) with a
  legacy Provider layer still mounted alongside it.
- **Charts:** `fl_chart` donuts/bars. **PDF:** `pdf` + `printing`. **Files:**
  `file_picker`, `share_plus`, `csv`. **Localisation:** generated
  `AppLocalizations` (id + en), with many hard-coded strings still in widgets.
- **Desktop build:** `flutter build windows --release` + Inno Setup wizard
  (`installer/windows/BonInv.iss`), VC++ runtime check, Start Menu/desktop shortcut,
  data kept across uninstall.
- **Desktop limitations today:** no barcode scanning (feature is compiled out),
  data exchange is file-picker only, and the UI is still laid out like the phone
  app (see `UX_AUDIT.md`).

## 4. Design system as implemented

| Token | Current value |
| --- | --- |
| Primary | Emerald `#10B981` (dark mode `#047857`), teal `#14B8A6` secondary |
| Background | Light `#F0FDF4`; dark `#0D1B1A` |
| Card | `#F9FAFB` light / `#2A3F3C` dark, radius 20, flat (elevation 0) |
| Inputs | Radius 14, filled; label floats only when focused |
| Typography | Material defaults, but sizes/weights re-declared per widget (14/16/18/20/44 px mix) |
| Buttons | Filled 12 px radius, 14×28 padding, no visible focus/hover variants |
| Shell | Fixed left rail (240 px, collapses at <720 px), breadcrumb strip, per-screen app bar |

Screenshots show three different header treatments (green bar, black gradient bar,
black bar) depending on the screen, and the GTK/Windows title bar stays light while
the app runs dark.
