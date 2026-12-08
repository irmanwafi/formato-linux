#!/usr/bin/env bash
# Package and repository helpers. Every mutating helper honors dry-run.

APT_UPDATED="${APT_UPDATED:-0}"

apt_update() {
  if [ "$APT_UPDATED" = 1 ]; then
    return 0
  fi
  if ! run_logged "apt update" sudo env DEBIAN_FRONTEND=noninteractive apt-get update -q; then
    APT_UPDATED=0
    return 1
  fi
  APT_UPDATED=1
}

apt_installed() {
  dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'install ok installed'
}

apt_available() {
  apt-cache show "$1" >/dev/null 2>&1
}

apt_install() {
  if [ "$#" -eq 0 ]; then
    return 0
  fi
  local pkg
  local -a missing=()
  for pkg in "$@"; do
    if ! apt_installed "$pkg"; then
      missing+=("$pkg")
    fi
  done
  if [ "${#missing[@]}" -eq 0 ]; then
    detail "already installed: $*"
    return 0
  fi
  apt_update || return 1
  run_logged "apt install ${missing[*]}" \
    sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a NEEDRESTART_SUSPEND=1 \
    apt-get install -y \
    -o Dpkg::Options::=--force-confdef \
    -o Dpkg::Options::=--force-confold \
    "${missing[@]}"
}

# Install only packages that exist in the configured archive.
apt_install_optional() {
  if [ "$#" -eq 0 ]; then
    return 0
  fi
  local pkg
  local -a wanted=()
  for pkg in "$@"; do
    if apt_installed "$pkg"; then
      continue
    fi
    if apt_available "$pkg"; then
      wanted+=("$pkg")
    else
      detail "optional package not in archive: $pkg"
    fi
  done
  if [ "${#wanted[@]}" -eq 0 ]; then
    return 0
  fi
  apt_install "${wanted[@]}"
}

apt_install_file() {
  local file="$1"
  local pkg
  local -a packages=()
  while IFS= read -r pkg; do
    packages+=("$pkg")
  done <<EOF
$(read_list "$file")
EOF
  apt_install "${packages[@]}"
}

apt_install_optional_file() {
  local file="$1"
  local pkg
  local -a packages=()
  while IFS= read -r pkg; do
    packages+=("$pkg")
  done <<EOF
$(read_list "$file")
EOF
  apt_install_optional "${packages[@]}"
}

apt_upgrade() {
  apt_update || return 1
  run_logged "apt upgrade" \
    sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a NEEDRESTART_SUSPEND=1 \
    apt-get upgrade -y \
    -o Dpkg::Options::=--force-confdef \
    -o Dpkg::Options::=--force-confold
}

apt_autoremove_clean() {
  run_logged "apt autoremove" \
    sudo env DEBIAN_FRONTEND=noninteractive apt-get autoremove -y || return 1
  run_logged "apt clean" sudo apt-get clean || return 1
}

download() {
  local url="$1"
  local dest="$2"
  if is_dry_run; then
    detail "[dry-run] download $url"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  if ! run_logged "download $(basename "$dest")" \
      curl --proto '=https' --tlsv1.2 -fsSL \
      --retry 3 --retry-delay 2 --connect-timeout 15 --max-time 300 \
      "$url" -o "$dest"; then
    rm -f "$dest"
    return 1
  fi
  if [ ! -s "$dest" ]; then
    error "Downloaded file is empty: $url"
    rm -f "$dest"
    return 1
  fi
}

ensure_keyring() {
  local name="$1"
  local url="$2"
  local path="/etc/apt/keyrings/${name}.asc"
  if is_dry_run; then
    detail "[dry-run] apt key ${name} from ${url}"
    return 0
  fi
  local tmpdir
  tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/formato-key.XXXXXX")" || return 1
  if ! download "$url" "$tmpdir/key.asc"; then
    rm -rf "$tmpdir"
    return 1
  fi
  if have gpg && ! gpg --batch --show-keys "$tmpdir/key.asc" >/dev/null 2>&1; then
    error "Downloaded key is not a valid OpenPGP key: $url"
    rm -rf "$tmpdir"
    return 1
  fi
  if ! sudo cmp -s "$tmpdir/key.asc" "$path" 2>/dev/null; then
    if ! backup_path "$path"; then
      rm -rf "$tmpdir"
      return 1
    fi
    sudo mkdir -p /etc/apt/keyrings
    if ! sudo cp "$tmpdir/key.asc" "$path" ||
       ! sudo chmod 0644 "$path" ||
       ! sudo chown root:root "$path"; then
      rm -rf "$tmpdir"
      return 1
    fi
    detail "installed key: $path"
  else
    detail "unchanged key: $path"
  fi
  rm -rf "$tmpdir"
}

# Write a deb822 source file and invalidate the apt cache.
ensure_deb822() {
  local name="$1"
  local content="$2"
  local path="/etc/apt/sources.list.d/${name}.sources"
  write_file_if_changed "$path" 0644 "$content" || return 1
  APT_UPDATED=0
}

install_deb_url() {
  local label="$1"
  local url="$2"
  if is_dry_run; then
    detail "[dry-run] install deb ${label} from ${url}"
    return 0
  fi
  local tmpdir
  tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/formato-deb.XXXXXX")" || return 1
  if ! download "$url" "$tmpdir/package.deb"; then
    rm -rf "$tmpdir"
    return 1
  fi
  if ! dpkg-deb --info "$tmpdir/package.deb" >/dev/null 2>&1; then
    error "Downloaded file is not a Debian package: $url"
    rm -rf "$tmpdir"
    return 1
  fi
  apt_update || {
    rm -rf "$tmpdir"
    return 1
  }
  if ! run_logged "install deb ${label}" \
      sudo env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a \
      apt-get install -y "$tmpdir/package.deb"; then
    rm -rf "$tmpdir"
    return 1
  fi
  rm -rf "$tmpdir"
}

snap_installed() {
  have snap || return 1
  snap list "$1" 2>/dev/null | awk 'NR==2 {print $1}' | grep -Fxq "$1"
}

snap_install() {
  local name="$1"
  local channel="${2:-}"
  if snap_installed "$name"; then
    detail "snap already installed: $name"
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] snap install ${name}"
    return 0
  fi
  if [ -n "$channel" ]; then
    run_logged "snap install ${name}" sudo snap install "$name" --channel="$channel"
  else
    run_logged "snap install ${name}" sudo snap install "$name"
  fi
}

snap_set() {
  local key="$1"
  local value="$2"
  if have snap && ! is_dry_run; then
    run_logged "snap set ${key}=${value}" sudo snap set system "$key=$value"
  fi
}

flatpak_installed() {
  have flatpak || return 1
  flatpak list --app --columns=application 2>/dev/null | grep -Fxq "$1"
}

flatpak_remote_add() {
  local name="$1"
  local url="$2"
  if is_dry_run; then
    detail "[dry-run] flatpak remote ${name}"
    return 0
  fi
  run_logged "flatpak remote ${name}" \
    flatpak remote-add --user --if-not-exists "$name" "$url"
}

flatpak_install() {
  local remote="$1"
  local app="$2"
  if flatpak_installed "$app"; then
    detail "flatpak already installed: $app"
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] flatpak install ${app}"
    return 0
  fi
  run_logged "flatpak install ${app}" \
    flatpak install --user -y --noninteractive "$remote" "$app"
}

systemctl_enable_now() {
  local unit="$1"
  if is_dry_run; then
    detail "[dry-run] systemctl enable --now ${unit}"
    return 0
  fi
  run_logged "enable ${unit}" sudo systemctl enable --now "$unit"
}
