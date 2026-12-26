# formato-linux project instructions

## Mission

Two guides at the repo root are the products:

- `xubuntu-setup.html`: a self-contained, offline, copy-paste setup guide for a fresh Xubuntu 26.04 LTS desktop.
- `ubuntu-setup.html`: a self-contained, offline, copy-paste setup guide for an Ubuntu 26.04.1 LTS room PC and home server with a GTX 1660 Super.

Lit pastes each block into the target machine by hand. There is no installer to run. The old CLI installer and tooling were removed (recoverable from git history, commits before `538344d`); do not rebuild them unless Lit asks.

## Repository shape

- `xubuntu-setup.html`: the Xubuntu guide. It must not change the desktop wallpaper: the stock Xubuntu wallpaper stays as shipped.
- `ubuntu-setup.html`: the Ubuntu room PC and home server guide. It must not change the desktop wallpaper or the stock Yaru theme.
- Both guides are opened from a pendrive on a machine with nothing on it. Neither page may depend on this repo being on the target machine (no block reads from `~/formato-linux` or any repo path).
- `99-archive/research-notes.md`: the verified Xubuntu facts (package names, vendor URLs, xfconf and gsettings properties, WhiteSur pins). Read it before editing an Xubuntu command block.
- `99-archive/research-notes-ubuntu.md`: the verified Ubuntu facts (package names, vendor URLs, apt sources, Tailscale, Docker, NVIDIA, ArtCraft, remote access). Read it before editing an Ubuntu command block.
- `99-archive/docs/theme/fonts/`: the Geist woff2 files both guides embed as base64. Keep them.
- `README.md`: one page. Explains how to open and follow both guides.
- `REMOTE-ACCESS.md`: the TLDR for the tailnet, MacBook SSH key, Cockpit, RDP, Syncthing, UFW, and maintenance. Keep the machine-specific values current.
- `PC01-STATUS.md`: the current PC01 machine state, pending MacBook steps, and guardrails. Read it and `REMOTE-ACCESS.md` before continuing room PC work.
- `google-drive/setup.sh`: mounts a Google Drive in Files with rclone. The Ubuntu guide downloads it from GitHub; it must keep working as a single file.
- Claude, DeepSeek, GLM, shell launchers, and agent setup belong in the private `claude-machine` repo. Do not add them here. Section 11 of the Ubuntu guide only clones that repo and runs its light install.
- This repo is public. Never add keys, company hostnames, or account names.
- The root stays two product HTMLs, the repo docs, and `google-drive/`. Anything else goes in `99-archive/` or is deleted.

## Rules for xubuntu-setup.html

- Self-contained: inline CSS and JS, fonts embedded as base64 from `99-archive/docs/theme/fonts/`. Never add `href="http`, `src="http`, `@import`, or `url(http`. The font base64 blocks live in the `<style>` tag; the regeneration one-liner is in an HTML comment at the top of the file.
- Geist Sans and Geist Mono only. Light and dark via `prefers-color-scheme`. Print styles hide the Copy buttons. No em dashes. No emojis.
- Every command lives in a `.cmd` block with a Copy button. Blocks are independent and safe to re-run.
- Escape `&`, `<`, and `>` inside `<code>` as HTML entities. A wrong entity silently breaks a pasted command.
- One block per logical action. Long blocks are acceptable; never merge blocks that a user may want to run at different times.
- Order matters: preflight before installs, Chrome before snap removal, personal apps before developer and server work, security last.

## Rules for ubuntu-setup.html

