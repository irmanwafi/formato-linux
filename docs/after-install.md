# After install {#after-install}

Work through this list with the user. The machine is usable before every item is complete, but these steps finish the setup.

## 1. Reboot

A kernel, driver, or firmware change may require a restart.

```bash
[ -f /var/run/reboot-required ] && echo "reboot required"
```

If the setup report lists a recommended proprietary GPU driver, open Software & Updates > Additional Drivers and install it. Reboot afterwards. If Secure Boot is enabled, complete MOK enrollment during the reboot. The machine shows a blue MOK manager screen. Follow the prompts with the password chosen during driver installation. The profile does not install proprietary drivers automatically.

## 2. Sign in

| Application | What to do |
| --- | --- |
| Google Chrome | Sign in and enable sync if the user wants it. Do not save the password in the browser if Bitwarden is the source of truth. |
| Bitwarden | Sign in, enable unlock with PIN or biometrics if available, install the Chrome extension. |
| Discord | Sign in. Review notification and startup settings. |
| TradingView | Sign in. Pin the chart layout the user needs. |
| Visual Studio Code | Sign in with GitHub or Microsoft for Settings Sync, only if the user wants it. |
| Claude Code | Open a terminal, run `claude`, and sign in with the intended account. |

## 3. Configure Timeshift

1. Open Timeshift.
2. Choose RSYNC.
3. Select a backup disk with free space.
4. Enable a schedule. Daily with three to five snapshots is a sensible default.
5. Create a baseline snapshot labeled `formato baseline`.

Without this step the machine has no system rollback. The setup report lists it as a manual action.

## 4. Devices

- **Printer:** open Settings, Printers, Add Printer. Network printers appear through Avahi. `system-config-printer` is installed.
- **Scanner:** open Document Scanner. `sane-airscan` supports most network scanners.
- **Bluetooth:** open the Bluetooth manager, pair the device, and test audio or input.
- **External drives:** exFAT and NTFS are supported. Use GNOME Disks to format a new drive. Formatting erases data.
- **Displays:** Settings, Display. Set the primary display and scaling before arranging the dock.

## 5. Default applications

The profile sets Chrome as browser, Atril as PDF viewer, VLC as media player, Engrampa as archive manager, and LibreOffice for office documents. Change them in Settings, Default Applications, if the user prefers another app.

## 6. Keyboard and desktop

- `Super` opens the Whisker menu.
- `Ctrl+Alt+T` opens a terminal.
- `Print` opens the screenshot tool.
- The dock pins Chrome, Firefox, Files, VS Code, Terminal, Bitwarden, Discord, TradingView, LibreOffice Writer, VLC, and ArtCraft.
- Right-click the dock to manage pinned items. Right-click the panel to change its preferences.

## 7. Updates

Security updates are automatic. The user should leave the machine powered on and connected periodically so updates can run. A notification appears when a reboot is required.

Manual check:

```bash
sudo apt update && sudo apt full-upgrade
sudo snap refresh
flatpak update -y
```

## 8. Backups

Timeshift protects the system. It does not back up personal files on its own. For documents and photos, use an external drive and the Files application, or set up a cloud backup that the user already pays for. Do not invent a backup destination.

## 9. Support handoff

Give the user two commands:

```bash
cd ~/formato-linux
./bin/formato doctor
```

`doctor` prints the system state and log location. Ask for that output and the latest log. Do not ask a non-technical user to run diagnostic commands you have not tested.

## 10. Final security check

- `sudo ufw status` shows active.
- No SSH server is listening unless remote support was intentionally enabled.
- Bitwarden is the password source of truth.
- The user knows how to lock the screen and sign out.
- The disk encryption state is known. If root is not encrypted, record it as a future reinstall decision.
