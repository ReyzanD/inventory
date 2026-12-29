# BonInv

**BonInv** (Bonanno Inventory) is an offline-first Flutter inventory and point-of-sale
app for a single small shop or café. One app fills two roles on two devices:

- **Pemilik (owner)** — manages stock, products, expenses and reports.
- **Kasir (cashier)** — only sells at the POS and hands the shift back to the owner.

There is no server and no account system. The role lives on the device
(Settings → *Peran Perangkat*), and the two devices exchange small JSON files
through WhatsApp, email, or a shared drive. Everything else is local SQLite.

End users should read **[docs/PANDUAN_PENGGUNA.md](docs/PANDUAN_PENGGUNA.md)**
(Indonesian user guide). Release notes live in `docs/RILIS_<versi>.md`
(current: **[docs/RILIS_1.7.7.md](docs/RILIS_1.7.7.md)**). This README is for
whoever builds and maintains the app.

## What is in 1.7.7

- **Windows auto-update fix**: update checks now use the Windows system proxy
  and fall back to PowerShell/.NET networking when Dart's TLS connection fails,
  so an online laptop no longer reports "no internet connection".
- **Clearer update errors**: failed checks report the real cause (connection,
  timeout, certificate/TLS, proxy, GitHub rate limit, or server status).
- **POS and receipts**: daily receipt numbers, barista ticket layout, the UI
  refresh, and the completed post-1.7.6 TODO items.

Details: `docs/RILIS_1.7.7.md`.

## What is in 1.7.6

- **Tutup shift**: rincian barang per metode pembayaran in the close-shift
  screen, cashier report, PDF, and shift history.
- **Tanya BonInv**: an offline owner-only chatbot with 19 ready-made questions
  answered from local data.
- **Windows auto-update**: the app checks GitHub Releases at startup, verifies
  the installer checksum, and can update itself; CI publishes releases on `v*`
  tags.
- **Inventory and stock opname**: redesigned inventory table/filter toolbar
  with pinned headers and Light/Dark support, plus a rebuilt stock opname
  screen.
- **Dashboard reports**: top products are ranked by actual units sold, and the
  dashboard cards open read-only reports instead of editable management forms.

Details: `docs/RILIS_1.7.6.md`.

## What is in 1.7.5

- **UI/UX pass**: clearer POS cart and payment dialog, keyboard shortcuts in
  POS and forms, thousand-separator currency input, fixed recipe units and
  photo hint, removed the duplicate POS banner.
- **Theme and shell**: semantic colour tokens, better dark-mode contrast,
  visible disabled buttons, minimum text size, grouped scrollable sidebar,
  and store name plus role chip in the top bar.

Details: `docs/RILIS_1.7.5.md`.

## What is in 1.7.4

- **New Laporan screen with two tabs**: **Laporan Penjualan** shows today's
  sales, cost, net income, comparison with yesterday, the previous 7 days with
  sales, and the transaction history with **Download** and **Rekap Hari Ini**.
  **Laporan Kasir** lists closed shifts by date; tap a shift to see its full
  detail (payment methods, cash summary, price adjustments, transaction info,
  sold products) with **Tidak / Tampil** toggles, plus print, share, and
  download. **Lihat Laporan Lengkap** opens the old profit/loss and cash flow
  reports.

Details: `docs/RILIS_1.7.4.md`.

## What is in 1.7.3

- **Bluetooth printing on Linux desktop**: the receipt dialog's Bluetooth button
  now also works on Linux. It lists printers paired in the system Bluetooth
  settings (via `bluetoothctl`) and sends the same ESC/POS receipt over an
  RFCOMM socket (via `python3`). Android and the other platforms keep using
  `print_bluetooth_thermal`.

Details: `docs/RILIS_1.7.3.md`.

## What is in 1.7.2

- **Product photos**: the product form can pick an image from storage. It is
  shrunk to 800 px, saved as JPEG in the app documents folder, and shown in the
  product list and the POS card on that device. Photos stay on the device; the
  `data_toko` file carries only the path, so another phone shows the plain icon.

