step_title() {
  printf 'Desktop appearance and default applications'
}

step_plan() {
  say "Install Plank, SVG wallpaper support, theme build dependencies, and Papirus fallback."
  say "Install WhiteSur GTK, icon, and cursor themes from pinned upstream revisions."
  say "Apply Inter, dark GTK, left window controls, panel styling, and the wallpaper."
  say "Configure the Plank dock and pin everyday applications."
  say "Set Chrome, Atril, Engrampa, VLC, and LibreOffice MIME defaults."
}

step_apply() {
  apt_install_file "$PROFILE_PACKAGE_DIR/desktop-required.txt"
  apt_install_optional_file "$PROFILE_PACKAGE_DIR/desktop-optional.txt"
  # The theme installer needs these even if the optional list skipped a package.
  apt_install_optional sassc libglib2.0-dev-bin

  install_whitesur

  if [ "${FORMATO_SESSION:-0}" != 1 ] || ! session_available; then
    warn "No graphical session. Theme files are installed but desktop settings are deferred."
    record_action "Desktop appearance" "Log in to XFCE and run: cd $FORMATO_ROOT && ./bin/formato apply --only 40 --yes"
    return 0
  fi

  apply_desktop_appearance
  install_plank_config
  apply_mime_defaults

  record_action "Desktop" "Log out and back in once so every open application uses the new theme."
  ok "Desktop appearance applied."
}
