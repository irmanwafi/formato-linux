# Remote access TLDR

Keep this file on the machine and in the repo. For the full machine state and the MacBook resume checklist, read `PC01-STATUS.md`.

- Node: `pc01`
- Tailscale IP: `100.78.91.13`
- MagicDNS: `pc01.tail04dbf9.ts.net`
- User: `litchirays`
- Tailnet-only ports: SSH 22, Cockpit 9090, RDP 3389 when enabled
- UFW: deny incoming, allow outgoing, allow all on `tailscale0`
- Never port-forward 22, 3389, or 9090 on the router
- State checked: 2026-12-13
- Views: in `ubuntu-setup.html`, the Overview tab is the map; the Guide tab has the command blocks.

## Already running

| Service | State | Notes |
| --- | --- | --- |
| Tailscale | logged in | node `pc01` |
| OpenSSH | active | key-only, no root, no password, `AllowUsers litchirays` |
| Cockpit | active | `https://pc01.tail04dbf9.ts.net:9090` |
| UFW | active | tailnet-only |
| Syncthing | active | GUI `http://127.0.0.1:8384`, set a GUI password before serve |
| RDP | disabled | enable in Settings if needed |

## MacBook setup

1. Install Tailscale on the MacBook and sign in to the same account.
2. Create an SSH key if you do not have one:

```bash
ssh-keygen -t ed25519
cat ~/.ssh/id_ed25519.pub
```

3. Add the public key on the PC:

```bash
read -rp "Paste the MacBook public key: " PUBKEY
printf '%s\n' "$PUBKEY" >> "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys"
```

4. Connect from the MacBook:

```bash
ssh litchirays@pc01.tail04dbf9.ts.net
```

If MagicDNS is off, use `ssh litchirays@100.78.91.13`.

SSH is key-only. It stays closed until the MacBook public key is in `authorized_keys`.

## Cockpit

Open from the MacBook:

```text
https://pc01.tail04dbf9.ts.net:9090
```

Log in as `litchirays` with the system login password. Accept the self-signed certificate. On the PC itself, `https://127.0.0.1:9090` works too.

## RDP (optional)

1. On the PC: Settings > System > Remote Desktop, enable RDP, and set its username and password.
2. On the MacBook: connect with Windows App or Microsoft Remote Desktop to `pc01.tail04dbf9.ts.net:3389`.
3. UFW already allows 3389 only on `tailscale0`.

Port 3389 is not listening until you enable RDP.

## Syncthing (optional)

1. On the PC open `http://127.0.0.1:8384`.
2. Set a GUI username and password first.
3. Add the Obsidian vault folder and the MacBook device.
4. Then expose the GUI on the tailnet:

```bash
sudo tailscale serve --bg http://127.0.0.1:8384
sudo tailscale serve status
```

Use the printed HTTPS URL from the MacBook. Do not use `tailscale funnel`; that would expose it publicly.

## What to know

- This PC is not LUKS-encrypted: root is plain ext4. The LUKS boot caveat applies only if you reinstall with encryption. A login or sudo password is not disk encryption.
- UFW allows incoming only on `tailscale0`. LAN traffic to 22, 3389, and 9090 is blocked by design.
- Cockpit and RDP use the tailnet. Never port-forward them.
- Set the Syncthing GUI username and password before running `tailscale serve`.
- Chrome is pinned to X11 so Bitwarden copy/paste works. To undo: `rm ~/.local/share/applications/google-chrome.desktop` and reopen Chrome.
- Agent mode: section 11 of the guide installs the GLM and DeepSeek launchers from `claude-machine`. Keys stay in `~/.config/claude-machine/.env`, mode 600, and never in this repo.
- The setup guide is `ubuntu-setup.html` (revision 4). Re-copy it to the pendrive if you keep one.

## Monthly maintenance

```bash
sudo apt update
sudo apt full-upgrade -y
sudo apt autoremove --purge -y
sudo apt clean
flatpak update -y --noninteractive
uv self update
sudo fwupdmgr refresh --force
sudo fwupdmgr get-updates
```

Check the machine:

```bash
tailscale status
tailscale ip -4
sudo ufw status verbose
systemctl status ssh
systemctl status cockpit.socket
systemctl status syncthing@litchirays.service
```

## Still optional

- restic backups: needs an external disk. See `ubuntu-setup.html` section 18.
- GitHub verified commits: automatic signing is off and the SSH signing key is not uploaded. See `PC01-STATUS.md` and `ubuntu-setup.html` section 09.
- Ubuntu Pro: optional, check with `sudo pro status`.
