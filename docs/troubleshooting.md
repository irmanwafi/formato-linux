# Troubleshooting {#troubleshooting}

Start with the evidence:

```bash
cd ~/formato-linux
./bin/formato doctor
./bin/formato verify
./bin/formato logs
```

The latest log is `~/.local/state/formato/logs/latest.log`.

## Apply refuses to run

`apply` only supports Xubuntu 26.04, amd64. Check:

```bash
cat /etc/os-release
uname -m
```

If the machine is Ubuntu 26.04 without XFCE, the profile is wrong. Add a profile rather than forcing this one.

## No graphical session

The appearance step is deferred when `DISPLAY` and the session bus are unavailable. Log in to the XFCE desktop, open a terminal, and run:

```bash
cd ~/formato-linux
./bin/formato apply --only 40 --yes
```

## Lock screen shows the old wallpaper

Xubuntu 26.04 has a known bug where the lock screen can use a stale wallpaper. Change the desktop wallpaper once after login, or log out and back in. The desktop wallpaper is the source of truth for the next lock.

## Theme did not apply

The theme applies to new applications. Log out and back in first.

Check the values:

```bash
xfconf-query -c xsettings -p /Net/ThemeName
xfconf-query -c xsettings -p /Net/IconThemeName
xfconf-query -c xsettings -p /Gtk/FontName
```

If WhiteSur failed to download, the setup falls back to Greybird and Papirus. The log records the reason. Re-run only the desktop step after fixing the network.

Manual fallback:

```bash
xfconf-query -c xsettings -p /Net/ThemeName -s Greybird-dark
xfconf-query -c xsettings -p /Net/IconThemeName -s Papirus-Dark
```

## Panel is missing or broken

This resets the panel layout. The user loses custom panel edits.

```bash
xfce4-panel --quit
mv ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml \
   ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml.bak
xfce4-panel &
```

The setup itself does not delete panels. If the panel is broken after a manual edit, restore the `.bak` file or reset as above.

## Plank dock is missing

```bash
plank --preferences
```

If Plank does not start from the menu, run it once from a terminal and read the error:

```bash
plank
```

Check the autostart file:

```bash
cat ~/.config/autostart/plank.desktop
```

The setup writes it. If it is missing, re-run step 40.

## Chrome repository fails

```bash
ls -l /etc/apt/sources.list.d/google-chrome.sources
ls -l /etc/apt/keyrings/google-chrome.asc
sudo apt update
```

If the key download failed, check that `https://dl.google.com/linux/linux_signing_key.pub` is reachable. Re-run:

```bash
./bin/formato apply --only 31 --yes
```

Do not use `apt-key`.

## VS Code repository fails

```bash
ls -l /etc/apt/sources.list.d/vscode.sources
ls -l /etc/apt/keyrings/microsoft.asc
sudo apt update
```

The key URL is `https://packages.microsoft.com/keys/microsoft.asc`. The repository is `https://packages.microsoft.com/repos/code`.

## Snap application fails to install

```bash
snap changes
sudo systemctl status snapd
sudo snap install <name>
```

If snapd is healthy but the store is unreachable, check DNS and proxy settings. Snap downloads use the system proxy.

## ArtCraft Flatpak fails

```bash
flatpak remotes
flatpak install --user flathub ai.storyteller.artcraft-launcher
flatpak install --user artcraft-oci ai.storyteller.artcraft-launcher
flatpak repair --user
```

The official remote is `https://getartcraft.com/artcraft-oci.flatpakrepo`. Flathub is added for runtimes.

## Claude Code command not found

The native installer places the binary in `~/.local/bin`.

```bash
ls -l ~/.local/bin/claude
grep -n "formato: local bin" ~/.profile
source ~/.profile
claude --version
```

If the file is missing, re-run:

```bash
./bin/formato apply --only 32 --yes
```

Authentication is separate. Run `claude` and sign in.

## apt or dpkg is locked

```bash
sudo fuser -v /var/lib/dpkg/lock-frontend
ps aux | grep -E 'apt|dpkg' | grep -v grep
```

Wait for the other package manager to finish. Do not delete lock files.

## Not enough disk space

```bash
df -h /
sudo apt clean
sudo journalctl --vacuum-size=200M
```

Review Timeshift snapshots before deleting them. `formato verify` and `doctor` report free space.

## No sound

```bash
pavucontrol
systemctl --user status pipewire
```

Check the output device and mute state in `pavucontrol`. If PipeWire is not running, log out and back in. Audio hardware detection is outside this repository's control.

## Wi-Fi or Bluetooth missing

```bash
rfkill list
lspci -k | grep -A3 -Ei 'network|wireless'
dmesg | grep -i firmware | tail -30
```

Install firmware through Software & Updates, Additional Drivers, or `sudo ubuntu-drivers install`. Reboot. Do not download random firmware from the internet.

## Printer not found

```bash
system-config-printer
lpstat -p -d
avahi-browse -art | grep -i printer
```

Make sure the printer and the computer are on the same network. USB printers should appear after replugging.

## Firewall blocks remote support

```bash
sudo ufw status verbose
sudo ufw allow OpenSSH
```

Only open SSH if remote support is intentional and the SSH server is secured with keys. The setup does not install an SSH server.

## NVIDIA driver or Secure Boot

```bash
ubuntu-drivers devices
mokutil --sb-state
```

If Secure Boot is enabled, the driver signing key must be enrolled through the MOK manager during reboot. If the driver is not loading, check:

```bash
nvidia-smi
dkms status
```

Do not disable Secure Boot without the owner's consent.

## System will not boot

Use a Xubuntu live USB and Timeshift to restore the latest snapshot. If Timeshift is not configured, back up personal files from the live session before attempting repairs. Do not reinstall over the disk before copying the user's data.

## Kernel update left hardware broken

Boot the previous kernel from the GRUB advanced menu. Then:

```bash
uname -r
apt list --installed | grep linux-image
```

Report the working and broken kernel versions. Do not pin a kernel permanently without documenting why.

## Verification fails after a successful apply

Verification is the source of truth. Run it with verbose output and inspect the failing component:

```bash
./bin/formato verify --verbose
```

A soft failure from a vendor download is expected to appear here. Re-run the specific step after fixing the network:

```bash
./bin/formato apply --only 31 --yes
```

## Collect evidence for support

```bash
cd ~/formato-linux
./bin/formato doctor > ~/Desktop/formato-doctor.txt 2>&1
./bin/formato logs > ~/Desktop/formato-log.txt 2>&1
```

Attach both files. They contain no passwords, but review them before sending if the machine has unusual hostnames or usernames.