- Self-contained: inline CSS and JS, fonts embedded as base64 from `99-archive/docs/theme/fonts/`. Never add `href="http`, `src="http`, `@import`, or `url(http`. The font base64 blocks live in the `<style>` tag.
- Stock Ubuntu 26.04.1 GNOME 50, Wayland, Yaru theme, and stock wallpaper. No macOS theme, no Plank, no custom icons or cursors, no wallpaper change.
- APT-first. No Snap apps. The guide removes snapd only on a Classic install, after the preflight confirms `snap list pc-kernel` is empty. On TPM FDE or Hybrid Classic, snapd is part of the boot chain and must stay.
- Order: install Chrome before removing snapd so the reader keeps a browser. Personal desktop apps come before developer tools; GPU, Docker, remote access, and UFW come last.
- The page has two views: Overview is the map (60-second TLDR, bike legend, phase gates, recovery board, glossary); Guide is the authoritative runbook. The Overview may summarize and link, never duplicate command blocks.
- Replace the Ubuntu Firefox and Thunderbird snap stubs with the official Mozilla debs and pins. Use the official Claude Code apt repo, not the native installer.
- Tailscale is the private network. OpenSSH is allowed only as the deliberate exception below, restricted to `tailscale0`, key-only, no root login, no password login. RDP and Cockpit are also tailnet-only. Never port-forward 22, 3389, or 9090.
- NVIDIA: install the Ubuntu-recommended driver and the NVIDIA Container Toolkit because the target has a GTX 1660 Super and Lit chose the GPU stack. Never install a hardcoded driver version.
- ArtCraft office apps are Flatpak OCI only. The native ArtCraft `.deb` is a different product (AI image and video) and must not be substituted. Mark the office apps as early alpha and keep the LibreOffice fallback.
- No local AI models or inference stack in this guide. The separate AI repo owns Ollama, Open WebUI, ComfyUI, and models. The Ubuntu guide stops at the GPU container foundation.
- Personal apps are optional and limited to what Lit uses: Obsidian from the official vendor deb, Syncthing from apt with a tailnet-only GUI, Telegram from Flathub, and VLC from apt. VS Code and Bitwarden are already in the core sections. Do not add Slack, Zoom, Signal, OBS, Kdenlive, or Steam unless Lit asks.
- Keep the NVIDIA, Docker, Tailscale, and Claude Code apt source files in deb822 format with `/etc/apt/keyrings`. The one exception is NVIDIA's flat repository, which uses its documented `.list` with an explicit `amd64` path.

## Rules for commands

- Official channels only: vendor apt repos with deb822 `.sources` plus `/etc/apt/keyrings`, vendor `.deb`, Snap Store, Flatpak. No PPAs, no download aggregators, no `curl | bash`.
- Download to a file, then run or install it.
- Never use `apt-key`. Use `Signed-By`.
- Use `7zip`, not `p7zip-full` (removed in 26.04).
- Theme installs pin exact upstream commits (see research notes). Fallback is Greybird and Papirus.
- Never flash firmware, repartition, change encryption, or force a reboot. Proprietary GPU drivers are reported in the Xubuntu guide. The Ubuntu guide installs the Ubuntu-recommended NVIDIA driver because Lit chose the GPU stack for the GTX 1660 Super.
- Never install an SSH server in the Xubuntu guide. The Ubuntu guide installs OpenSSH as a deliberate exception for the home server, restricted to the Tailscale interface, key-only, no root login, no password login, no public port.
- Anything optional and skippable gets `|| true` so a failure does not punish the next line.

## Verification before committing changes to a guide

1. `grep -nE 'href="http|src="http|@import|url\(http' xubuntu-setup.html ubuntu-setup.html` must return nothing.
2. No em dashes in any tracked file.
3. Open both tabs in a browser, click at least one Copy button on the Guide tab, and screenshot light, dark, and 360px wide for both tabs. No horizontal overflow. Test the tab switch and a phase deep link. If Playwright blocks `file://`, serve the single file over a local HTTP server and state that in the report; also verify the static self-containment grep.
4. Spot-check a few `<code>` blocks' rendered text against the intended commands (heredocs, `&&`, `2>&1`, and `&format=deb` are the usual escape failures). For the Ubuntu guide, run a parser comparison over every command block.
5. For the Ubuntu guide, run the preflight on the target machine before the snap removal block, and confirm Chrome is installed. If `snap list pc-kernel` returns a kernel snap, do not purge snapd.

## Workflow

- Commit and push after each verified change. Lit copies the relevant HTML to a pendrive; remind about re-copying it when the guide changes.
- When adding an app: add a section with the official channel, verify the URL with curl first, and record the facts in the matching research notes file.
- Do not grow the root. The root holds the two product HTMLs, the repo docs, and `google-drive/`. Anything not needed to follow a guide goes in `99-archive/` or is deleted (git history keeps it).

## PC01 handoff

Read `PC01-STATUS.md` and `REMOTE-ACCESS.md` before changing the room PC or continuing from the MacBook. The PC is set up locally. The MacBook Tailscale login, SSH public key, and Syncthing GUI authentication are the main pending items. Never put secrets in the repo. Do not port-forward. Do not run unattended root. `/login` is the Anthropic account flow; GLM and DeepSeek use the `claude-glm` and `claude-ds` launchers from `claude-machine` and need no `/login`.
