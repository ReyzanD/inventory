#!/usr/bin/env bash
# Builds a single self-extracting installer file for Linux:
#   handoff/BonInv-<version>-linux-installer.run
#
# The .run file contains install.sh, the Flutter bundle and the user guide, so
# the client only needs one file. Requires a release build first:
#   flutter build linux --release
set -euo pipefail

APP_VERSION="${APP_VERSION:-1.0.0}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BUNDLE="$ROOT/build/linux/x64/release/bundle"
OUT_DIR="$ROOT/handoff"
OUT="$OUT_DIR/BonInv-$APP_VERSION-linux-installer.run"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

[ -x "$BUNDLE/boninv" ] || {
  echo "Bundle not found at $BUNDLE — run: flutter build linux --release" >&2
  exit 1
}

mkdir -p "$STAGE/app"
cp -a "$BUNDLE/." "$STAGE/app/"
cp -f "$ROOT/installer/linux/install.sh" "$STAGE/install.sh"
cp -f "$ROOT/docs/PANDUAN_PENGGUNA.md" "$STAGE/PANDUAN_PENGGUNA.md"
cp -f "$ROOT/installer/linux/CARA_INSTALL_LINUX.md" "$STAGE/CARA_INSTALL_LINUX.md"
chmod +x "$STAGE/install.sh"

mkdir -p "$OUT_DIR"
cat > "$OUT" <<'HEADER'
#!/usr/bin/env bash
# BonInv — self-extracting Linux installer.
#
# Usage:
#   bash BonInv-1.0.0-linux-installer.run
#
# Extracts the payload to a temporary folder, runs the install wizard, then
# removes the temporary folder. Nothing is written outside the chosen install
# location and ~/.local/share/applications.
set -uo pipefail

SELF="$0"
PAYLOAD_LINE=$(awk '/^__BONINV_PAYLOAD_BELOW__$/ { print NR + 1; exit }' "$SELF")
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/boninv-install.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT

tail -n "+$PAYLOAD_LINE" "$SELF" | tar xz -C "$TMP_DIR" || {
  echo "Gagal mengekstrak paket installer." >&2
  exit 1
}

bash "$TMP_DIR/install.sh" "$@"
exit 0
__BONINV_PAYLOAD_BELOW__
HEADER

tar cz -C "$STAGE" . >> "$OUT"
chmod +x "$OUT"

echo "Built $OUT"
du -h "$OUT"
