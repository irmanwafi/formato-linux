# Xubuntu 26.04 LTS Desktop {#profile}

<p class="lede">The Phase 1 profile. It takes a fresh Xubuntu 26.04 installation to a complete everyday desktop for a non-technical user, with a macOS-inspired appearance and an engineer-grade recovery path.</p>

## Scope and requirements

| Item | Requirement |
| --- | --- |
| Distribution | `ID=xubuntu` |
| Version | `VERSION_ID=26.04` |
| Architecture | amd64 |
| Session | XFCE 4.20 on X11, the Xubuntu default |
| Access | Normal user with sudo. The installer refuses to run as root. |
| Network | Ubuntu archive, Google, Microsoft, Snap Store, Flathub, ArtCraft |
| Disk | 15 GB free minimum |
| Memory | 4 GB minimum, 8 GB recommended |
| Session | Run inside the graphical desktop. The appearance step can be finished later. |

The profile refuses Ubuntu 26.04 without Xubuntu. A separate profile is the correct place for that combination.

## What runs

| Step | What it does | Failure behavior |
| --- | --- | --- |
| 00 Preflight | OS, architecture, sudo, network, disk, RAM, apt lock, session, Secure Boot, encryption | Hard stop on a missing foundation |
| 10 System | apt update, upgrade, base tools, snap retention, motd cleanup | Hard stop |
| 20 Drivers | Firmware, microcode, VA-API, Bluetooth, printing, scanner; reports recommended proprietary GPU driver | Optional pieces soft-fail |
| 30 Everyday apps | VLC, Atril, Engrampa, fonts, LibreOffice integration, disks, media tools | Required packages hard-fail |
| 31 Third-party | Chrome, VS Code, Discord, TradingView, Bitwarden, ArtCraft | Each app soft-fails and is reported |
| 32 AI tools | Claude Code native CLI, PATH for desktop sessions | Soft-fail and reported |
| 40 Desktop | WhiteSur, Inter, XFWM controls, wallpaper, Plank, MIME defaults | Theme falls back; session must be present |
| 50 Security | UFW, unattended upgrades, journal cap, TRIM, Timeshift install | Core security hard-fails |
| 60 Maintenance | Flatpak update timer, snap retention, apt cleanup, handoff actions | Cleanup soft-fails |

## Applications

| Application | Delivery | Why this channel |
| --- | --- | --- |
| Google Chrome | Google signed apt repository | Official builds, APT security updates |
| Visual Studio Code | Microsoft signed apt repository | Official builds, APT security updates |
| Discord | Official vendor `.deb` | Official package, self-updating |
| TradingView | Official Snap Store snap | Vendor-supported, auto-refresh |
| Bitwarden | Official Snap Store snap | Vendor-published, auto-refresh |
| ArtCraft | Official OCI Flatpak remote | Vendor's Linux distribution channel |
| Claude Code | Official native installer | Recommended install, no Node.js requirement |
| VLC and codecs | Ubuntu archive | Distribution-maintained media stack |
| Atril and PDF Arranger | Ubuntu archive | Simple PDF viewing and page management |
| Engrampa | Ubuntu archive | Archive management, the Xubuntu default |
| LibreOffice | Preinstalled plus integration | Office documents without a proprietary suite |
| Firefox | Preinstalled snap | Fallback browser, kept for compatibility |
| Timeshift | Ubuntu archive | System snapshots, destination chosen by the user |

Bitwarden browser integration can be limited by snap confinement. The desktop vault itself works. If biometric or native messaging integration is required later, replace the snap with the official `.deb` and document the update path.

## Desktop behavior

- WhiteSur GTK, icon, and cursor themes are installed for the user.
- Inter is the interface font. JetBrains Mono is used for code and terminals.
- Window controls sit on the left: close, minimize, maximize. Titles are centered.
- Compositing is enabled for shadows and smooth window movement.
- Plank sits at the bottom with pinned everyday applications. It is additive; the XFCE panel layout is not deleted.
- The wallpaper is a purple abstract SVG derived from the design system.
- Chrome is the default browser. Atril, VLC, Engrampa, and LibreOffice receive their usual MIME types.
- LightDM, GRUB, Plymouth, and the session type are not changed.

If WhiteSur cannot be installed, the profile uses Greybird and Papirus and records the fallback. The desktop remains usable.

## Security baseline

- UFW denies incoming traffic and allows outgoing traffic.
- If an SSH server is already active, OpenSSH is allowed before the firewall turns on, and the exposure is recorded.
- Automatic security updates are enabled.
- The system journal is capped at 500 MB.
- SSD TRIM is enabled when an SSD is present.
- No SSH server, remote desktop, or remote agent is installed.
- Firmware updates are checked, never flashed automatically.
- No automatic reboot.

## Verification

`./bin/formato verify` checks the OS, required packages, commands, snaps, Flatpak app, Claude Code, theme values, dock configuration, MIME defaults, firewall, update timers, failed services, and reboot state.

Missing required components fail. Optional or uninspectable state warns. `--strict` treats warnings as failures.

## Manual actions after apply

1. Reboot if the report says a reboot is required.
2. Sign in to Chrome, Bitwarden, Discord, TradingView, VS Code, and Claude Code.
3. Open Timeshift, choose a backup disk, and enable a schedule.
4. Pair Bluetooth devices and add the printer.
5. Log out and back in once so every open application uses the new theme.

The full handoff checklist is in [After install](#after-install).

## Known limits

- Hardware validation depends on the target machine. Static checks cannot prove Wi-Fi, audio, GPU, or printer behavior.
- WhiteSur is third-party and can lag GTK releases.
- The appearance step needs a graphical session. Over SSH it is deferred with an exact command.
- The dock adds a second surface next to the XFCE panel. Users who prefer a single panel can disable Plank without affecting the rest of the profile.
- Disk encryption cannot be enabled after installation. Preflight reports the state but does not change it.
