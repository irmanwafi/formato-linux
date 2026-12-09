step_title() {
  printf 'Hardware, firmware, drivers, and peripherals'
}

step_plan() {
  say "Install firmware tooling, CPU microcode, and open hardware video acceleration."
  say "Report the Ubuntu-recommended proprietary GPU driver without installing it automatically."
  say "Enable Bluetooth, printing, and scanner support when hardware is present."
  say "Check firmware metadata. Never flash firmware automatically."
}

install_cpu_support() {
  case "$(cpu_vendor)" in
    intel)
      apt_install_optional intel-microcode
      apt_install_optional thermald
      ;;
    amd)
      apt_install_optional amd64-microcode
      ;;
  esac
}

install_gpu_support() {
  if has_intel_gpu; then
    if apt_available intel-media-va-driver; then
      apt_install_optional intel-media-va-driver
    else
      apt_install_optional intel-media-va-driver-non-free
    fi
    apt_install_optional i965-va-driver
  fi
  if has_amd_gpu || has_nvidia_gpu; then
    apt_install_optional mesa-va-drivers
  fi
  apt_install_optional vainfo mesa-utils
}

check_recommended_driver() {
  if ! have ubuntu-drivers; then
    return 0
  fi
  local recommended
  recommended="$(ubuntu-drivers devices 2>/dev/null | grep -m1 'recommended' || true)"
  if [ -z "$recommended" ]; then
    detail "No proprietary driver recommended."
    return 0
  fi
  say "Ubuntu recommends: $recommended"
  record_action "GPU driver" "Open Software & Updates > Additional Drivers, install the recommended driver, reboot, and complete MOK enrollment if Secure Boot prompts."
}

step_apply() {
  apt_install linux-firmware fwupd
  apt_install_optional ubuntu-drivers-common mokutil

  install_cpu_support
  install_gpu_support
  check_recommended_driver

  if has_bluetooth; then
    apt_install_optional blueman
    soft "Bluetooth service" systemctl_enable_now bluetooth
  fi

  apt_install_optional system-config-printer cups sane-airscan gnome-firmware
  soft "Firmware metadata timer" systemctl_enable_now fwupd-refresh.timer

  soft "Firmware update check" fwupdmgr get-updates
  record_action "Firmware" "Review any firmware updates with 'fwupdmgr get-updates' while on AC power."

  ok "Hardware support complete."
}
