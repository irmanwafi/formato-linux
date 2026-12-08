#!/usr/bin/env bash
# XFCE, GTK, Plank, wallpaper, and MIME helpers.
# Constants are intentionally simple so a future profile can override them.

FORMATO_GTK_THEME="${FORMATO_GTK_THEME:-WhiteSur-Dark}"
FORMATO_ICON_THEME="${FORMATO_ICON_THEME:-WhiteSur-dark}"
FORMATO_CURSOR_THEME="${FORMATO_CURSOR_THEME:-WhiteSur-cursors}"
FORMATO_UI_FONT="${FORMATO_UI_FONT:-Inter 10}"
FORMATO_MONO_FONT="${FORMATO_MONO_FONT:-JetBrains Mono 10}"
FORMATO_WM_THEME="${FORMATO_WM_THEME:-WhiteSur-Dark}"
FORMATO_BUTTON_LAYOUT="${FORMATO_BUTTON_LAYOUT:-CHM|}"
FORMATO_PLANK_SCHEMA="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"

xfconf_ensure() {
  local channel="$1"
  local prop="$2"
  local type="$3"
  local value="$4"
  if is_dry_run; then
    detail "[dry-run] xfconf $channel $prop=$value"
    return 0
  fi
  if xfconf-query -c "$channel" -p "$prop" >/dev/null 2>&1; then
    run_logged "xfconf $channel $prop" xfconf-query -c "$channel" -p "$prop" -s "$value"
  else
    run_logged "xfconf $channel $prop" xfconf-query -c "$channel" -p "$prop" -n -t "$type" -s "$value"
  fi
}

xfconf_get() {
  xfconf-query -c "$1" -p "$2" 2>/dev/null | head -n 1 || true
}

gsettings_set() {
  local schema="$1"
  local key="$2"
  local value="$3"
  if ! have gsettings; then
    detail "gsettings not installed; skipping $schema $key"
    return 0
  fi
  if ! gsettings get "$schema" "$key" >/dev/null 2>&1; then
    detail "gsettings key unavailable: $schema $key"
    return 0
  fi
  run_logged "gsettings $schema $key" gsettings set "$schema" "$key" "$value"
}

pick_theme() {
  local name
  for name in "$@"; do
    if [ -d "$HOME/.local/share/themes/$name" ] ||
       [ -d "$HOME/.themes/$name" ] ||
       [ -d "/usr/share/themes/$name" ]; then
      printf '%s\n' "$name"
      return 0
    fi
  done
  return 1
}

pick_icon() {
  local name
  for name in "$@"; do
    if [ -d "$HOME/.local/share/icons/$name" ] ||
       [ -d "$HOME/.icons/$name" ] ||
       [ -d "/usr/share/icons/$name" ]; then
      printf '%s\n' "$name"
      return 0
    fi
  done
  return 1
}

install_user_asset() {
  local source="$1"
  local dest="$2"
  if is_dry_run; then
    detail "[dry-run] install asset $dest"
    return 0
  fi
  if [ -f "$dest" ] && cmp -s "$source" "$dest"; then
    detail "unchanged asset: $dest"
    return 0
  fi
  if ! backup_path "$dest"; then
    error "Refusing to replace $dest without a backup."
    return 1
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$source" "$dest"
  chmod 0644 "$dest"
}

clone_pinned() {
  local url="$1"
  local ref="$2"
  local dest="$3"
  if is_dry_run; then
    detail "[dry-run] clone $url at $ref"
    return 0
  fi
  if printf '%s' "$ref" | grep -Eq '^[0-9a-f]{40}$'; then
    mkdir -p "$dest"
    git -C "$dest" init -q >/dev/null 2>&1 || return 1
    git -C "$dest" remote add origin "$url" >/dev/null 2>&1 || return 1
    git -C "$dest" fetch -q --depth 1 origin "$ref" >/dev/null 2>&1 || return 1
    git -C "$dest" checkout -q --detach FETCH_HEAD >/dev/null 2>&1 || return 1
    local actual
    actual="$(git -C "$dest" rev-parse HEAD 2>/dev/null || true)"
    [ "$actual" = "$ref" ] || return 1
  else
    git clone -q --depth 1 --branch "$ref" "$url" "$dest" >/dev/null 2>&1 || return 1
  fi
}

