# Research notes: Ubuntu 26.04.1 LTS room PC and home server

Checked 2026-12-12 against primary sources and the Ubuntu archive. Read this before editing any command block in `ubuntu-setup.html`.

## Platform

- Ubuntu 26.04 LTS "Resolute Raccoon", released 2026-04-23, supported to April 2031. Point release 26.04.1. GNOME 50. Wayland-only: no X11 session in GDM or GNOME Shell. XWayland keeps old apps working.
- Default terminal is Ptyxis. Default document viewer is Papers, image viewer Loupe, system monitor Resources. Kernel 7.0. The 26.04 family also moves Rust-based sudo and coreutils into the base. Day-to-day commands work, but scripts that parse exact human output should be tested.
- `snapd` is 2.76+ubuntu26.04.3 on amd64. It is a Recommends, not a Depends, of `ubuntu-desktop` and `ubuntu-desktop-minimal`. On a Classic install it can be removed. On TPM-backed FDE the install is Hybrid Classic and snapd is mandatory.
- TPM FDE detection: the system boots a `pc-kernel` snap. `snap list pc-kernel` returns it. Snapcraft says snapd "should not be removed" on Hybrid Classic. Do not purge on that path.
- Install a non-snap browser before purging snapd. The Firefox snap is the browser that opens this HTML; the guide installs Chrome in section 03, then the snap removal block stops if `google-chrome-stable` is missing.
- This guide targets a Classic install with a LUKS passphrase. The user confirmed that install choice and that Ubuntu is already running on the GTX 1660 Super room PC.

## Apt source conventions

- Ubuntu 26.04 uses apt 3.x. Vendor repos use deb822 `.sources` files with `Signed-By` pointing at `/etc/apt/keyrings`. No `apt-key`, no PPAs.
- The NVIDIA Container Toolkit repository is a flat repository. Its vendor list uses a `$(ARCH)` placeholder. The guide writes the explicit `amd64` path and a `.list` with `signed-by`. This is the one non-deb822 source.

## Desktop applications

| Item | Verified fact |
| --- | --- |
| Firefox | Mozilla apt suite `mozilla`, component `main`, package `firefox`. Ubuntu's `firefox` package is a snap stub. Key fingerprint `35BA A0B3 3E9E B396 F59C A838 C0BA 5CE6 DC63 15A3`. Resolute uses deb822. Pin origin `packages.mozilla.org` at 1000, and pin Ubuntu's `firefox` and `thunderbird` at -1. |
| Thunderbird | Mozilla apt suite `thunderbird-deb`, component `main`, package `thunderbird` version `1:160.0~build1`. Same key and pins. Optional in the guide. |
| Chrome | Google apt suite `stable`, component `main`, package `google-chrome-stable`, key `https://dl.google.com/linux/linux_signing_key.pub`. |
| Bitwarden | Flathub app `com.bitwarden.desktop`. The desktop file for the dock is `com.bitwarden.desktop.desktop`. |
| Discord | Vendor deb bootstrapper at `https://discord.com/api/download?platform=linux&format=deb`. It installs into the home directory and self-updates, so apt does not manage later updates. |
| ArtCraft office | Flatpak OCI remote `https://getartcraft.com/artcraft-oci.flatpakrepo`. App IDs: `ai.storyteller.pdfcraft`, `ai.storyteller.wordcraft`, `ai.storyteller.deckcraft`, `ai.storyteller.gridcraft`. Maturity on 2026-12-09: PdfCraft early alpha, WordCraft, DeckCraft, and GridCraft in development. Keep LibreOffice and the revert block. |
| ArtCraft native deb | The `artcraft-0.41.1-linux-x86_64.deb` on GitHub is package `art-craft`, described as "AI image and video creation", depends on `libwebkit2gtk-4.1-0` and `libgtk-3-0`, and installs `ArtCraft.desktop` and `/usr/bin/artcraft`. It is not the office suite. Do not substitute it. |
| VS Code | Microsoft apt suite `stable`, component `main`, package `code`, key `https://packages.microsoft.com/keys/microsoft.asc`. Extension `anthropic.claude-code`. |
| Claude Code | Anthropic apt repo `https://downloads.claude.ai/claude-code/apt/stable`, suite `stable`, component `main`, package `claude-code`. Key fingerprint `31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE`. Apt installs do not auto-update; use `apt upgrade`. No Node requirement. |
| Node | Ubuntu 26.04 ships `nodejs` 22.22.1+dfsg. `npm` is a separate package. Do not use `sudo npm install -g`. `nodejs` depends on `node-corepack` 0.24.0; `sudo corepack enable` and `corepack prepare pnpm@10 --activate` provide pnpm. `pnpm@latest` resolves to pnpm 12, whose `.mjs` layout Corepack 0.24 cannot run; it fails with `Cannot find module .../bin/pnpm.cjs`. Projects should pin pnpm in `packageManager`. |
| GitHub CLI | Ubuntu universe package `gh` 2.46.0-4. `gh ssh-key add` supports `--type authentication` and `--type signing`. Uploading keys needs the `admin:public_key` (authentication) and `admin:ssh_signing_key` (signing) scopes. The default login token omits them; use `gh auth login --scopes "admin:public_key,admin:ssh_signing_key"` or `gh auth refresh -h github.com -s admin:public_key,admin:ssh_signing_key`. |
| uv | Not packaged in Ubuntu 26.04. Official installer `https://astral.sh/uv/install.sh` returns HTTP 200. It installs `uv` and `uvx` into `~/.local/bin`. |
| Ptyxis | Desktop file `org.gnome.Ptyxis.desktop`. Font keys are `org.gnome.Ptyxis use-system-font` and `org.gnome.Ptyxis font-name`. Open Ptyxis once if the keys are missing. |
| Papers | Desktop file `org.gnome.Papers.desktop`. Used in the ArtCraft revert block. |

