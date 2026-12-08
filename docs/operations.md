# Operations {#operations}

## First run on a fresh Xubuntu desktop

Open a terminal in the desktop session. Do not run over SSH for the first run unless you accept that the appearance step will be deferred.

```bash
git clone https://github.com/irmanwafi/formato-linux.git ~/formato-linux
cd ~/formato-linux
./bin/formato plan
./bin/formato apply
```

The script asks for confirmation and then for the sudo password. It keeps sudo alive for the run and releases it at the end.

If the machine lost its session or the desktop step was skipped, finish it after login:

```bash
cd ~/formato-linux
./bin/formato apply --only 40 --yes
```

## Re-running safely

`apply` is idempotent. It skips installed packages, compares repository and configuration files, and preserves the previous version before replacing anything.

```bash
cd ~/formato-linux
git pull --ff-only
./bin/formato plan
./bin/formato apply --yes
./bin/formato verify
```

Plan before every re-run. If the plan shows an unexpected package removal or a new repository, stop and inspect.

## Daily updates

Security updates are automatic. The user does not need to run apt.

Manual update when needed:

```bash
sudo apt update
sudo apt full-upgrade
sudo snap refresh
flatpak update -y
claude update
```

Reboot when `/var/run/reboot-required` exists. `formato doctor` and `formato verify` report it.

## Verification and support

```bash
./bin/formato verify
./bin/formato doctor
./bin/formato logs
```

`verify` returns non-zero when a required component is missing. `doctor` is read-only and is the first command to request from a user who reports a problem.

Logs:

- Latest: `~/.local/state/formato/logs/latest.log`
- Per run: `~/.local/state/formato/logs/formato-<timestamp>.log`
- Backups: `~/.local/state/formato/runs/<timestamp>/backups/files/...`
- Verification reports: `~/.local/state/formato/reports/`

## Change the desktop layer

The appearance lives in `lib/desktop.sh` and step `40-desktop.sh`.

- Theme names, font sizes, and dock pins are constants in `lib/desktop.sh`.
- The wallpaper is `assets/wallpaper/formato-dark.svg`, installed to `~/.local/share/backgrounds/formato/`.
- The panel is not rewritten. The step changes panel size and background style only.
- To reset the desktop after an experiment, use the recovery commands in [Troubleshooting](troubleshooting.md).

Apply only the desktop step:

```bash
./bin/formato apply --only 40 --yes
```

## Add an application

1. Add apt packages to `profiles/xubuntu-26.04-desktop/packages/apps-required.txt` or `apps-optional.txt`.
2. For a vendor application, add an installer to `lib/apps.sh` and call it from `31-apps-thirdparty.sh`.
3. Add the check to `profiles/xubuntu-26.04-desktop/verify.sh`.
4. Run `./bin/formato plan --only 31` and inspect the output.
5. Run `make check`.
6. Apply and verify on the target.

Do not add a PPA or a download aggregator. Use a vendor repository, a vendor package, the Snap Store, or Flatpak.

## Add a distribution profile

1. Create `profiles/<id>/profile.sh`.
2. Copy only the steps that apply. A server profile does not need `40-desktop.sh`.
3. Replace package lists with names verified against that distribution.
4. Write `verify.sh` with real checks.
5. Run `plan` and a disposable virtual machine before any physical host.
6. Record the decision in `docs/decisions/`.

The shared `lib/` must stay distribution-neutral.

## Timeshift

Timeshift is installed but not configured. The destination is a user decision.

1. Open Timeshift from the application menu.
2. Choose RSYNC mode.
3. Select a disk or partition with enough free space. Do not select the root partition if the disk is nearly full.
4. Enable daily or weekly snapshots and keep three to five.
5. Create the first snapshot manually and label it `formato baseline`.

A snapshot on the same disk protects against a bad update or configuration change. It does not protect against disk failure. Use an external drive for the latter.

## Restore a snapshot

If the system boots:

```bash
sudo timeshift --restore
```

If the system does not boot, boot a Xubuntu live USB, install Timeshift in the live session, mount the snapshot disk, and restore. The target root partition is selected in the wizard. This is destructive to changes made after the snapshot. Read the wizard carefully.

## Maintenance calendar

| Frequency | Action |
| --- | --- |
| Automatic | Security updates, snap refresh, Flatpak weekly timer |
| Monthly | Run `formato verify`, check free space, install pending snap and Flatpak updates |
| Quarterly | Review Timeshift snapshots, test a restore on a spare disk, check firmware updates |
| Yearly | Review accounts, browser extensions, startup applications, and disk health |

## Uninstall or roll back

There is no single uninstall command. The machine is a set of packages, repositories, and user configuration.

- Desktop: reapply a stock XFCE theme or reset the panel and Plank as described in Troubleshooting.
- A package: `sudo apt remove <package>`.
- A repository: remove its file under `/etc/apt/sources.list.d/` and its key under `/etc/apt/keyrings/`.
- A snap: `sudo snap remove <name>`.
- A Flatpak: `flatpak uninstall --user <app-id>`.
- System-wide rollback: Timeshift.

Never remove a package or repository during a support call without recording what changed.