install_whitesur() {
  if [ -d "$HOME/.themes/WhiteSur-Dark" ] &&
     [ -d "$HOME/.local/share/icons/WhiteSur-dark" ] &&
     [ -d "$HOME/.local/share/icons/WhiteSur-cursors" ]; then
    detail "WhiteSur already installed."
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] install WhiteSur GTK, icons, and cursors"
    return 0
  fi

  local cache="$HOME/.cache/formato/src"
  mkdir -p "$cache"
  local gtk_src="$cache/WhiteSur-gtk-theme"
  local icon_src="$cache/WhiteSur-icon-theme"
  local cursor_src="$cache/WhiteSur-cursors"

  rm -rf "$gtk_src" "$icon_src" "$cursor_src"

  if ! clone_pinned "https://github.com/vinceliuice/WhiteSur-gtk-theme.git" "99247ecd219bdc1c7409baff062b4aafcf1102a7" "$gtk_src"; then
    warn "Could not download the WhiteSur GTK theme. Using the fallback."
    return 0
  fi
  if ! backup_path "$HOME/.config/gtk-4.0"; then
    warn "Could not back up the GTK 4 configuration. Using the fallback."
    return 0
  fi
  if ! backup_path "$HOME/.themes/WhiteSur-Dark"; then
    warn "Could not back up the existing WhiteSur theme. Using the fallback."
    return 0
  fi
  if ! run_logged "WhiteSur GTK installer" \
      bash "$gtk_src/install.sh" -c dark -m -l -d "$HOME/.themes"; then
    warn "WhiteSur GTK installer failed. Using the fallback."
    return 0
  fi

  if ! clone_pinned "https://github.com/vinceliuice/WhiteSur-icon-theme.git" "73d8040da51a9ed74e47c7366e7e9ff437601a5c" "$icon_src"; then
    warn "Could not download the WhiteSur icon theme. Using the fallback."
    return 0
  fi
  local icon_dir
  for icon_dir in WhiteSur WhiteSur-light WhiteSur-dark; do
    if [ -e "$HOME/.local/share/icons/$icon_dir" ] &&
       ! backup_path "$HOME/.local/share/icons/$icon_dir"; then
      warn "Could not back up the existing icon theme. Using the fallback."
      return 0
    fi
  done
  if ! run_logged "WhiteSur icon installer" \
      bash "$icon_src/install.sh" -d "$HOME/.local/share/icons"; then
    warn "WhiteSur icon installer failed. Using the fallback."
    return 0
  fi

  if ! clone_pinned "https://github.com/vinceliuice/WhiteSur-cursors.git" \
      "e190baf618ed95ee217d2fd45589bd309b37672b" "$cursor_src"; then
    warn "Could not download the WhiteSur cursor theme. Using the fallback."
    return 0
  fi
  if [ -e "$HOME/.local/share/icons/WhiteSur-cursors" ] &&
     ! backup_path "$HOME/.local/share/icons/WhiteSur-cursors"; then
    warn "Could not back up the existing cursor theme. Using the fallback."
    return 0
  fi
  if ! run_logged "WhiteSur cursor installer" bash "$cursor_src/install.sh"; then
    warn "WhiteSur cursor installer failed. Using the fallback."
    return 0
  fi

  if [ ! -d "$HOME/.themes/WhiteSur-Dark" ]; then
    warn "WhiteSur GTK theme directory is missing after install. Using the fallback."
    return 0
  fi
  detail "WhiteSur theme installed."
}