- Claude Code with DeepSeek: the DeepSeek docs use ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic, ANTHROPIC_AUTH_TOKEN as the DeepSeek API key, ANTHROPIC_MODEL=deepseek-flash[1m], and the OPUS, SONNET, HAIKU, subagent, effort, and compact variables. Store them in ~/.config/claude-code/deepseek.env (mode 600) and source the file before claude. /login is the Anthropic account flow and is not used with the DeepSeek endpoint; "Not logged in" can be cosmetic. A literal <your DeepSeek API Key> in a shell is parsed as a redirection, so use the quoted placeholder in the file and replace it with the real key. The guide's section 11 creates the file.

## Personal apps and notes

- Obsidian official vendor deb: GitHub repo `obsidianmd/obsidian-releases`, latest checked `v1.15.1`, asset `obsidian_1.15.1_amd64.deb`, 107,976,848 bytes. Package `obsidian`, installed size about 347 MB, desktop ID `md.obsidian.Obsidian.desktop`, binaries under `/opt/Obsidian`, `/usr/bin/obsidian`, and `/opt/Obsidian/obsidian-cli`. The deb postinst installs an AppArmor profile on Ubuntu 24+. There is no Obsidian apt repository. The guide resolves the latest release with the GitHub API and verifies the published SHA256 digest before `apt install`. Re-run the block to update.
- Syncthing: Ubuntu package `syncthing` 1.29.5~ds1-3. System unit `/usr/lib/systemd/system/syncthing@.service` and user unit `/usr/lib/systemd/user/syncthing.service`. The guide enables `syncthing@$USER.service` and exposes the GUI on `127.0.0.1:8384` with `sudo tailscale serve --bg http://127.0.0.1:8384`. Set a GUI username and password before serve; the default GUI has no authentication. The GUI is tailnet-only. The MacBook needs Syncthing and the room PC device ID. Conflict files are possible.
- Telegram: Flathub `org.telegram.desktop`, desktop ID `org.telegram.desktop.desktop`.
- VLC: apt `vlc`, desktop ID `vlc.desktop`.
- VS Code and Bitwarden were already in the guide. VS Code is in the dev section, Bitwarden is in the desktop apps section.
- The user did not select Slack, Zoom, Signal, OBS Studio, Kdenlive, or Steam. They remain out of scope.

## Remote access and server services

- Tailscale is the chosen private network. It is simpler than Twingate for one personal server: free personal plan, official apt repo, MagicDNS, and ACLs. The vendor repo is `https://pkgs.tailscale.com/stable/ubuntu`, suite `resolute`, component `main`, key `https://pkgs.tailscale.com/stable/ubuntu/resolute.noarmor.gpg`. The vendor list points at `/usr/share/keyrings/tailscale-archive-keyring.gpg`; the guide uses `/etc/apt/keyrings/tailscale-archive-keyring.gpg` and the same `Signed-By` path.
- OpenSSH is a deliberate exception to the repo's no-SSH rule because the target is a home server and the user chose remote access. It is restricted to `tailscale0` by UFW, key-only, no root login, no password login. Nothing is port-forwarded.
- UFW is enabled with `ufw --force enable`. The `--force` flag skips the interactive SSH warning that otherwise blocks a pasted block. The rules are default deny incoming, allow outgoing, and allow all on `tailscale0`.
- GNOME Remote Desktop is installed from apt. The man page documents `grdctl rdp enable`, `grdctl rdp set-credentials USERNAME PASSWORD`, and `grdctl status`. It does not document `--system` or login-screen access. Use Settings > System > Remote Desktop for Remote Login at the GDM screen. The guide states this.
- Cockpit packages: `cockpit`, `cockpit-storaged`, `cockpit-networkmanager`, `cockpit-packagekit`. Enable `cockpit.socket`. Access is `https://<tailscale-ip>:9090`; the certificate is self-signed. UFW allows only `tailscale0`.
- `gnome-remote-desktop`, `cockpit-*`, `openssh-server`, `restic`, `nvtop`, `smartmontools`, `nvme-cli`, `btop`, `flatpak`, and `xdg-desktop-portal-gnome` all return HTTP 200 on the resolute package index.
- Always-on settings: `gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type 'nothing'` and mask `sleep.target`, `suspend.target`, `hibernate.target`, `hybrid-sleep.target`. This is deliberate for a home server.
- Journald is set to `Storage=persistent` with a 500 MB cap. Logs survive reboots.
- A LUKS passphrase means the machine is unreachable after a reboot until someone unlocks it at the keyboard. The guide warns about this and recommends a UPS or revisiting TPM FDE. It does not add a remote-unlock mechanism.
- `unattended-upgrades` covers Ubuntu security origins. Docker, Tailscale, Claude Code, VS Code, Chrome, and Mozilla update through the guide's manual update block.
- Telemetry removed: `ubuntu-report`, `ubuntu-insights`, `whoopsie`. `apport` stays for local diagnostics.
- Backups: restic is optional and needs an external disk. Timeshift is system rollback, not a data backup.

