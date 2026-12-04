#!/usr/bin/env bash
# BonInv — Linux install wizard.
#
# Runs from a handoff folder that contains ./app (the Flutter bundle), or from
# the self-extracting .run installer built by build-installer.sh.
#
#   bash install.sh            # graphical wizard (GTK via zenity), fallback to terminal
#
set -uo pipefail

APP_NAME="BonInv"
APP_ID="com.bonanno.boninv"
APP_VERSION="1.0.0"
APP_EXEC="boninv"

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$HERE/app"
DEFAULT_TARGET="$HOME/.local/share/$APP_NAME"
DATA_DIR="$HOME/.local/share/$APP_ID"

TARGET=""
WANT_MENU_ENTRY=1
WANT_DESKTOP_ICON=1
WANT_LAUNCH=1

# ---------------------------------------------------------------- ui helpers
if command -v zenity >/dev/null 2>&1 && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
  GUI=1
else
  GUI=0
fi

ui_info() {
  if [ "$GUI" = 1 ]; then zenity --info --title="$APP_NAME" --width=460 --text="$1"
  else printf '\n%b\n\n' "$1"; fi
}

ui_error() {
  if [ "$GUI" = 1 ]; then zenity --error --title="$APP_NAME" --width=460 --text="$1"
  else printf '\nERROR: %b\n\n' "$1" >&2; fi
}

ui_ask() { # ui_ask <text> -> 0 = yes
  if [ "$GUI" = 1 ]; then zenity --question --title="$APP_NAME" --width=460 --text="$1"
  else
    printf '\n%s [y/N] ' "$1"
    read -r answer
    case "$answer" in [yY]*) return 0 ;; *) return 1 ;; esac
  fi
}

ui_progress() { # ui_progress <percent> <message>
  if [ "$GUI" = 1 ]; then printf '%s\n# %s\n' "$1" "$2"
  else printf '  [%3s%%] %s\n' "$1" "$2"; fi
}

# ------------------------------------------------------------------ validate
if [ ! -x "$SRC_DIR/$APP_EXEC" ]; then
  ui_error "Folder aplikasi tidak ditemukan.\n\nJalankan installer ini dari folder hasil ekstrak (harus ada subfolder 'app' berisi berkas '$APP_EXEC')."
  exit 1
fi

# --------------------------------------------------------------- 1. welcome
if [ "$GUI" = 1 ]; then
  if ! zenity --question --title="Instalasi $APP_NAME" --width=520 \
    --ok-label="Lanjut" --cancel-label="Batal" \
    --text="<b>Selamat datang di $APP_NAME $APP_VERSION</b>\n\nAplikasi inventori dan kasir untuk toko atau kafe. Data disimpan di komputer ini, tanpa internet dan tanpa akun.\n\nInstaller ini akan menyalin aplikasi ke komputer Anda dan membuat ikon di menu aplikasi.\n\nLanjutkan?"; then
    exit 0
  fi
else
  printf '\n=== Instalasi %s %s ===\n' "$APP_NAME" "$APP_VERSION"
  ui_ask "Lanjutkan instalasi $APP_NAME?" || exit 0
fi

# ---------------------------------------------------- 2. choose install folder
if [ "$GUI" = 1 ]; then
  chosen="$(zenity --file-selection --directory --title="Pilih folder instalasi" \
    --filename="$HOME/.local/share/" 2>/dev/null)" || exit 0
  [ -n "$chosen" ] || exit 0
  TARGET="$chosen/$APP_NAME"
else
  printf '\nFolder instalasi [%s]: ' "$DEFAULT_TARGET"
  read -r answer
  if [ -n "$answer" ]; then TARGET="$answer"; else TARGET="$DEFAULT_TARGET"; fi
fi

if [ -e "$TARGET/$APP_EXEC" ]; then
  ui_ask "$APP_NAME sudah terpasang di:\n$TARGET\n\nTimpa dengan versi $APP_VERSION? Data lama tidak dihapus." || exit 0
elif [ -e "$TARGET" ] && [ -n "$(ls -A "$TARGET" 2>/dev/null)" ]; then
  ui_error "Folder tujuan sudah ada dan tidak kosong:\n$TARGET\n\nPilih folder lain."
  exit 1
fi

# ---------------------------------------------------------------- 3. options
if [ "$GUI" = 1 ]; then
  opts="$(zenity --list --checklist --title="Pilihan instalasi" --width=520 --height=260 \
    --text="Pilih yang ingin dibuat:" \
    --column="Pasang" --column="Keterangan" \
    TRUE "Ikon di menu aplikasi" \
    TRUE "Pintasan di desktop" \
    TRUE "Jalankan $APP_NAME setelah selesai" 2>/dev/null)" || exit 0
  WANT_MENU_ENTRY=0; WANT_DESKTOP_ICON=0; WANT_LAUNCH=0
  case "$opts" in *"menu aplikasi"*) WANT_MENU_ENTRY=1 ;; esac
  case "$opts" in *"Pintasan di desktop"*) WANT_DESKTOP_ICON=1 ;; esac
  case "$opts" in *"Jalankan"*) WANT_LAUNCH=1 ;; esac
else
  ui_ask "Buat ikon di menu aplikasi?" && WANT_MENU_ENTRY=1 || WANT_MENU_ENTRY=0
  ui_ask "Buat pintasan di desktop?" && WANT_DESKTOP_ICON=1 || WANT_DESKTOP_ICON=0
  ui_ask "Jalankan $APP_NAME setelah selesai?" && WANT_LAUNCH=1 || WANT_LAUNCH=0
fi