apply_gtk_settings() {
  local gtk_theme="$1"
  local icon_theme="$2"
  local cursor_theme="$3"

  xfconf_ensure xsettings /Net/ThemeName string "$gtk_theme"
  xfconf_ensure xsettings /Net/IconThemeName string "$icon_theme"
  xfconf_ensure xsettings /Gtk/CursorThemeName string "$cursor_theme"
  xfconf_ensure xsettings /Gtk/FontName string "$FORMATO_UI_FONT"
  xfconf_ensure xsettings /Gtk/MonospaceFontName string "$FORMATO_MONO_FONT"

  local gtk3="$HOME/.config/gtk-3.0/settings.ini"
  local gtk4="$HOME/.config/gtk-4.0/settings.ini"
  local content="[Settings]
gtk-theme-name=${gtk_theme}
gtk-icon-theme-name=${icon_theme}
gtk-font-name=${FORMATO_UI_FONT}
gtk-cursor-theme-name=${cursor_theme}
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1"
  write_file_if_changed "$gtk3" 0644 "$content"
  write_file_if_changed "$gtk4" 0644 "$content"

  gsettings_set org.gnome.desktop.interface color-scheme prefer-dark
  gsettings_set org.gnome.desktop.interface gtk-theme "$gtk_theme"
  gsettings_set org.gnome.desktop.interface icon-theme "$icon_theme"
  gsettings_set org.gnome.desktop.interface cursor-theme "$cursor_theme"
  gsettings_set org.gnome.desktop.interface cursor-size 24
  gsettings_set org.gnome.desktop.interface font-name "$FORMATO_UI_FONT"
  gsettings_set org.gnome.desktop.interface monospace-font-name "$FORMATO_MONO_FONT"
}

apply_window_manager() {
  local wm_theme="$1"
  xfconf_ensure xfwm4 /general/theme string "$wm_theme"
  xfconf_ensure xfwm4 /general/button_layout string "$FORMATO_BUTTON_LAYOUT"
  xfconf_ensure xfwm4 /general/title_font string "Inter Bold 9"
  xfconf_ensure xfwm4 /general/title_alignment string "center"
  xfconf_ensure xfwm4 /general/use_compositing bool true
}

apply_panel_style() {
  local ids id
  ids="$(xfconf-query -c xfce4-panel -p /panels -l 2>/dev/null |
    sed -n 's#^/panels/panel-\([0-9][0-9]*\)/.*#\1#p' | sort -u)"
  if [ -z "$ids" ]; then
    warn "No XFCE panel found. Panel styling skipped."
    return 0
  fi
  for id in $ids; do
    xfconf_ensure xfce4-panel "/panels/panel-${id}/size" uint 32
    xfconf_ensure xfce4-panel "/panels/panel-${id}/background-style" uint 0
    xfconf_ensure xfce4-panel "/panels/panel-${id}/position-locked" bool true
    xfconf_ensure xfce4-panel "/panels/panel-${id}/length" double 100
  done
}

apply_wallpaper() {
  local source="$FORMATO_ROOT/assets/wallpaper/formato-dark.svg"
  local dest="$HOME/.local/share/backgrounds/formato/formato-dark.svg"
  install_user_asset "$source" "$dest"

  local props prop count=0
  props="$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$' || true)"
  if [ -z "$props" ]; then
    warn "No XFCE desktop wallpaper property found. Set the wallpaper manually."
    return 0
  fi
  while IFS= read -r prop; do
    [ -n "$prop" ] || continue
    xfconf_ensure xfce4-desktop "$prop" string "$dest"
    count=$((count + 1))
  done <<EOF
$props
EOF

  props="$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/image-style$' || true)"
  while IFS= read -r prop; do
    [ -n "$prop" ] || continue
    xfconf_ensure xfce4-desktop "$prop" uint 5
  done <<EOF
$props
EOF
  detail "Wallpaper applied to ${count} monitor workspace(s)."
}

apply_desktop_appearance() {
  local gtk_theme icon_theme cursor_theme wm_theme
  if ! backup_path "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"; then
    error "Could not back up the XFCE configuration channels."
    return 1
  fi
  if ! backup_path "$HOME/.config/dconf/user"; then
    error "Could not back up the dconf database."
    return 1
  fi

  gtk_theme="$(pick_theme "$FORMATO_GTK_THEME" Greybird-dark Greybird || printf 'Greybird')"
  icon_theme="$(pick_icon "$FORMATO_ICON_THEME" WhiteSur Papirus-Dark Papirus hicolor || printf 'hicolor')"
  cursor_theme="$(pick_icon "$FORMATO_CURSOR_THEME" Adwaita default || printf 'default')"
  wm_theme="$(pick_theme "$FORMATO_WM_THEME" Greybird || printf 'Greybird')"

  if [ "$gtk_theme" != "$FORMATO_GTK_THEME" ]; then
    warn "WhiteSur not available. Using GTK theme: $gtk_theme"
  fi

  apply_gtk_settings "$gtk_theme" "$icon_theme" "$cursor_theme"
  apply_window_manager "$wm_theme"
  apply_panel_style
  apply_wallpaper

  if have xfce4-panel; then
    if ! run_logged "restart XFCE panel" xfce4-panel -r; then
      warn "Could not restart the XFCE panel. Log out and back in."
    fi
  fi
}

