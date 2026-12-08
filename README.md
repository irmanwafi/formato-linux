# formato-linux

Blueprint for one fresh **Xubuntu 26.04 LTS** laptop. It installs applications, desktop appearance, security, and recovery.

Run it on the Xubuntu laptop, not on the Mac.

## The only commands you need

On the Xubuntu laptop, open a terminal inside the desktop session:

```bash
git clone https://github.com/irmanwafi/formato-linux.git ~/formato-linux
cd ~/formato-linux
./bin/formato plan
./bin/formato apply
./bin/formato verify
```

If the repository is already on the laptop:

```bash
cd ~/formato-linux
git pull --ff-only
./bin/formato plan
./bin/formato apply
./bin/formato verify
```

`./setup.sh` does the same as `apply`, with a short explanation first.

## What those three commands do

| Command | What happens |
| --- | --- |
| `./bin/formato plan` | Prints every step and package. Changes nothing. Safe to run first. |
| `./bin/formato apply` | Asks for confirmation, asks for your sudo password, then installs. Takes about 20 to 40 minutes. |
| `./bin/formato verify` | Prints PASS, WARN, or FAIL for every required piece. This is the acceptance check. |

Stop after `plan` if the list looks wrong.

## Where the code is

| Path | What it is |
| --- | --- |
| `bin/formato` | The entry point. You run this. |
| `profiles/xubuntu-26.04-desktop/steps/` | The actual installation commands, numbered `00` to `60`. Read these to change behavior. |
| `profiles/xubuntu-26.04-desktop/packages/` | Package lists used by install and verify. |
| `profiles/xubuntu-26.04-desktop/verify.sh` | The acceptance checks. |
| `lib/` | Shared helper functions. You do not run these directly. |
| `docs/` | Longer notes: architecture, decisions, operations, troubleshooting. |
| `site/index.html` | The same documentation as one offline HTML page. |
| `tests/run.sh` | The repository's own checks. |

You do not need to read `lib/` or `docs/` to use the blueprint. Start with `plan`, then read the numbered step files if you want to know exactly what will run.

## What it installs

| Area | Contents |
| --- | --- |
| System | Package updates, base tools, CPU microcode, firmware metadata, open video acceleration |
| Browser | Google Chrome from Google's signed apt repository. Firefox stays. |
| Development | Visual Studio Code from Microsoft's signed apt repository. Claude Code native CLI. |
| Apps | Discord, TradingView, Bitwarden, ArtCraft |
| Documents | LibreOffice, Atril, Engrampa, PDF Arranger, document fonts |
| Media | VLC, codecs, GStreamer plugins, archive tools, exFAT and NTFS support |
| Desktop | WhiteSur theme, Inter font, Plank dock, window buttons on the left, custom wallpaper |
| Security | UFW deny incoming, automatic security updates, journal cap, SSD TRIM |
| Recovery | Timeshift installed. You choose the backup disk and schedule. |

Proprietary GPU drivers are reported, not installed automatically. Use Software & Updates > Additional Drivers.

No firmware is flashed. No SSH server is installed. No credentials are stored.

## Requirements

- Xubuntu 26.04 LTS, amd64, standard XFCE desktop.
- Normal user with sudo. Do not run the whole script as root.
- Internet access to Ubuntu, Google, Microsoft, Snap Store, Flathub, and the ArtCraft remote.
- At least 15 GB free on `/` and 4 GB RAM. 8 GB is recommended.
- Run inside the graphical session. Over SSH, the appearance step is deferred and tells you how to finish it.

## What is safe

- `plan` and `apply --dry-run` change nothing.
- `apply` refuses to run unless the machine is Xubuntu 26.04 amd64.
- Every replaced configuration file is backed up under `~/.local/state/formato/runs/<run-id>/backups/`.
- Each run writes a log under `~/.local/state/formato/logs/`.
- A failed core step stops the run. A failed optional app is reported and the run continues.
- No disk formatting, repartitioning, firmware flashing, or forced reboot.

## If it stops

1. Read the `FAIL` line and the log path printed at the end.
2. Run `./bin/formato doctor` for a read-only summary.
3. Re-run only the failed step, for example:

```bash
./bin/formato apply --only 40 --yes
```

4. Run `./bin/formato verify` again.

Common fixes are in `docs/troubleshooting.md`.

## Status

- Built and checked on the development Mac: 47 repository tests, ShellCheck, dry-run planning, and a self-contained documentation page.
- Not yet run on a Xubuntu laptop. No target was reachable.
- The acceptance step is:

```bash
./bin/formato verify
```

on the laptop itself.