# ----------------------------------------------------------------- 4. install
install_app() {
  ui_progress 10 "Menyiapkan folder $TARGET"
  mkdir -p "$TARGET" || return 1

  ui_progress 35 "Menyalin aplikasi"
  cp -a "$SRC_DIR/." "$TARGET/" || return 1
  chmod +x "$TARGET/$APP_EXEC" || return 1

  ui_progress 60 "Menyalin panduan"
  for doc in "$HERE/PANDUAN_PENGGUNA.md" "$HERE/CARA_INSTALL_LINUX.md"; do
    [ -f "$doc" ] && cp -f "$doc" "$TARGET/"
  done
  mkdir -p "$TARGET/docs"
  [ -f "$HERE/PANDUAN_PENGGUNA.md" ] && cp -f "$HERE/PANDUAN_PENGGUNA.md" "$TARGET/docs/"

  ui_progress 75 "Membuat uninstaller"
  write_uninstaller "$TARGET/uninstall.sh" || return 1
  chmod +x "$TARGET/uninstall.sh"

  if [ "$WANT_MENU_ENTRY" = 1 ] || [ "$WANT_DESKTOP_ICON" = 1 ]; then
    ui_progress 85 "Membuat pintasan"
    write_launcher "$TARGET/.boninv.desktop"
  fi

  ui_progress 100 "Selesai"
  return 0
}

write_launcher() { # write_launcher <desktop-file path>
  local file="$1"
  cat > "$file" <<EOF
[Desktop Entry]
Type=Application
Name=$APP_NAME
GenericName=Inventori & Kasir
Comment=Inventori dan kasir untuk toko atau kafe
Exec=$TARGET/$APP_EXEC
Icon=$TARGET/data/flutter_assets/assets/branding/boninv_icon.png
Terminal=false
Categories=Office;Finance;
StartupWMClass=$APP_ID
EOF
  chmod +x "$file"
  if [ "$WANT_MENU_ENTRY" = 1 ]; then
    local apps_dir="$HOME/.local/share/applications"
    mkdir -p "$apps_dir" && cp -f "$file" "$apps_dir/$APP_ID.desktop"
  fi
  if [ "$WANT_DESKTOP_ICON" = 1 ]; then
    local desk; desk="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
    [ -n "$desk" ] && [ -d "$desk" ] || desk="$HOME/Desktop"
    if [ -d "$desk" ]; then
      cp -f "$file" "$desk/$APP_NAME.desktop" 2>/dev/null || true
      chmod +x "$desk/$APP_NAME.desktop" 2>/dev/null || true
      # GNOME requires the shortcut to be marked trusted
      command -v gio >/dev/null 2>&1 && gio set "$desk/$APP_NAME.desktop" metadata::trusted true 2>/dev/null || true
    fi
  fi
}

write_uninstaller() { # write_uninstaller <path>
  local file="$1"
  cat > "$file" <<EOF
#!/usr/bin/env bash
# Menghapus $APP_NAME yang dipasang oleh installer.
set -uo pipefail
INSTALL_DIR="$TARGET"
DATA_DIR="$DATA_DIR"
APP_NAME="$APP_NAME"
APP_ID="$APP_ID"
DESKTOP_FILE="\$HOME/.local/share/applications/\$APP_ID.desktop"

ask() {
  if command -v zenity >/dev/null 2>&1 && [ -n "\${DISPLAY:-}\${WAYLAND_DISPLAY:-}" ]; then
    zenity --question --title="Hapus \$APP_NAME" --width=460 --text="\$1"
  else
    printf '%b [y/N] ' "\$1"; read -r a; case "\$a" in [yY]*) return 0;; *) return 1;; esac
  fi
}

info() {
  if command -v zenity >/dev/null 2>&1 && [ -n "\${DISPLAY:-}\${WAYLAND_DISPLAY:-}" ]; then
    zenity --info --title="\$APP_NAME" --width=460 --text="\$1"
  else printf '\n%b\n\n' "\$1"; fi
}

ask "Hapus aplikasi \$APP_NAME dari komputer ini?" || exit 0

rm -f "\$DESKTOP_FILE"
rm -f "\$HOME/Desktop/\$APP_NAME.desktop" 2>/dev/null
rm -rf "\$INSTALL_DIR"

if ask "Hapus juga semua data toko (stok, produk, transaksi)?\\n\\nPilih Tidak bila Anda ingin memasang ulang dan memakai data yang sama."; then
  rm -rf "\$DATA_DIR"
  info "\$APP_NAME dan data toko sudah dihapus."
else
  info "\$APP_NAME sudah dihapus. Data toko tetap tersimpan di:\\n\$DATA_DIR"
fi
EOF
}

if [ "$GUI" = 1 ]; then
  install_app 2>&1 | zenity --progress --title="Instalasi $APP_NAME" --width=480 \
    --auto-close --no-cancel --percentage=0 --text="Menyiapkan instalasi..." || {
      ui_error "Instalasi gagal. Coba jalankan installer dari terminal untuk melihat pesan kesalahan."
      exit 1;
    }
else
  printf '\nMenginstal ke %s\n' "$TARGET"
  install_app || { ui_error "Instalasi gagal."; exit 1; }
fi

# ---------------------------------------------------------------- 5. finish
if [ "$WANT_LAUNCH" = 1 ] && [ -x "$TARGET/$APP_EXEC" ]; then
  nohup "$TARGET/$APP_EXEC" >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi

ui_info "Instalasi selesai.\n\nLokasi: $TARGET\nVersi: $APP_VERSION\n\nBuka lewat ikon $APP_NAME di menu aplikasi, atau jalankan:\n$TARGET/$APP_EXEC\n\nBaca PANDUAN_PENGGUNA.md untuk cara memakai aplikasi."
exit 0
