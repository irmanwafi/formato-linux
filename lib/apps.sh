#!/usr/bin/env bash
# Vendor application installers. Every function returns non-zero on failure so
# the step can record a soft failure and continue.

install_google_chrome() {
  ensure_keyring google-chrome "https://dl.google.com/linux/linux_signing_key.pub" || return 1
  ensure_deb822 google-chrome 'Types: deb
URIs: https://dl.google.com/linux/chrome/deb/
Suites: stable
Components: main
Architectures: amd64
Signed-By: /etc/apt/keyrings/google-chrome.asc' || return 1
  apt_install google-chrome-stable
}

install_vscode() {
  ensure_keyring microsoft "https://packages.microsoft.com/keys/microsoft.asc" || return 1
  ensure_deb822 vscode 'Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64
Signed-By: /etc/apt/keyrings/microsoft.asc' || return 1
  apt_install code
}

install_discord() {
  install_deb_url "Discord" \
    "https://discord.com/api/download?platform=linux&format=deb"
}

install_tradingview() {
  snap_install tradingview || return 1
}

install_bitwarden() {
  snap_install bitwarden || return 1
  if is_dry_run; then
    return 0
  fi
  if ! snap_installed bitwarden; then
    return 1
  fi
  if ! snap connections bitwarden 2>/dev/null | grep -q 'password-manager-service'; then
    if ! run_logged "connect Bitwarden password manager interface" \
        sudo snap connect bitwarden:password-manager-service; then
      record_action "Bitwarden" "Run: sudo snap connect bitwarden:password-manager-service"
    fi
  fi
}

install_artcraft() {
  apt_install flatpak || return 1
  apt_install_optional xdg-desktop-portal-gtk
  if [ -e "$HOME/.local/share/flatpak/repo/config" ] &&
     ! backup_path "$HOME/.local/share/flatpak/repo/config"; then
    error "Could not back up the Flatpak remote configuration."
    return 1
  fi
  flatpak_remote_add flathub "https://flathub.org/repo/flathub.flatpakrepo" || return 1
  flatpak_remote_add artcraft-oci "https://getartcraft.com/artcraft-oci.flatpakrepo" || return 1
  flatpak_install artcraft-oci ai.storyteller.artcraft-launcher
}

ensure_local_bin_path() {
  # The block is written literally so $HOME expands in the user's shell.
  # shellcheck disable=SC2016
  ensure_block "$HOME/.profile" "formato: local bin" '# >>> formato: local bin >>>
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH
# <<< formato: local bin <<<'
}

install_claude_code() {
  if have claude; then
    detail "Claude Code already on PATH: $(command -v claude)"
    return 0
  fi
  if [ -x "$HOME/.local/bin/claude" ]; then
    detail "Claude Code already installed at $HOME/.local/bin/claude"
    ensure_local_bin_path || return 1
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] install the Claude Code native CLI"
    ensure_local_bin_path
    return 0
  fi

  local tmpdir
  tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/formato-claude.XXXXXX")" || return 1
  if ! download "https://claude.ai/install.sh" "$tmpdir/install.sh"; then
    rm -rf "$tmpdir"
    return 1
  fi
  if ! head -n 1 "$tmpdir/install.sh" | grep -q '^#!'; then
    error "Claude Code installer does not start with a shebang; refusing to run it."
    rm -rf "$tmpdir"
    return 1
  fi
  if ! run_logged "Claude Code native installer" \
      bash -c 'bash "$1" </dev/null' _ "$tmpdir/install.sh"; then
    rm -rf "$tmpdir"
    return 1
  fi
  rm -rf "$tmpdir"

  ensure_local_bin_path || return 1
  if [ -x "$HOME/.local/bin/claude" ]; then
    detail "Claude Code installed at $HOME/.local/bin/claude"
    return 0
  fi
  if have claude; then
    detail "Claude Code installed at $(command -v claude)"
    return 0
  fi
  error "Claude Code installer finished but the binary was not found."
  return 1
}
