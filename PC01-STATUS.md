# PC01 status and MacBook handoff

Last updated: 2026-12-26

Read this with `REMOTE-ACCESS.md` before continuing work on the room PC. Claude Code on the MacBook or on PC01 should read both files before changing anything.

Do not put passwords, private keys, API keys, or the DeepSeek key in this repo. It is public.

## Machine

| Item | Value |
| --- | --- |
| Hostname | `PC01` |
| User | `litchirays` |
| Sudo | same user password |
| OS | Ubuntu 26.04.1 LTS, GNOME Shell 50.1, Wayland |
| Kernel | `7.0.0-48-generic` |
| Architecture | x86-64 |
| GPU | NVIDIA GeForce GTX 1660 SUPER |
| NVIDIA driver | 620.73.04 |
| Disk | 465.8 GB NVMe, root `/dev/nvme0n1p2` ext4 |
| Disk encryption | none. No LUKS, no boot passphrase |
| Docker | 29.10.2 with the `nvidia` runtime |
| LAN IP | `192.168.1.6` (may change) |
| Tailscale IPv4 | `100.78.91.13` |
| Tailscale IPv6 | `fd7a:115c:a1e0::801:5bfd` |
| Tailscale DNS | `pc01.tail04dbf9.ts.net` |
| Tailnet | `tail04dbf9.ts.net` |
| Tailscale account | `irmandecode@gmail.com` (Irman) |
| Tailscale console | `https://console.tailscale.com/admin/machines` |
| Tailscale version | 1.106.5 |
| Syncthing device ID | `ACBT25M-HMLHJ7L-BY5LETL-GABTDIW-3KTSPYI-AME26VR-B6VA4GJ-APUUUQX` |

## Done and verified

- Ubuntu base, NVIDIA driver, Docker with the GPU runtime, and a passing GPU smoke test.
- Tailscale is up as node `pc01`.
- OpenSSH, Cockpit on 9090, and UFW are active. UFW allows incoming traffic only on `tailscale0`.
- Chrome is pinned to X11. Bitwarden copy and paste into Chrome works.
- Desktop apps, ArtCraft, LibreOffice, and Syncthing are installed. The Syncthing service is active, but its GUI has no username or password yet and is localhost-only.
- Git and GitHub CLI are configured for `irmanwafi`. The SSH key at `~/.ssh/id_ed25519` still has a passphrase, but automatic commit and tag signing is off to avoid a prompt after reboot. The key remains for optional GitHub use.
- The guide is `ubuntu-setup.html` revision 4 with Overview and Guide tabs. The day-to-day remote details are in `REMOTE-ACCESS.md`.

## SSH server state

The SSH server is key-only, no root login, no password login, and `AllowUsers litchirays`. The `~/.ssh/authorized_keys` file is currently empty, so SSH is closed to everyone until the MacBook public key is added. This is intentional.

PC01 SSH host key fingerprint:

```text
SHA256:DJYX9gKcjO4O/1VHrg5jxJlmS0b4YtnjOPI++4PPAXc (ED25519)
```

## Git signing

Automatic commit and tag signing is off (`commit.gpgsign=false`, `tag.gpgsign=false`) so a reboot never asks for the SSH key passphrase. The key at `~/.ssh/id_ed25519` still has its passphrase and is not uploaded to GitHub. The Git identity remains `irmanwafi <irmandecode@gmail.com>`.

To re-enable signing after uploading the public key:

```bash
ssh-add ~/.ssh/id_ed25519
git config --global commit.gpgsign true
git config --global tag.gpgsign true
```

The passphrase is then asked once per session when you sign.

## Pending on the MacBook

1. Install Tailscale on the MacBook and sign in as `irmandecode@gmail.com`. The MacBook appears as a device in the Tailscale console.
2. Create or use an SSH key on the MacBook:

```bash
ssh-keygen -t ed25519
cat ~/.ssh/id_ed25519.pub
```

3. Add that public key on PC01:

