step_title() {
  printf 'Preflight checks'
}

step_plan() {
  say "Check Xubuntu 26.04 amd64, non-root user, sudo, network, disk space, RAM, and apt lock."
  say "Report Secure Boot, root encryption, time sync, and graphical session."
  say "Probe official Chrome, VS Code, and Flathub endpoints (warnings only)."
}

check_endpoint() {
  local label="$1"
  local url="$2"
  if curl -fsI --connect-timeout 8 --max-time 15 "$url" >/dev/null 2>&1; then
    ok "reachable: $label"
  else
    warn "unreachable: $label ($url). That application may fail to install."
  fi
}

step_apply() {
  local min_disk="${PROFILE_MIN_DISK_GB:-15}"
  local min_ram="${PROFILE_MIN_RAM_GB:-4}"
  local disk ram

  print_system_summary
  echo ""

  dpkg-query -W -f='${Status}' xfce4-session 2>/dev/null | grep -q 'install ok installed' ||
    die "xfce4-session is not installed. This is not a Xubuntu desktop install."

  disk="$(free_space_gb /)"
  if [ -z "$disk" ]; then
    die "Cannot determine free disk space."
  fi
  if [ "$disk" -lt "$min_disk" ]; then
    die "Need at least ${min_disk} GB free on /. Found ${disk} GB."
  fi
  ok "Free disk space: ${disk} GB"

  ram="$(total_mem_gb)"
  if [ -n "$ram" ] && [ "$ram" -lt "$min_ram" ]; then
    warn "Only ${ram} GB RAM. The desktop will run, but heavy multitasking will be slow."
  else
    ok "Memory: ${ram} GB"
  fi

  if ! is_dry_run; then
    have curl || die "curl is required for preflight. Install it with: sudo apt install curl"
    network_ok || die "Cannot reach archive.ubuntu.com. Check the network and DNS, then re-run."
    ok "Ubuntu archive is reachable."

    sudo_ready || die "sudo credentials are not available. Re-run and enter your password."
    apt_lock_free || die "Another package manager is running (apt/dpkg lock is held). Close it and re-run."

    check_endpoint "Google Chrome repository" "https://dl.google.com/linux/chrome/deb/dists/stable/Release"
    check_endpoint "Microsoft VS Code repository" "https://packages.microsoft.com/repos/code/dists/stable/Release"
    check_endpoint "Flathub" "https://flathub.org/repo/flathub.flatpakrepo"
    check_endpoint "ArtCraft Flatpak remote" "https://getartcraft.com/artcraft-oci.flatpakrepo"
  fi

  case "$(time_synced)" in
    yes) ok "System clock is synchronized." ;;
    no) warn "System clock is not synchronized. HTTPS downloads may fail until NTP catches up." ;;
    *) warn "Cannot determine NTP state." ;;
  esac

  if root_encrypted; then
    ok "Root filesystem encryption detected."
  else
    warn "Root filesystem encryption not detected. This is a fresh-install decision and cannot be changed safely later."
  fi

  case "$(secure_boot_state)" in
    *enabled*)
      ok "Secure Boot is enabled."
      if has_nvidia_gpu; then
        record_action "NVIDIA driver" "Secure Boot is on. If a driver is installed, complete MOK enrollment during reboot."
      fi
      ;;
    *disabled*) warn "Secure Boot is disabled." ;;
    *) warn "Secure Boot state is unknown." ;;
  esac

  if [ "${FORMATO_SESSION:-0}" = 1 ]; then
    ok "Graphical session is reachable."
  else
    warn "No graphical session. Desktop appearance will be deferred until you log in."
  fi

  ok "Preflight passed."
}