## GPU and containers

- Target GPU: NVIDIA GTX 1660 Super, 6GB VRAM, Turing. The guide installs the Ubuntu-recommended driver with `sudo ubuntu-drivers install`. Do not hardcode a driver version. Secure Boot may require MOK enrollment and a reboot; the guide never forces the reboot.
- Docker apt repo: `https://download.docker.com/linux/ubuntu`, suite `resolute`, component `stable`, architectures `amd64`, key `https://download.docker.com/linux/ubuntu/gpg`. The `resolute` Release was published 2026-12-11. Packages: `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-buildx-plugin`, `docker-compose-plugin`.
- NVIDIA Container Toolkit: key `https://nvidia.github.io/libnvidia-container/gpgkey`, flat repo `https://nvidia.github.io/libnvidia-container/stable/deb/amd64/`, package `nvidia-container-toolkit`. The key URL returns an armored key block; dearmor it with `gpg --dearmor` before writing `/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg`. apt ignores an armored file named `.gpg` with `unsupported filetype` and `NO_PUBKEY`, and the toolkit install then fails silently in a long pasted block. Configure with `sudo nvidia-ctk runtime configure --runtime=docker` and restart Docker. GPU smoke test is `sudo docker run --rm --gpus all ubuntu nvidia-smi`.
- Docker daemon file: `json-file` logs capped at 10 MB x 3 and `live-restore: true`. This prevents unbounded container logs and keeps containers running when Docker restarts.
- Docker bypasses UFW. A container published with `-p 0.0.0.0:PORT:PORT` is reachable on the LAN even when UFW denies incoming. The guide tells the reader to bind to `127.0.0.1` or use Tailscale Serve. The AI repo must follow the same rule.
- No Ollama, Open WebUI, ComfyUI, or models in this guide. The separate AI repo owns that stack. The 6GB card is for light models at most; heavy ComfyUI and SDXL stay on the remote RTX server.

## Build decisions

- The user chose: Classic LUKS install, ArtCraft for every office format, base plus Docker plus GPU, personal room PC and home server, Tailscale for remote access, Cockpit, Chrome, Bitwarden, Discord, Obsidian, Syncthing, Telegram, VLC, no local AI in this guide.
- Samba was not selected. Restic is optional. The guide keeps the stock Yaru theme and wallpaper.
- The guide is 18 sections and 82 command blocks. It opens with a stack-at-a-glance table and a 2026 shifts table.
- Base tools include `cmake`, `ninja-build`, and `pkg-config` for native AI builds.

## Verification performed 2026-12-12 and 2026-12-13

- Every command block in the HTML was parsed and compared exactly against the source command strings. 82 of 82 matched. All 82 also pass `bash -n` syntax checking.
- `grep -nE 'href="http|src="http|@import|url\(http' ubuntu-setup.html` returned nothing.
- No em dashes, no emojis.
- Playwright opened the page over a local HTTP server because the Playwright MCP blocks `file://`. The page made one network request, the HTML itself. The Geist fonts loaded from the inline base64. The Copy button changed to "Copied". There were no console errors.
- Light, dark, and 360px layouts were captured. Page-level horizontal overflow was false at 360px. Individual command blocks scroll horizontally inside their own boxes, which preserves copyable lines.
- Print emulation hid the Copy buttons and the header, and switched to a white background.
- Revision 3 (2026-12-13): 20 sections, 92 Copy buttons, 91 shell blocks plus the agent prompt. All blocks render, the Copy button works, and light, dark, and 360px layouts pass with no page-level overflow. The guide was exercised on the GTX 1660 Super machine, including Chrome before snap removal, the NVIDIA Container Toolkit, UFW, Tailscale, SSH, Cockpit, and the Chrome X11 paste fix. The optional restic and DeepSeek agent blocks were not part of the acceptance run. Section 19 is the acceptance test.
- Revision 4 (2026-12-13): two views (Overview + Guide), 20 sections, 92 Copy buttons, 91 shell blocks plus the agent prompt, and five phase dividers. The Overview adds the 60-second map, superbike legend, phase gates, recovery board, and glossary. The developer sections now precede the GPU and Docker sections. Tabs and deep links work; light, dark, and 360px pass; the Copy button works on the Guide tab. Section 19 remains the acceptance test.