```bash
read -rp "Paste the MacBook public key: " PUBKEY
printf '%s\n' "$PUBKEY" >> "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys"
```

4. Test from the MacBook:

```bash
ssh litchirays@pc01.tail04dbf9.ts.net
```

The host key should match the fingerprint above. If MagicDNS is off, use `ssh litchirays@100.78.91.13`.

5. Cockpit from the MacBook: `https://pc01.tail04dbf9.ts.net:9090`. Log in as `litchirays` with the PC01 user password. Accept the self-signed certificate.
6. Syncthing: on PC01, open `http://127.0.0.1:8384` and set a GUI username and password first. Add the Obsidian vault and the MacBook device. Then on PC01 run:

```bash
sudo tailscale serve --bg http://127.0.0.1:8384
sudo tailscale serve status
```

Do not run the serve block before the GUI username and password are set. Do not use `tailscale funnel`.

7. Optional RDP: Settings > System > Remote Desktop on PC01. Enable it, set credentials, then connect from the MacBook to `pc01.tail04dbf9.ts.net:3389` with Windows App.
8. Optional restic backups: needs an external disk.
9. Optional GitHub Verified badge: automatic signing is off and the SSH signing key is not uploaded to GitHub. Upload only the signing key if wanted, then re-enable signing as described in Git signing. The public key fingerprint is `SHA256:DHjgHLeB+ZXsNqM5WME3RdwpQbfitMrogNcVbIjVIJQ`.

## Guardrails for Claude Code

- Read this file, `REMOTE-ACCESS.md`, and the guide's Overview tab before acting.
- PC01 is reachable only over Tailscale. Never port-forward 22, 3389, or 9090.
- Do not run unattended root. Ask for approval before sudo, firewall, SSH, RDP, disk, or encryption changes.
- Do not expose the Syncthing GUI before its username and password are set.
- There is no LUKS on this PC. Do not attempt an in-place encryption conversion. If LUKS is wanted, plan a backup and a reinstall.
- Never put passwords, private keys, API keys, or the DeepSeek key in this repo. The PC01 user password and SSH key passphrase are in Bitwarden.
- If PC01 is lost, revoke the `pc01` device in the Tailscale console.
- The guide's command blocks are the contract. Prefer them over ad hoc commands.
- The MacBook public key goes in `authorized_keys`; never paste a private key.

## Claude Code, GLM, and DeepSeek

Set up on 2026-12-26 from the private `claude-machine` repo, which owns all Claude and AI agent setup. Plain `claude` and Claude Desktop use the Anthropic account. `claude-glm` and `claude-ds` use the other providers. Keys are in `~/.config/claude-machine/.env`, mode 600.

The earlier `~/.config/claude-code/deepseek.env` method is retired. Do not add provider variables to `.bashrc`: they redirect every `claude` command.

## Google Drive

Two accounts are mounted in Files with rclone, and set to reconnect at login. Setup: `google-drive/setup.sh`. If a folder is empty, run `systemctl --user restart gdrive`, or the same with the second account's name.

## Repo state

- `ubuntu-setup.html`: revision 4, Overview and Guide tabs.
- `REMOTE-ACCESS.md`: day-to-day remote TLDR.
- `PC01-STATUS.md`: this handoff.
- The MacBook gets all of it with `git pull`.

## Resume checklist

- [ ] MacBook Tailscale installed and signed in.
- [ ] MacBook public key in PC01 `authorized_keys`.
- [ ] SSH from the MacBook works.
- [ ] Cockpit opens from the MacBook.
- [ ] Syncthing GUI username and password set.
- [ ] Obsidian vault and MacBook device added.
- [ ] `tailscale serve` for Syncthing run.
- [ ] RDP decided and configured if wanted.
- [ ] restic decided if an external disk is available.
- [ ] GitHub Verified badge decided (automatic signing is off for now).
- [x] GLM and DeepSeek launchers on PC01.
- [x] Google Drive in Files on PC01.
