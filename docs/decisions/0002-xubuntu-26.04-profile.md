# ADR 0002: Xubuntu 26.04 profile

- Date: 2026-12-08
- Status: accepted

## Context

Phase 1 targets a fresh Xubuntu 26.04 LTS installation for a non-technical user. Xubuntu 26.04 ships XFCE 4.20, Linux 7.0, Firefox and Thunderbird as snaps, LibreOffice 26.2, and an X11 session by default. XFCE Wayland support is experimental and depends on Labwc or Wayfire because xfwm4 has not been ported.

The user needs a machine that behaves like a finished consumer desktop: browser, password manager, communication, office documents, media, archives, PDFs, fonts, drivers, updates, and a recovery path.

## Decision

Support only `ID=xubuntu` and `VERSION_ID=26.04` for apply. Keep the default X11 session. Do not attempt to migrate the user to Wayland.

The profile installs and configures:

- Chrome, VS Code, Discord, TradingView, Bitwarden, ArtCraft, and Claude Code.
- VLC, Atril, Engrampa, PDF Arranger, LibreOffice integration, document fonts, and codecs.
- Firmware metadata, CPU microcode, VA-API drivers, Bluetooth, printing, and scanner support when the hardware exists.
- A report of the Ubuntu-recommended proprietary GPU driver. Installation stays in Software & Updates, where Secure Boot and MOK prompts are handled safely.
- UFW, unattended upgrades, Timeshift, SSD TRIM, and a journal size cap.
- A macOS-inspired desktop layer described in ADR 0004.

The profile does not install an SSH server, email clients, VPN clients, cloud storage, or proprietary office suites. Those need credentials, policy, or a user decision.

## Consequences

- The installer refuses to run on Ubuntu 26.04 without Xubuntu. A future `ubuntu-26.04-desktop` profile can reuse the application and desktop steps with a different package base.
- X11 keeps screen sharing, remote support, and older GPU drivers predictable.
- XFCE 4.20 changes, such as the removed indicator plugin and KStatusNotifier tray support, are handled by the desktop step and verification.
- The live target run remains the acceptance test. Static checks cannot validate GPU firmware, Wi-Fi, or the panel on real hardware.

## References

- Xubuntu 26.04 release notes: https://xubuntu.org/releasedocs/26.04/release-notes/
- Ubuntu 26.04 release notes: https://documentation.ubuntu.com/release-notes/26.04/
- XFCE 4.20 documentation: https://docs.xfce.org/
