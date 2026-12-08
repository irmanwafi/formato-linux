step_title() {
  printf 'System update and base tools'
}

step_plan() {
  say "Update package lists and upgrade installed packages."
  say "Install base tools: curl, wget, git, jq, archives, rsync, htop."
  say "Keep only two old snap revisions, disable apt news, silence motd-news."
}

step_apply() {
  apt_update
  apt_upgrade

  apt_install_file "$PROFILE_PACKAGE_DIR/base.txt"
  apt_install_optional_file "$PROFILE_PACKAGE_DIR/base-optional.txt"

  if have snap; then
    soft "Snap revision retention" snap_set refresh.retain 2
  fi

  if have pro; then
    soft "Disable Ubuntu Pro apt news" pro_set_apt_news_disabled
  fi

  if [ -f /etc/default/motd-news ]; then
    write_file_if_changed "/etc/default/motd-news" 0644 'ENABLED=0'
  fi

  if [ -f /var/run/reboot-required ]; then
    warn "A reboot is required after the system update."
  fi

  ok "System update and base tools complete."
}
