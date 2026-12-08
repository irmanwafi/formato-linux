step_title() {
  printf 'Security, updates, and recovery'
}

step_plan() {
  say "Enable UFW: deny incoming, allow outgoing."
  say "Enable automatic security updates and weekly apt cache cleanup."
  say "Limit the system journal to 500 MB."
  say "Enable SSD TRIM when an SSD is present."
  say "Install Timeshift for system snapshots; destination setup is manual."
  say "Report an active SSH server instead of disabling it silently."
}

enable_auto_upgrades() {
  write_file_if_changed "/etc/apt/apt.conf.d/20auto-upgrades" 0644 \
'APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";'

  local unit
  for unit in apt-daily.timer apt-daily-upgrade.timer; do
    if systemctl cat "$unit" >/dev/null 2>&1; then
      soft "Enable $unit" systemctl_enable_now "$unit"
    fi
  done
}

configure_firewall() {
  if ! backup_path /etc/ufw; then
    error "Could not back up the UFW configuration."
    return 1
  fi
  if systemctl is-active --quiet ssh 2>/dev/null || systemctl is-active --quiet sshd 2>/dev/null; then
    warn "An SSH server is active. Allowing OpenSSH so remote support is not cut off."
    ufw_allow_openssh
  fi
  ufw_defaults
  ufw_enable
}

step_apply() {
  apt_install_file "$PROFILE_PACKAGE_DIR/security.txt"
  apt_install_optional_file "$PROFILE_PACKAGE_DIR/security-optional.txt"

  configure_firewall
  enable_auto_upgrades

  if has_ssd; then
    soft "SSD TRIM timer" systemctl_enable_now fstrim.timer
  fi

  write_file_if_changed "/etc/systemd/journald.conf.d/formato.conf" 0644 \
'[Journal]
SystemMaxUse=500M'
  soft "Restart journald" restart_journald

  if have timeshift; then
    record_action "Backup" "Open Timeshift, select a backup disk, and enable scheduled snapshots."
  fi

  if systemctl is-active --quiet ssh 2>/dev/null || systemctl is-active --quiet sshd 2>/dev/null; then
    record_action "SSH server" "SSH is active. Disable it if remote access is not required."
  fi

  if ! root_encrypted; then
    record_action "Disk encryption" "Root is not encrypted. Plan full-disk encryption for the next reinstall."
  fi

  local ufw_state
  ufw_state="$(ufw_status_line)"
  say "Firewall: ${ufw_state:-unknown}"
  ok "Security and recovery step complete."
}