## Open risks

- The NVIDIA driver was installed on 2026-12-13 (620.73.04). Secure Boot MOK enrollment remains machine-specific.
- The snapd purge was executed on 2026-12-13 after Chrome was installed. Any future run must confirm a non-snap browser before purge.
- Bitwarden runs on X11 and Chrome runs on Wayland. The guide pins Chrome to X11 for paste. Revisit when the GNOME/Chromium clipboard bridge is fixed.
- A LUKS passphrase and remote reboots conflict. After a power loss or reboot, the machine needs a human at the keyboard before Tailscale or SSH returns.
- The acceptance machine is not LUKS-encrypted; root is ext4 directly. The LUKS boot caveat is conditional. The login and sudo passwords do not encrypt the disk.
- Docker published ports bypass UFW. The AI repo must bind to localhost or use Tailscale Serve.
- Obsidian is a vendor deb with no apt repo. Re-run the block to update. It is about 108 MB download and 347 MB installed.
- Syncthing can create conflict files if the same note is edited on both machines. Do not edit concurrently.
- ArtCraft office is alpha. Formatting or save failures are possible. Keep LibreOffice and backups.
- `grdctl --system` is not documented in the resolute man page. Use the Remote Desktop settings GUI for login-screen access.
- Docker and Tailscale `resolute` packages were verified from repository metadata, not from an installed system.
- 6GB VRAM limits local models. This guide only prepares the GPU and Docker foundation.

## Sources

- [Ubuntu 26.04 release notes](https://documentation.ubuntu.com/release-notes/26.04/)
- [Ubuntu 26.04.1 desktop announcement](https://ubuntu.com/blog/upgrade-your-desktop-ubuntu-26-04-lts)
- [ubuntu-desktop package](https://packages.ubuntu.com/resolute/ubuntu-desktop)
- [ubuntu-desktop-minimal package](https://packages.ubuntu.com/resolute/ubuntu-desktop-minimal)
- [Snapcraft decommissioning and Hybrid Classic](https://snapcraft.io/docs/explanation/security/decommissioning/)
- [Mozilla Firefox Linux install](https://support.mozilla.org/en-US/kb/install-firefox-linux)
- [Mozilla apt package index](https://packages.mozilla.org/apt/dists/mozilla/main/binary-amd64/Packages)
- [Mozilla Thunderbird apt package index](https://packages.mozilla.org/apt/dists/thunderbird-deb/main/binary-amd64/Packages)
- [Claude Code setup](https://code.claude.com/docs/en/setup)
- [Claude Code VS Code extension](https://code.claude.com/docs/en/vs-code)
- [Claude Code apt package index](https://downloads.claude.ai/claude-code/apt/stable/dists/stable/main/binary-amd64/Packages)
- [Docker Ubuntu install](https://docs.docker.com/engine/install/ubuntu/)
- [Docker resolute Release](https://download.docker.com/linux/ubuntu/dists/resolute/Release)
- [NVIDIA Container Toolkit install guide](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)
- [Tailscale package list](https://pkgs.tailscale.com/stable/ubuntu/resolute.tailscale-keyring.list)
- [ArtCraft Linux channels](https://getartcraft.com/linux)
- [Bitwarden on Flathub](https://flathub.org/apps/com.bitwarden.desktop)
- [Obsidian releases](https://github.com/obsidianmd/obsidian-releases/releases)
- [Syncthing package](https://packages.ubuntu.com/resolute/syncthing)
- [Telegram on Flathub](https://flathub.org/apps/org.telegram.desktop)
- [VLC package](https://packages.ubuntu.com/resolute/vlc)
- [Tailscale Serve](https://tailscale.com/kb/1242/tailscale-serve)
- [grdctl man page](https://manpages.ubuntu.com/manpages/resolute/en/man1/grdctl.1.html)
- [Node.js package](https://packages.ubuntu.com/resolute/nodejs)
- [GitHub CLI package](https://packages.ubuntu.com/resolute/gh)
