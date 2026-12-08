step_title() {
  printf 'Everyday applications and media support'
}

step_plan() {
  say "Install VLC, Atril, Engrampa, document fonts, LibreOffice integration,"
  say "GNOME Disks, PulseAudio controls, and removable media support."
  say "Add optional codecs, PDF Arranger, archive plugins, and exFAT/NTFS tools."
}

step_apply() {
  apt_install_file "$PROFILE_PACKAGE_DIR/apps-required.txt"
  apt_install_optional_file "$PROFILE_PACKAGE_DIR/apps-optional.txt"
  ok "Everyday applications installed."
}
