#!/usr/bin/env bash
# Host and session detection. Read only.

os_field() {
  local field="$1"
  local file="${FORMATO_OS_RELEASE:-/etc/os-release}"
  [ -r "$file" ] || return 1
  sed -n "s/^${field}=//p" "$file" | head -n 1 | sed -e 's/^"//' -e 's/"$//'
}

os_id() {
  os_field ID || printf 'unknown'
}

os_version() {
  os_field VERSION_ID || printf 'unknown'
}

os_name() {
  os_field PRETTY_NAME || printf 'unknown'
}

os_codename() {
  os_field VERSION_CODENAME || printf 'unknown'
}

os_summary() {
  printf '%s (id=%s, version=%s, codename=%s)' \
    "$(os_name)" "$(os_id)" "$(os_version)" "$(os_codename)"
}

arch() {
  uname -m
}

os_matches() {
  local ids="$1"
  local version="$2"
  local id
  id="$(os_id)"
  [ "$(os_version)" = "$version" ] || return 1
  case " $ids " in
    *" $id "*) return 0 ;;
  esac
  return 1
}

assert_supported_target() {
  local ids="$1"
  local version="$2"
  local id
  id="$(os_id)"

  if [ "$id" = "unknown" ]; then
    die "Cannot read /etc/os-release. This profile must run on Xubuntu ${version}."
  fi
  case " $ids " in
    *" $id "*) ;;
    *)
      die "Profile supports: ${ids}. Detected: ${id} $(os_version). Refusing to change this system."
      ;;
  esac
  if [ "$(os_version)" != "$version" ]; then
    die "Profile requires version ${version}. Detected: $(os_summary)."
  fi
  case "$(arch)" in
    x86_64|amd64) ;;
    *) die "Profile supports amd64 only. Detected architecture: $(arch)." ;;
  esac
}

free_space_gb() {
  local path="${1:-/}"
  df -Pk "$path" 2>/dev/null | awk 'NR==2 {printf "%d", $4 / 1024 / 1024}'
}

total_mem_gb() {
  if [ -r /proc/meminfo ]; then
    awk '/^MemTotal:/ {printf "%d", $2 / 1024 / 1024}' /proc/meminfo
  elif have sysctl; then
    printf '%d' "$(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 ))"
  else
    printf '0'
  fi
}

session_available() {
  if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && [ -S "/run/user/$(id -u)/bus" ]; then
    DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
    export DBUS_SESSION_BUS_ADDRESS
  fi
  if [ -z "${DISPLAY:-}" ] && [ -S /tmp/.X11-unix/X0 ]; then
    DISPLAY=":0"
    export DISPLAY
  fi
  if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    return 1
  fi
  have xfconf-query || return 1
  if have timeout; then
    timeout 5 xfconf-query -c xsettings -l >/dev/null 2>&1
  else
    xfconf-query -c xsettings -l >/dev/null 2>&1
  fi
}

network_ok() {
  if have curl; then
    curl -fsS --connect-timeout 10 --max-time 20 \
      -o /dev/null https://archive.ubuntu.com/ubuntu/dists/ >/dev/null 2>&1
  elif have wget; then
    wget -q --spider --timeout=20 https://archive.ubuntu.com/ubuntu/ >/dev/null 2>&1
  else
    getent hosts archive.ubuntu.com >/dev/null 2>&1
  fi
}

apt_lock_free() {
  have fuser || return 0
  if sudo -n fuser -s /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock \
      /var/cache/apt/archives/lock >/dev/null 2>&1; then
    return 1
  fi
  return 0
}

cpu_vendor() {
  local vendor
  vendor="$(awk -F: '/^vendor_id/ {gsub(/[ \t]/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null)"
  case "$vendor" in
    GenuineIntel) printf 'intel' ;;
    AuthenticAMD) printf 'amd' ;;
    *) printf 'unknown' ;;
  esac
}

