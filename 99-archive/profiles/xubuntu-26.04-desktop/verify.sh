# Acceptance checks for the Xubuntu 26.04 desktop profile.
# Sourced by bin/formato; uses helpers from lib/verify.sh.

check_package_file() {
  local file="$1"
  local pkg
  while IFS= read -r pkg; do
    [ -n "$pkg" ] || continue
    check_pkg "$pkg"
  done <<EOF
$(read_list "$file")
EOF
}

verify_all() {
  V_PASS=0
  V_WARN=0
  V_FAIL=0

  say "System"
  check_equals "OS id" "$(os_id)" "xubuntu"
  check_equals "OS version" "$(os_version)" "26.04"
  check_equals "Architecture" "$(arch)" "x86_64"

  say ""
  say "Required packages"
  check_package_file "$PROFILE_PACKAGE_DIR/base.txt"
  check_package_file "$PROFILE_PACKAGE_DIR/apps-required.txt"
  check_package_file "$PROFILE_PACKAGE_DIR/desktop-required.txt"
  check_package_file "$PROFILE_PACKAGE_DIR/security.txt"

  say ""
  say "Applications"
  check_cmd google-chrome
  check_cmd code
  check_cmd discord
  check_cmd vlc
  if have claude || [ -x "$HOME/.local/bin/claude" ]; then
    check_pass "Claude Code CLI present"
  else
    check_fail "Claude Code CLI missing"
  fi
  check_snap tradingview
  check_snap bitwarden
  check_flatpak ai.storyteller.artcraft-launcher

  say ""
  say "Desktop"
  if [ "${FORMATO_SESSION:-0}" = 1 ] || session_available; then
    local theme icon_theme cursor_theme font wm_theme layout wallpaper_found
    theme="$(xfconf_get xsettings /Net/ThemeName)"
    icon_theme="$(xfconf_get xsettings /Net/IconThemeName)"
    cursor_theme="$(xfconf_get xsettings /Gtk/CursorThemeName)"
    font="$(xfconf_get xsettings /Gtk/FontName)"
    wm_theme="$(xfconf_get xfwm4 /general/theme)"
    layout="$(xfconf_get xfwm4 /general/button_layout)"

    case "$theme" in
      *WhiteSur*) check_pass "GTK theme: $theme" ;;
      Greybird*) check_warn "GTK theme fallback: $theme" ;;
      '') check_fail "GTK theme is not set" ;;
      *) check_warn "GTK theme is not WhiteSur: $theme" ;;
    esac

    case "$icon_theme" in
      WhiteSur*) check_pass "Icon theme: $icon_theme" ;;
      Papirus*) check_warn "Icon theme fallback: $icon_theme" ;;
      '') check_fail "Icon theme is not set" ;;
      *) check_warn "Icon theme is not WhiteSur: $icon_theme" ;;
    esac

    check_contains "UI font" "$font" "Inter"
    if [ -n "$cursor_theme" ]; then
      check_pass "Cursor theme: $cursor_theme"
    else
      check_fail "Cursor theme is not set"
    fi

    case "$wm_theme" in
      *WhiteSur*) check_pass "Window theme: $wm_theme" ;;
      Greybird*) check_warn "Window theme fallback: $wm_theme" ;;
      '') check_fail "Window theme is not set" ;;
      *) check_warn "Window theme is not WhiteSur: $wm_theme" ;;
    esac

    check_equals "Window button layout" "$layout" "CHM|"

    wallpaper_found=0
    while IFS= read -r value; do
      case "$value" in
        */formato/formato-dark.svg) wallpaper_found=1 ;;
      esac
    done <<EOF
