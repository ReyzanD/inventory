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
(current: **[docs/RILIS_1.5.0.md](docs/RILIS_1.5.0.md)**). This README is for
whoever builds and maintains the app.

## Release identity

| | |
|---|---|
| App name | BonInv |
| Application ID | `com.bonanno.boninv` |
| Kotlin package | `com.bonanno.boninv` (`MainActivity.kt`) |
| Version | `1.7.0` (`version: 1.7.0+10` in `pubspec.yaml`) |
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

Code: `lib/services/store_handoff_service.dart` (formats + import),
`lib/services/pos_export_service.dart` (save + share).

## Requirements

- Flutter with Dart SDK `^3.10.3` (the project targets the Flutter 3.x stable channel)
- Android SDK for building APKs (JDK 17)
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
assets/branding/    app icon used in the sidebar
docs/               user guide and historical fix notes
```

## Known limitations

- Local-only: no sync, no multi-device realtime. The JSON handoff is the sync.
- Settings require pressing the **save** icon (top-right or bottom of the page).
  Leaving with unsaved edits now asks whether to cancel, discard or save.
- A manual POS expense records money leaving the drawer (it lowers expected cash
  in the shift recap) but does not add stock; use Supplier → Tambah Stok for that.
  Suppliers are not part of the owner → cashier handoff file; only the database
  backup carries them.
- Auth screens (`login_screen.dart`, `signup_screen.dart`) exist from the original
  template but are not part of the startup flow; there are no user accounts.
- `flutter analyze` is clean and the full test suite passes (`flutter test`).
- Two Android devices are needed to exercise the cashier flow end to end.
