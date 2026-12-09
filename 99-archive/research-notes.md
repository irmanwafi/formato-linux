# Research notes (factual, verified)

Distilled from the research behind the archived installer in this folder. Checked 2026-12-08 and 2026-12-09 against primary sources. Keep this file when pruning the archive.

## Platform: Xubuntu 26.04 LTS "Resolute Raccoon"

- Released 2026-04-23. LTS, supported to April 2029. Kernel 7.0. XFCE 4.20 (Thunar 4.20.7, panel 4.20.7, Whisker 2.10.1).
- Default session: X11. XFCE Wayland exists but is experimental and needs labwc or wayfire. Do not switch the user to Wayland.
- Single top panel by default. No dock by default.
- apt is 3.1+. The `apt-key` command is removed. Repositories use deb822 `.sources` files with `Signed-By:` pointing at a key file (armored `.asc` works) under `/etc/apt/keyrings/`. One-line `.list` files are deprecated but still work until at least 2029.
- `sudo-rs` is the default sudo. Password feedback shows asterisks.
- rust-coreutils is default; GNU tools available via `gnu` prefix (for example `gnuls`). Not fully compatible yet.
- ufw is installed but disabled by default. unattended-upgrades is installed with security updates enabled.
- Firefox and Thunderbird are snaps. Default PDF viewer is Atril. Default archive manager is Engrampa. Screenshot tool: xfce4-screenshooter. Locker: xfce4-screensaver.
- Flatpak is NOT installed by default. snapd is.
- Sources: https://xubuntu.org/releasedocs/26.04/release-notes/ and https://documentation.ubuntu.com/release-notes/26.04/

## Package availability in resolute (checked via archive index 2026-12-09)

- `p7zip-full` and `p7zip-rar` are GONE. Use `7zip` (universe) instead.
- In main: amd64-microcode, intel-microcode, iucode-tool, gtk2-engines-murrine, exfatprogs, ntfs-3g, sane-airscan, libglib2.0-dev-bin.
- In universe: 7zip, atril, engrampa, fonts-inter, fonts-jetbrains-mono, fonts-liberation2, fonts-crosextra-carlito, fonts-crosextra-caladea, gnome-firmware, papirus-icon-theme, plank (0.11.89-6ubuntu1), sassc, timeshift (25.12.4), xfce4-panel-profiles.
- In multiverse: unrar.

## Vendor application channels

| App | Channel | Details |
| --- | --- | --- |
| Chrome | apt repo | key https://dl.google.com/linux/linux_signing_key.pub then deb822 URIs `https://dl.google.com/linux/chrome/deb/` suite stable, package `google-chrome-stable`. https://support.google.com/chrome/a/answer/9025903 |
| VS Code | apt repo | key https://packages.microsoft.com/keys/microsoft.asc then deb822 URIs `https://packages.microsoft.com/repos/code` suite stable, package `code`. https://code.visualstudio.com/docs/setup/linux |
| Discord | vendor deb | https://discord.com/api/download?platform=linux&format=deb (redirects to stable.dl2.discordapp.net). Package name `discord`. Self-updates after install; deb is a bootstrapper that installs into the home directory. |
| TradingView | snap | `sudo snap install tradingview`. Publisher TradingView. https://snapcraft.io/tradingview |
| Bitwarden | snap | `sudo snap install bitwarden` then `sudo snap connect bitwarden:password-manager-service`. Publisher 8bit Solutions LLC, verified. https://snapcraft.io/bitwarden |
| Brave | apt repo | key `https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg` (binary keyring, install to `/usr/share/keyrings/`), repo file `https://brave-browser-apt-release.s3.brave.com/brave-browser.sources` (vendor-shipped deb822, `Signed-By: /usr/share/keyrings/brave-browser-archive-keyring.gpg`, suites stable, components main, arch amd64 arm64). Package `brave-browser`. `brave_core.asc` returned 404 on 2026-12-09, do not use it. Brave recommends the native repo over their snap/flatpak. https://brave.com/linux/ |
| ArtCraft | Flatpak OCI remote | remote `https://getartcraft.com/artcraft-oci.flatpakrepo`. Office four (guide installs these): `ai.storyteller.pdfcraft`, `ai.storyteller.wordcraft`, `ai.storyteller.deckcraft`, `ai.storyteller.gridcraft`, branch stable, confirmed from each app's `.flatpakref` (`Url=oci+https://getartcraft.com`, RuntimeRepo flathub). Launcher id `ai.storyteller.artcraft-launcher` if ever wanted. Add flathub first for runtimes. https://getartcraft.com/linux |
| Claude Code | native installer | `curl -fsSL https://claude.ai/install.sh -o file` then `bash file`. Installs to `~/.local/bin/claude`, no Node.js needed, self-updates. https://code.claude.com/docs/en/setup |

## ArtCraft app maturity (checked 2026-12-09, getartcraft.com)

- PdfCraft: early alpha. WordCraft (0.20.2): in development. DeckCraft: in development. GridCraft: in development.
- Flatpak user installs export desktop files as `~/.local/share/flatpak/exports/share/applications/ai.storyteller.<app>.desktop` (the desktop id equals the app id). This is what `xdg-mime default` and Plank dockitems reference.
- LibreOffice is kept installed in the guide as the fallback for formats the ArtCraft apps cannot open yet.