gpu_lines() {
  if have lspci; then
    lspci -nn 2>/dev/null | grep -Ei 'vga|3d|display' || true
  fi
}

has_intel_gpu() {
  gpu_lines | grep -qi 'intel'
}

has_amd_gpu() {
  gpu_lines | grep -Eqi 'amd|ati'
}

has_nvidia_gpu() {
  gpu_lines | grep -qi 'nvidia'
}

has_bluetooth() {
  if [ -d /sys/class/bluetooth ] && [ -n "$(ls -A /sys/class/bluetooth 2>/dev/null)" ]; then
    return 0
  fi
  if have rfkill && rfkill list bluetooth 2>/dev/null | grep -q .; then
    return 0
  fi
  return 1
}

is_laptop() {
  ls /sys/class/power_supply/BAT* >/dev/null 2>&1
}

secure_boot_state() {
  if have mokutil; then
    mokutil --sb-state 2>/dev/null | head -n 1
  else
    printf 'unknown'
  fi
}

root_encrypted() {
  if have lsblk; then
    lsblk -o TYPE -n 2>/dev/null | grep -qx 'crypt'
  else
    return 1
  fi
}

time_synced() {
  if have timedatectl; then
    timedatectl show -p NTPSynchronized --value 2>/dev/null
  else
    printf 'unknown'
  fi
}

reboot_required() {
  [ -f /var/run/reboot-required ]
}

has_ssd() {
  if have lsblk; then
    lsblk -d -o ROTA -n 2>/dev/null | grep -qx '0'
  else
    return 1
  fi
}

sudo_ready() {
  sudo -n true 2>/dev/null
}

start_sudo_keepalive() {
  if is_dry_run; then
    return 0
  fi
  (
    while :; do
      sudo -n true 2>/dev/null || exit 0
      sleep 50
    done
  ) &
  FORMATO_SUDO_KEEPALIVE_PID=$!
}

stop_sudo_keepalive() {
  if [ -n "${FORMATO_SUDO_KEEPALIVE_PID:-}" ]; then
    kill "$FORMATO_SUDO_KEEPALIVE_PID" 2>/dev/null || true
    wait "$FORMATO_SUDO_KEEPALIVE_PID" 2>/dev/null || true
    FORMATO_SUDO_KEEPALIVE_PID=''
  fi
}

pro_set_apt_news_disabled() {
  run_logged "disable Ubuntu Pro apt news" sudo pro config set apt_news=false
}

ufw_defaults() {
  run_logged "ufw deny incoming" sudo ufw default deny incoming
  run_logged "ufw allow outgoing" sudo ufw default allow outgoing
}

ufw_allow_openssh() {
  run_logged "ufw allow OpenSSH" sudo ufw allow OpenSSH
}

ufw_enable() {
  run_logged "ufw enable" sudo ufw --force enable
}

ufw_status_line() {
  sudo -n ufw status 2>/dev/null | head -n 1 || true
}

restart_journald() {
  run_logged "restart journald" sudo systemctl restart systemd-journald
}

print_kv() {
  local key="$1"
  local value="$2"
  printf '  %-22s %s\n' "$key" "$value"
}

print_system_summary() {
  print_kv "OS" "$(os_summary)"
  print_kv "Kernel" "$(uname -r)"
  print_kv "Architecture" "$(arch)"
  print_kv "CPU vendor" "$(cpu_vendor)"
  print_kv "Memory" "$(total_mem_gb) GB"
  print_kv "Free space" "$(free_space_gb /) GB"
  print_kv "Chassis" "$(is_laptop && printf 'laptop' || printf 'desktop/unknown')"
  print_kv "Bluetooth" "$(has_bluetooth && printf 'present' || printf 'absent')"
  print_kv "Secure Boot" "$(secure_boot_state)"
  print_kv "Root encryption" "$(root_encrypted && printf 'present' || printf 'not detected')"
  print_kv "Time sync" "$(time_synced)"
}