Details: `docs/RILIS_1.7.2.md`.

## What is in 1.7.1

- **Bluetooth receipt printing**: the receipt dialog has a **Cetak Bluetooth**
  button that sends the ESC/POS receipt straight to a paired thermal printer
  (`print_bluetooth_thermal`). The chosen printer is remembered; Android 12+
  asks for the *Nearby devices* permission. The package prints text only through
  our own byte builder, so no image or QR rendering is needed.

Details: `docs/RILIS_1.7.1.md`.

## What is in 1.7.0

- **Void and refund** instead of delete: the sale stays, stock returns once, and
  reports show the net amount. Cashier side asks for the owner PIN.
- **Waste log** with a cost snapshot, shown as its own line in the profit report.
- **Daily shift summary** text to share, a receipt model with system print and
  PDF share, payment references, QRIS full screen, discount presets, and
  favourite products.
- **Safer handoff**: price changes, archived products and unsent shift files are
  tracked, and the cashier device shows when data was last synced.
- **Shopping list per supplier**, **sales analytics**, **purchase price history**,
  and a **monthly CSV export for the accountant**.
- **One icon pipeline**: every platform uses the Bonanno Coffee logo
  (`docs/ICON_SETUP.md`).

Details and database migrations are in the release notes.

## App icon

All launcher icons come from `assets/branding/boninv_icon_1024.png`. To rebuild
them after a logo change:

```bash
python3 tools/make_icons.py      # needs Python 3 and Pillow
```

The script writes the Android adaptive foreground and monochrome layers, runs
`flutter_launcher_icons`, and updates the web and Linux icons. See
`docs/ICON_SETUP.md`.

## Release identity

| | |
|---|---|
| App name | BonInv |
| Application ID | `com.bonanno.boninv` |
| Kotlin package | `com.bonanno.boninv` (`MainActivity.kt`) |
| Version | `1.7.7` (`version: 1.7.7+17` in `pubspec.yaml`) |
| Flavors | `regular` (BonInv), `pro` (BonInv Pro, ID suffix `.pro`) |

The app is **not published on Google Play**. Distribution is by installing the
signed APK directly; updates are new APKs installed over the old one, which only
works if the `versionCode` increases and the signing key stays the same.

## Handoff files

| Direction | File | Format (versioned JSON) |
|---|---|---|
| Owner → Cashier | `data_toko_<timestamp>.json` | products, inventory items, stock levels |
| Cashier → Owner | `shift_YYYYMMDD_HHMM.json` | transaction list for the shift |

- Catalog import never overwrites stock that already exists on the cashier device,
  so importing the same file twice cannot restore sold stock.
- Shift import is idempotent: transaction IDs already present are skipped and
  reported as *dilewati*, and the owner's stock is reduced once per transaction.
- Product IDs are preserved across the handoff, so repeated imports do not
  duplicate the catalog.
- Product photos are **not** in the handoff file. Only the path travels, and the
  cashier device ignores it when the file is missing.

Code: `lib/services/store_handoff_service.dart` (formats + import),
`lib/services/pos_export_service.dart` (save + share).

## Requirements

- Flutter with Dart SDK `^3.10.3` (the project targets the Flutter 3.x stable channel)
- Android SDK for building APKs (JDK 17)
- For Bluetooth printer on Linux desktop: `bluetoothctl` (BlueZ) and `python3`
- Nothing else; all data is local

```bash
flutter pub get
flutter analyze
```

## Running in development

```bash
flutter run -t lib/main.dart -d <device-id>          # regular flavor, debug
```

The app opens directly on the dashboard; there is no startup login. Role and
store settings are in **Pengaturan → Peran Perangkat**.

## Building a release APK

Signing reads `android/key.properties` and the keystore it points at. If that file
is missing, the release build falls back to the debug key — fine for testing,
**not** acceptable for a build you hand to the client.

