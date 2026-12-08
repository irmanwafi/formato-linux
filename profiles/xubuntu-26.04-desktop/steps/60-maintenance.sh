step_title() {
  printf 'Maintenance and cleanup'
}

step_plan() {
  say "Enable a weekly user Flatpak update timer when Flatpak is installed."
  say "Keep only two snap revisions."
  say "Remove unused packages and the apt cache."
  say "Record the account sign-in checklist for the user."
}

enable_flatpak_timer() {
  if ! have flatpak; then
    return 0
  fi
  local unit_dir="$HOME/.config/systemd/user"
  ensure_dir "$unit_dir"

  write_file_if_changed "$unit_dir/formato-flatpak-update.service" 0644 \
'[Unit]
Description=Update Flatpak applications
Documentation=file://'"$FORMATO_ROOT"'/docs/operations.md

[Service]
Type=oneshot
ExecStart=/usr/bin/flatpak update -y --noninteractive
Nice=10
IOSchedulingClass=idle'

  write_file_if_changed "$unit_dir/formato-flatpak-update.timer" 0644 \
'[Unit]
Description=Weekly Flatpak update
Documentation=file://'"$FORMATO_ROOT"'/docs/operations.md

[Timer]
OnCalendar=Sun 10:00
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target'

  if [ "${FORMATO_SESSION:-0}" != 1 ]; then
    record_action "Flatpak updates" "Log in, then run: systemctl --user daemon-reload && systemctl --user enable --now formato-flatpak-update.timer"
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] enable the Flatpak update timer"
    return 0
  fi

  soft "Reload user systemd" systemctl --user daemon-reload
  soft "Enable Flatpak timer" systemctl --user enable --now formato-flatpak-update.timer
}

step_apply() {
  enable_flatpak_timer

  if have snap; then
    soft "Snap revision retention" snap_set refresh.retain 2
  fi

  soft "Apt cleanup" apt_autoremove_clean

  record_action "Accounts" "Sign in to Chrome, Bitwarden, Discord, TradingView, VS Code, and Claude Code."

  say ""
  say "Disk usage:"
  df -h / | sed 's/^/  /'
  ok "Maintenance setup complete."
}
