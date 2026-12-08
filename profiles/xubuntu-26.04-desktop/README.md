# Xubuntu 26.04 LTS Desktop profile

Turns a fresh Xubuntu 26.04 LTS amd64 installation into a complete desktop for a non-technical user.

## Run

```bash
cd ~/formato-linux
./bin/formato plan --profile xubuntu-26.04-desktop
./bin/formato apply --profile xubuntu-26.04-desktop
./bin/formato verify --profile xubuntu-26.04-desktop
```

Run inside the graphical session. If the appearance step is deferred, finish it after login:

```bash
./bin/formato apply --profile xubuntu-26.04-desktop --only 40 --yes
```

## Requirements

- Xubuntu 26.04 LTS, amd64, XFCE 4.20, X11 session.
- Normal user with sudo. The installer refuses root.
- 15 GB free on `/`, 4 GB RAM minimum.
- Internet access to Ubuntu, Google, Microsoft, Snap Store, Flathub, and ArtCraft.

## Steps

| Prefix | Responsibility |
| --- | --- |
| 00 | Preflight: OS, sudo, network, disk, session, encryption, Secure Boot |
| 10 | System update, base tools, snap retention, motd cleanup |
| 20 | Firmware, microcode, VA-API, Bluetooth, printing, scanner, driver report |
| 30 | VLC, Atril, Engrampa, fonts, LibreOffice integration, media tools |
| 31 | Chrome, VS Code, Discord, TradingView, Bitwarden, ArtCraft |
| 32 | Claude Code native CLI |
| 40 | WhiteSur, Inter, XFWM, wallpaper, Plank dock, MIME defaults |
| 50 | UFW, unattended upgrades, journal cap, TRIM, Timeshift |
| 60 | Flatpak timer, apt cleanup, handoff actions |

## Deliberate limits

- Proprietary GPU drivers are reported, not installed. Software & Updates handles MOK prompts safely.
- Timeshift is installed; the backup disk and schedule are a user decision.
- WhiteSur is third-party. Greybird and Papirus are the automatic fallback.
- Wayland is not used. XFCE 4.20 Wayland support is experimental in Xubuntu 26.04.
- The dock is additive. The XFCE panel layout is not deleted.

## Acceptance

`verify.sh` defines `verify_all`. It checks packages, commands, snaps, Flatpak, desktop settings, MIME defaults, UFW, update configuration, failed services, and manual actions. Missing required components fail. Uninspectable or optional state warns.

Run it after every change:

```bash
./bin/formato verify --profile xubuntu-26.04-desktop
```