```bash
# signed release, regular flavor
flutter build apk --release --flavor regular
# -> build/app/outputs/flutter-apk/app-regular-release.apk

# smaller per-ABI APKs (~25-30 MB each instead of ~83 MB)
flutter build apk --release --flavor regular --split-per-abi
```

Bump the build number before every handoff, e.g. `version: 1.0.1+2` in
`pubspec.yaml` (`+N` is the Android `versionCode`), otherwise Android may refuse
the update.

Verify a build before shipping:

```bash
$ANDROID_HOME/build-tools/<ver>/apksigner verify --print-certs app-regular-release.apk
$ANDROID_HOME/build-tools/<ver>/aapt dump badging app-regular-release.apk | head
```

Expected: signer CN from `boninv-release.jks`, `package: name='com.bonanno.boninv'`,
`application-label:'BonInv'`, launchable activity `com.bonanno.boninv.MainActivity`.

## Signing key (critical)

These are gitignored and **must** be backed up outside the repository:

- `android/keystore/boninv-release.jks`
- `android/key.properties` — `storePassword`, `keyPassword`, `keyAlias`, `storeFile`

Losing them means no future update can be installed over an existing install.
Keep the keystore and its passwords in separate secure locations, and give the
client a copy if they will own future releases.

## Installing on a device

1. Copy the APK to the phone (USB, WhatsApp, Drive).
2. Open it and allow *Install unknown apps* for that source when prompted.
3. Because Android 11+ hides `Android/data` from file managers, receiving a
   handoff file works best by sharing it to **Files/Downloads** or opening it
   from WhatsApp directly.

## Project layout

```
lib/
  screens/          one file per screen (dashboard, POS, cashier*, store_data, ...)
  services/         SQLite access, handoff formats, PDF/CSV export, logging
  providers/        inventory / POS / settings state (Provider + Riverpod)
  widgets/          shared UI, POS widgets, settings sections
  models/           inventory item, product, POS transaction, settings
android|ios|web|windows|macos|linux/
assets/branding/    logo used in the app (splash, sidebar)
assets/icon/        launcher icon sources (flat, adaptive foreground, monochrome)
tools/              helper scripts, e.g. make_icons.py
docs/               user guide and historical fix notes
```

## Known limitations

- Local-only: no sync, no multi-device realtime. The JSON handoff is the sync.
- Settings save by themselves about 400 ms after a change, so there is no save
  button to press. A role change asks for confirmation first.
- A manual POS expense records money leaving the drawer (it lowers expected cash
  in the shift recap) but does not add stock; use Supplier → Tambah Stok for that.
  Suppliers are not part of the owner → cashier handoff file; only the database
  backup carries them.
- Bluetooth printing uses the printers already paired in the operating system
  settings. The app cannot pair a printer for you, and there is no printer
  discovery screen. On Android the picker lists every paired Bluetooth device
  (headsets, car audio), so choose the printer by name. On Linux desktop it
  calls `bluetoothctl` and `python3`; if either is missing the dialog reports
  that Bluetooth is off. On Windows it reads the classic Bluetooth SPP virtual
  COM ports (`\Device\BthModem*`) from the `SERIALCOMM` registry key and sends
  ESC/POS bytes over Win32 serial APIs; the printer must already be paired in
  Windows Bluetooth settings. On iOS and macOS the plugin scans Bluetooth Low
  Energy devices instead of the paired list. Only Android and Linux were tried
  with a real printer (RPP02N); Windows is covered by unit tests with a fake
  backend and still needs a physical print check. Receipt logo and QRIS images
  are embedded in both the PDF and the ESC/POS raster (toggle QRIS printing per
  receipt in Settings). Printers that only speak USB or network are reached
  through the system print dialog.
- Product photos are per device. They are not part of the handoff file, so the
  cashier phone shows the plain product icon unless photos are added there too.
- `flutter analyze` is clean and the full test suite passes (`flutter test`).
- Two Android devices are needed to exercise the cashier flow end to end.