$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E '/last-image$' | while IFS= read -r prop; do xfconf_query_value "$prop"; done)
EOF
    if [ "$wallpaper_found" = 1 ]; then
      check_pass "Wallpaper installed"
    else
      check_fail "Wallpaper property is not set to the formato asset"
    fi

    if have plank; then
      check_pass "Plank command present"
      if gsettings get "$FORMATO_PLANK_SCHEMA" position >/dev/null 2>&1; then
        check_equals "Plank position" "$(gsettings get "$FORMATO_PLANK_SCHEMA" position | tr -d "'")" "bottom"
        check_equals "Plank icon size" "$(gsettings get "$FORMATO_PLANK_SCHEMA" icon-size)" "48"
      fi
      local launcher_count
      launcher_count="$(find "$HOME/.config/plank/dock1/launchers" -maxdepth 1 -name '*.dockitem' 2>/dev/null | wc -l | tr -d '[:space:]')"
      if [ "$launcher_count" -ge 5 ]; then
        check_pass "Plank pinned launchers: $launcher_count"
      else
        check_warn "Plank has only $launcher_count pinned launchers"
      fi
      check_file "$HOME/.config/autostart/plank.desktop"
    else
      check_fail "Plank is not installed"
    fi

    check_contains "Default browser" "$(xdg-mime query default text/html 2>/dev/null || true)" "google-chrome"
    check_contains "Default PDF viewer" "$(xdg-mime query default application/pdf 2>/dev/null || true)" "atril"
    check_contains "Default video player" "$(xdg-mime query default video/mp4 2>/dev/null || true)" "vlc"
    check_contains "Default archive manager" "$(xdg-mime query default application/zip 2>/dev/null || true)" "engrampa"
  else
    check_warn "Desktop checks skipped: no graphical session"
  fi

  say ""
  say "Security and updates"
  local ufw_state auto_upgrades ssh_state
  ufw_state="$(ufw_status_line)"
  if [ -n "$ufw_state" ]; then
    case "$ufw_state" in
      *"Status: active"*) check_pass "UFW is active" ;;
      *) check_fail "UFW is not active: $ufw_state" ;;
    esac
  elif [ -r /etc/ufw/ufw.conf ] && grep -q '^ENABLED=no' /etc/ufw/ufw.conf 2>/dev/null; then
    check_fail "UFW is disabled in /etc/ufw/ufw.conf"
  elif [ -r /etc/ufw/ufw.conf ] && grep -q '^ENABLED=yes' /etc/ufw/ufw.conf 2>/dev/null; then
    if systemctl is-active --quiet ufw; then
      check_pass "UFW is enabled and running"
    else
      check_fail "UFW is enabled in config but its service is not active"
    fi
  else
    check_warn "UFW state needs sudo: run 'sudo ufw status'"
  fi

  if grep -q 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades 2>/dev/null; then
    check_pass "Unattended security updates are enabled"
  else
    check_fail "Unattended security updates are not enabled"
  fi

  check_file /etc/systemd/journald.conf.d/formato.conf

  if has_ssd; then
    if systemctl is-enabled fstrim.timer >/dev/null 2>&1; then
      check_pass "SSD TRIM timer is enabled"
    else
      check_fail "SSD TRIM timer is not enabled"
    fi
  fi

  if systemctl is-active --quiet ssh 2>/dev/null || systemctl is-active --quiet sshd 2>/dev/null; then
    check_warn "SSH server is active; review whether remote access is required"
  else
    check_pass "No SSH server is active"
  fi

  if have timeshift; then
    check_pass "Timeshift is installed"
    if [ -f /etc/timeshift/timeshift.json ]; then
      check_pass "Timeshift has a configuration file"
    else
      check_warn "Timeshift is not configured: choose a backup disk and schedule"
    fi
  else
    check_warn "Timeshift is not installed"
  fi

  if ! root_encrypted; then
    check_warn "Root filesystem encryption is not detected"
  fi

  if reboot_required; then
    check_warn "A reboot is required"
  fi

  local failed_services
  failed_services="$(systemctl --failed --no-legend 2>/dev/null | wc -l | tr -d '[:space:]')"
  if [ "$failed_services" -gt 0 ]; then
    check_warn "$failed_services failed systemd unit(s); run 'systemctl --failed'"
  else
    check_pass "No failed systemd units"
  fi

  say ""
  say "Summary: PASS $V_PASS  WARN $V_WARN  FAIL $V_FAIL"
  if [ "$V_FAIL" -gt 0 ]; then
    return 1
  fi
  if [ "${FORMATO_STRICT:-0}" = 1 ] && [ "$V_WARN" -gt 0 ]; then
    return 1
  fi
  return 0
}

xfconf_query_value() {
  xfconf-query -c xfce4-desktop -p "$1" 2>/dev/null || true
}