plank_desktop_file() {
  local candidate
  for candidate in "$@"; do
    if [ -f "/usr/share/applications/$candidate" ] ||
       [ -f "$HOME/.local/share/applications/$candidate" ] ||
       [ -f "/var/lib/flatpak/exports/share/applications/$candidate" ] ||
       [ -f "$HOME/.local/share/flatpak/exports/share/applications/$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

pin_launcher() {
  local key="$1"
  shift
  local desktop path launcher_dir launcher
  desktop="$(plank_desktop_file "$@" || true)"
  if [ -z "$desktop" ]; then
    detail "Plank launcher not pinned (desktop file missing): $key"
    return 0
  fi
  if [ -f "/usr/share/applications/$desktop" ]; then
    path="/usr/share/applications/$desktop"
  elif [ -f "$HOME/.local/share/applications/$desktop" ]; then
    path="$HOME/.local/share/applications/$desktop"
  elif [ -f "/var/lib/flatpak/exports/share/applications/$desktop" ]; then
    path="/var/lib/flatpak/exports/share/applications/$desktop"
  else
    path="$HOME/.local/share/flatpak/exports/share/applications/$desktop"
  fi

  launcher_dir="$HOME/.config/plank/dock1/launchers"
  ensure_dir "$launcher_dir"
  launcher="$launcher_dir/${key}.dockitem"
  write_file_if_changed "$launcher" 0644 "[PlankDockItemPreferences]
Launcher=file://${path}"
}

install_plank_config() {
  if ! have plank; then
    warn "Plank is not installed. Dock setup skipped."
    return 0
  fi

  if ! backup_path "$HOME/.config/dconf/user"; then
    error "Could not back up the dconf database before Plank setup."
    return 1
  fi

  local plank_theme="Default"
  if [ -d "$HOME/.themes/WhiteSur-Dark/plank" ]; then
    plank_theme="Gtk+"
  fi

  gsettings_set "$FORMATO_PLANK_SCHEMA" position bottom
  gsettings_set "$FORMATO_PLANK_SCHEMA" alignment center
  gsettings_set "$FORMATO_PLANK_SCHEMA" items-alignment center
  gsettings_set "$FORMATO_PLANK_SCHEMA" icon-size 48
  gsettings_set "$FORMATO_PLANK_SCHEMA" theme "$plank_theme"
  gsettings_set "$FORMATO_PLANK_SCHEMA" hide-mode none
  gsettings_set "$FORMATO_PLANK_SCHEMA" pinned-only false
  gsettings_set "$FORMATO_PLANK_SCHEMA" lock-items false
  gsettings_set "$FORMATO_PLANK_SCHEMA" zoom-enabled true
  gsettings_set "$FORMATO_PLANK_SCHEMA" zoom-percent 130
  gsettings_set "$FORMATO_PLANK_SCHEMA" show-dock-item false

  if ! gsettings get "$FORMATO_PLANK_SCHEMA" position >/dev/null 2>&1; then
    write_file_if_changed "$HOME/.config/plank/dock1/settings" 0644 "[Dock1]
Theme=${plank_theme}
IconSize=48
Position=3
HideMode=0
PinnedOnly=false
LockItems=false
ZoomEnabled=true
ZoomPercent=130"
  fi

  pin_launcher "01-google-chrome" google-chrome.desktop google-chrome-stable.desktop
  pin_launcher "02-firefox" firefox_firefox.desktop firefox.desktop
  pin_launcher "03-files" thunar.desktop org.xfce.thunar.desktop
  pin_launcher "04-code" code.desktop
  pin_launcher "05-terminal" xfce4-terminal.desktop org.xfce.terminal.desktop
  pin_launcher "06-bitwarden" bitwarden_bitwarden.desktop bitwarden.desktop
  pin_launcher "07-discord" discord.desktop
  pin_launcher "08-tradingview" tradingview_tradingview.desktop tradingview.desktop
  pin_launcher "09-writer" libreoffice-writer.desktop
  pin_launcher "10-vlc" vlc.desktop
  pin_launcher "11-artcraft" ai.storyteller.artcraft-launcher.desktop

  write_file_if_changed "$HOME/.config/autostart/plank.desktop" 0644 '[Desktop Entry]
Type=Application
Name=Plank
Comment=Dock
Exec=plank
Icon=plank
Terminal=false
Hidden=false
NoDisplay=true
X-GNOME-Autostart-enabled=true'

  if is_dry_run; then
    detail "[dry-run] restart Plank"
    return 0
  fi
  if pgrep -x plank >/dev/null 2>&1; then
    pkill -x plank >/dev/null 2>&1 || true
    sleep 1
  fi
  nohup plank >/dev/null 2>&1 &
  detail "Plank started."
}

set_default_app() {
  local mime="$1"
  shift
  local desktop
  desktop="$(plank_desktop_file "$@" || true)"
  if [ -z "$desktop" ]; then
    detail "Default not set for $mime (no desktop file among: $*)"
    return 0
  fi
  run xdg-mime default "$desktop" "$mime"
}

apply_mime_defaults() {
  local browser_desktop
  local mime_file
  for mime_file in "$HOME/.config/mimeapps.list" "$HOME/.local/share/applications/mimeapps.list"; do
    if ! backup_path "$mime_file"; then
      error "Could not back up $mime_file before changing defaults."
      return 1
    fi
  done

  browser_desktop="$(plank_desktop_file google-chrome.desktop google-chrome-stable.desktop || true)"
  if [ -n "$browser_desktop" ]; then
    run xdg-settings set default-web-browser "$browser_desktop"
    set_default_app text/html google-chrome.desktop google-chrome-stable.desktop
    set_default_app application/xhtml+xml google-chrome.desktop google-chrome-stable.desktop
    set_default_app x-scheme-handler/http google-chrome.desktop google-chrome-stable.desktop
    set_default_app x-scheme-handler/https google-chrome.desktop google-chrome-stable.desktop
  else
    warn "Chrome is not installed; the default browser was left unchanged."
  fi

  set_default_app application/pdf atril.desktop org.mate.atril.desktop
  set_default_app application/zip engrampa.desktop org.mate.engrampa.desktop
  set_default_app application/x-7z-compressed engrampa.desktop org.mate.engrampa.desktop
  set_default_app application/x-rar engrampa.desktop org.mate.engrampa.desktop
  set_default_app application/x-tar engrampa.desktop org.mate.engrampa.desktop
  set_default_app application/gzip engrampa.desktop org.mate.engrampa.desktop
  set_default_app application/x-xz engrampa.desktop org.mate.engrampa.desktop

  set_default_app video/mp4 vlc.desktop
  set_default_app video/x-matroska vlc.desktop
  set_default_app video/x-msvideo vlc.desktop
  set_default_app video/webm vlc.desktop
  set_default_app video/quicktime vlc.desktop
  set_default_app audio/mpeg vlc.desktop
  set_default_app audio/flac vlc.desktop
  set_default_app audio/ogg vlc.desktop
  set_default_app audio/x-wav vlc.desktop

  set_default_app application/msword libreoffice-writer.desktop
  set_default_app application/vnd.openxmlformats-officedocument.wordprocessingml.document libreoffice-writer.desktop
  set_default_app application/vnd.ms-excel libreoffice-calc.desktop
  set_default_app application/vnd.openxmlformats-officedocument.spreadsheetml.sheet libreoffice-calc.desktop
  set_default_app application/vnd.ms-powerpoint libreoffice-impress.desktop
  set_default_app application/vnd.openxmlformats-officedocument.presentationml.presentation libreoffice-impress.desktop
  set_default_app application/vnd.oasis.opendocument.text libreoffice-writer.desktop
  set_default_app application/vnd.oasis.opendocument.spreadsheet libreoffice-calc.desktop
  set_default_app application/vnd.oasis.opendocument.presentation libreoffice-impress.desktop
}