## Terminal font: JetBrainsMono Nerd Font (checked 2026-12-09)

- Source: ryanoasis/nerd-fonts GitHub releases. Pinned `v3.5.1` (published 2026-08-21), asset `JetBrainsMono.zip`, verified HTTP 200. Not packaged in the Ubuntu archive.
- The zip contains three sub-families. `JetBrainsMonoNerdFont-*.ttf` is family "JetBrainsMono Nerd Font" (the one the terminal uses). `JetBrainsMonoNerdFontMono-*.ttf` and `JetBrainsMonoNerdFontPropo-*.ttf` are variants; the guide installs only the first family.
- Install location `~/.local/share/fonts/nerd-fonts/` plus `fc-cache -f ~/.local/share/fonts`. No sudo needed.
- xfce4-terminal 1.1.x stores settings in xfconf channel `xfce4-terminal`, property `/font-name` (string, includes size, for example `JetBrainsMono Nerd Font 10`). Older `~/.config/xfce4/terminal/terminalrc` migrates automatically on first 1.1.x run. If the property does not exist yet, create it: `xfconf-query -c xfce4-terminal -p /font-name -n -t string -s VALUE`. A new terminal window picks it up.

## WhiteSur theme (macOS look), by vinceliuice

- Pin by commit, tags are mutable. Verified commits (2026-12-08): GTK `99247ecd219bdc1c7409baff062b4aafcf1102a7`, icons `73d8040da51a9ed74e47c7366e7e9ff437601a5c`, cursors `e190baf618ed95ee217d2fd45589bd309b37672b`.
- GTK install: `./install.sh -c dark -m -l -d "$HOME/.themes"`. Flags: `-c` color, `-m` monterey style, `-l` libadwaita into `~/.config/gtk-4.0` (must run WITHOUT sudo), `-d` destination. The GTK installer also copies Plank themes into the theme directory (`~/.themes/WhiteSur-Dark/plank`).
- Icons install: `./install.sh -d "$HOME/.local/share/icons"`. Dark variant name is `WhiteSur-dark`.
- Cursors install: `./install.sh` (non-root goes to `~/.local/share/icons/WhiteSur-cursors`).
- Build deps: sassc, libglib2.0-dev-bin, gtk2-engines-murrine.
- Fallback if it breaks: Greybird theme + Papirus icons.

## Plank dock

- Settings are GSettings, schema `net.launchpad.plank.dock.settings` with path `/net/launchpad/plank/docks/dock1/` (pass as `schema:path`).
- Keys: `position` (bottom), `icon-size` (48), `theme` (Gtk+ when WhiteSur is installed, else Default), `hide-mode` (none/intelligent/auto/dodge-maximized/window-dodge/dodge-active), `pinned-only`, `lock-items`, `zoom-enabled`, `zoom-percent`, `show-dock-item`, `alignment`, `items-alignment`.
- Pinned launchers: `~/.config/plank/dock1/launchers/*.dockitem` with content `[PlankDockItemPreferences]` plus `Launcher=file:///path/to/desktop-file`.
- Snap apps use desktop files under `/var/lib/snapd/desktop/applications/` (for example `bitwarden_bitwarden.desktop`, `tradingview_tradingview.desktop`).
- Flatpak user installs use `~/.local/share/flatpak/exports/share/applications/`.
- Autostart via `~/.config/autostart/plank.desktop`.

## XFCE settings (xfconf-query) property names

- xsettings: `/Net/ThemeName`, `/Net/IconThemeName`, `/Gtk/CursorThemeName`, `/Gtk/FontName`, `/Gtk/MonospaceFontName`.
- xfwm4: `/general/theme`, `/general/button_layout` (macOS left controls = `CHM|`), `/general/title_alignment`, `/general/title_font`, `/general/use_compositing`.
- xfce4-panel: `/panels/panel-1/size`, `/panels/panel-1/background-style`, `/panels/panel-1/position-locked`.
- xfce4-desktop wallpaper: every `/last-image` and `/image-style` property listed by `xfconf-query -c xfce4-desktop -l`. Set all of them (one per workspace per monitor). image-style 5 = scaled.
- If a property may not exist, create it: `xfconf-query -c CHANNEL -p PROP -n -t TYPE -s VALUE`.

## Known issues in Xubuntu 26.04

- Graphical SSH agent is unavailable (LP 2125549).
- Lock screen can show a stale wallpaper (LP 2107239). Changing the wallpaper once after login fixes it.
- GRUB menu may not show on dual-boot installs (LP 2060624). Installer may select two root partitions (LP 2060896).
- elementary-xfce theme misses an icon in Document Scanner (LP 2127071).
- Source: https://xubuntu.org/releasedocs/26.04/release-notes/

## Vendor endpoints verified reachable (2026-12-08, from the Mac)

All returned HTTP 200: dl.google.com repo + key, packages.microsoft.com repo + key, brave-browser-apt-release.s3.brave.com keyring + sources + dists/stable/Release, getartcraft.com flatpakrepo + the four office app `.flatpakref` files, claude.ai/install.sh, github.com ryanoasis/nerd-fonts v3.5.1 JetBrainsMono.zip.
