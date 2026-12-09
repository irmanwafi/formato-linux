# ADR 0006: Verification strategy

- Date: 2026-12-08
- Status: accepted

## Context

A setup script that exits zero can still leave a machine without a browser, a dock, or a firewall. The target user cannot inspect package state. The repository needs an acceptance test that is separate from the installer.

## Decision

`bin/formato verify` is the acceptance test. It checks:

- OS identity and version.
- Required apt packages from the same lists used to install.
- Commands, snaps, Flatpak applications, and Claude Code.
- XFCE theme, icon theme, font, window controls, wallpaper, Plank config, and MIME defaults.
- UFW state, unattended upgrades, failed services, and reboot state.
- Manual actions such as Timeshift configuration.

Results are PASS, WARN, or FAIL. Missing required components fail. Optional or uninspectable state warns. `--strict` turns warnings into failures for release gates.

`apply` runs the same verification at the end and prints the report. It does not hide a failed check behind a successful exit code.

## Consequences

- Verification must be updated with every new required component.
- Verification runs without a full root shell. Checks that need root use `sudo -n` and warn when unavailable.
- Desktop checks warn when run outside a graphical session instead of failing.
- The live target run remains necessary. Verification is strong evidence, not proof that hardware-specific features work.
