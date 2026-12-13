# formato-linux

Copy-paste setup for two Ubuntu-family machines. One HTML file per guide, every command block has a Copy button, no installer.

## Xubuntu 26.04 LTS

`xubuntu-setup.html` is the original guide.

1. Copy `xubuntu-setup.html` to a pendrive.
2. Plug it into the fresh Xubuntu machine and double-click the file.
3. Top to bottom: Copy a block, paste into the terminal with Ctrl+Shift+V, wait, take the next block.

It installs updates, codecs, everyday apps, Chrome and Brave, VS Code, Discord, TradingView, Bitwarden, ArtCraft office defaults, Claude Code, the macOS-style theme and dock, JetBrainsMono Nerd Font, firewall, automatic security updates, SSD TRIM, and Timeshift. Section 18 updates everything later.

## Ubuntu 26.04.1 LTS room PC and home server

`ubuntu-setup.html` is the second guide, for an Ubuntu machine that is already installed. It assumes a Classic install with a LUKS passphrase.

It opens with a stack table and a 2026 shifts table. Then it removes snapd and app snaps on a Classic install, replaces Firefox and optional Thunderbird with Mozilla debs, and installs Chrome, Bitwarden, Discord, Obsidian, Syncthing, Telegram, VLC, the Ubuntu-recommended NVIDIA driver, Docker with the NVIDIA Container Toolkit, Tailscale-only SSH and RDP, Cockpit, ArtCraft office defaults, VS Code, Node 22 with pnpm through Corepack, uv, Claude Code from Anthropic's apt repo, Git with SSH signing, and optional restic backups. No macOS theme. The stock Yaru look and wallpaper stay.

Read the preflight before the snap removal block. If `snap list pc-kernel` shows a kernel snap, the install is TPM-backed FDE and snapd must stay.

The guide deliberately installs OpenSSH, restricted to the Tailscale interface. That is the one exception to the older no-SSH rule. Do not port-forward SSH, RDP, or Cockpit on the router.

The local AI stack is not in this guide. It belongs in the separate AI repo. The Ubuntu guide stops at the GPU container foundation.

## Remote access TLDR

`REMOTE-ACCESS.md` is the short version for day-to-day use: the Tailscale node, MacBook SSH key, Cockpit and RDP URLs, Syncthing GUI note, UFW rules, LUKS reboot caveat, and the monthly update block.

## If something fails

Read the last error lines, fix the cause, paste the block again. Every block is safe to re-run. The Xubuntu stock look comes back under Settings, Appearance; the Ubuntu stock look is already the default.

The verified facts behind every command live in `99-archive/research-notes.md` for Xubuntu and `99-archive/research-notes-ubuntu.md` for Ubuntu.

## Status

Xubuntu: checked against vendor docs and the Ubuntu 26.04 archive. Not yet run end to end on the machine: section 16 (final check) is the acceptance test.

Ubuntu: checked against vendor docs and the Ubuntu 26.04 archive on 2026-12-12. The HTML structure, copy button, command-block escaping, light, dark, and 360px layouts passed. The commands are not yet run end to end on the GTX 1660 Super machine: section 17 (final check) is the acceptance test. The old CLI tooling was removed and survives only in git history.
