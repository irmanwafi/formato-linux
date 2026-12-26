# formato-linux

Copy-paste setup for two Ubuntu-family machines. One HTML file per guide, every command block has a Copy button, no installer.

## Xubuntu 26.04 LTS

`xubuntu-setup.html` is the original guide.

1. Copy `xubuntu-setup.html` to a pendrive.
2. Plug it into the fresh Xubuntu machine and double-click the file.
3. Top to bottom: Copy a block, paste into the terminal with Ctrl+Shift+V, wait, take the next block.

It installs updates, codecs, everyday apps, Chrome and Brave, VS Code, Discord, TradingView, Bitwarden, ArtCraft office defaults, Claude Code, the macOS-style theme and dock, JetBrainsMono Nerd Font, firewall, automatic security updates, SSD TRIM, and Timeshift. Section 18 updates everything later.

## Ubuntu 26.04.1 LTS room PC and home server

`ubuntu-setup.html` is the second guide, for an Ubuntu machine that is already installed. It assumes a Classic install. If you chose LUKS encryption, the LUKS caveats apply; if the root filesystem is plain ext4, the install is not encrypted and those caveats do not apply.

Revision 4 opens on a two-tab page: Overview is the 60-second map, superbike legend, phase gates, recovery board, and glossary; Guide is the authoritative runbook with every command block. Both tabs are one offline HTML file. The Guide sets a fast mirror and installs Chrome before snapd is removed, so it stays readable. It then installs the personal desktop apps first: Firefox and optional Thunderbird from Mozilla, Bitwarden, Discord, Obsidian, Syncthing, Telegram, VLC, ArtCraft, and LibreOffice. Next is the developer stack: Git with SSH signing, Node 22 with pnpm through Corepack, uv, VS Code, and Claude Code. Last is the GPU and server work: the Ubuntu-recommended NVIDIA driver, Docker with the NVIDIA Container Toolkit, Tailscale, OpenSSH, UFW, RDP, Cockpit, and the Syncthing GUI over Tailscale. An optional agent mode points Claude Code at a DeepSeek endpoint. No macOS theme. The stock Yaru look and wallpaper stay.

Read the preflight before the snap removal block. Section 03 installs Chrome first; the snap removal block stops if Chrome is missing. If `snap list pc-kernel` shows a kernel snap, the install is TPM-backed FDE and snapd must stay.

The guide deliberately installs OpenSSH, restricted to the Tailscale interface, and enables UFW with a tailnet-only rule. That is the one exception to the older no-SSH rule. Do not port-forward SSH, RDP, or Cockpit on the router.

The local AI stack is not in this guide. It belongs in the separate AI repo. The Ubuntu guide stops at the GPU container foundation. The optional agent mode uses the GLM and DeepSeek launchers from the private `claude-machine` repo, which owns all Claude and AI agent setup; it installs no local models.

## Google Drive in Files

Ubuntu 26.04 removed Google Drive from Files. `google-drive/setup.sh` brings it back as a folder with rclone. Run it once per account:

```bash
bash google-drive/setup.sh gdrive GoogleDrive "Google Drive"
```

The first run asks for a Google client ID and secret. Create them once by following https://rclone.org/drive/#making-your-own-client-id: choose External and Desktop app, and publish the app, or the sign-in expires every 7 days. Google asks for a homepage and a privacy policy link before it allows publishing. Later accounts reuse the same codes. For a second account, use another name and folder, and add its email as a fourth value to catch a wrong sign-in.

The folder is the real Drive: deleting a file there deletes it from Google Drive.

## Remote access TLDR

`REMOTE-ACCESS.md` is the short version for day-to-day use: the Tailscale node, MacBook SSH key, Cockpit and RDP URLs, Syncthing GUI note, UFW rules, LUKS reboot caveat, and the monthly update block.

## PC01 status and MacBook handoff

`PC01-STATUS.md` is the current state of the room PC and the resume checklist for the MacBook. Read it before continuing on either machine.

## If something fails

Read the last error lines, fix the cause, paste the block again. Every block is safe to re-run. The Xubuntu stock look comes back under Settings, Appearance; the Ubuntu stock look is already the default.

The verified facts behind every command live in `99-archive/research-notes.md` for Xubuntu and `99-archive/research-notes-ubuntu.md` for Ubuntu.

## Status

Xubuntu: checked against vendor docs and the Ubuntu 26.04 archive. Not yet run end to end on the machine: section 16 (final check) is the acceptance test.

Ubuntu: checked against vendor docs and the Ubuntu 26.04 archive on 2026-12-12. Revision 4 was exercised on the GTX 1660 Super machine on 2026-12-13; both tabs, the tab and phase deep links, the Copy button, command-block syntax, light, dark, and 360px layouts passed. The command blocks are unchanged from revision 3. The optional restic and DeepSeek agent blocks were not part of the acceptance run. Section 19 (final check) is the acceptance test. The old CLI tooling was removed and survives only in git history.
