# Architecture {#architecture}

## Goals

- One command applies a complete desktop profile to a fresh machine.
- The same mechanics support other distributions, versions, and server roles later.
- Every change is inspectable before it runs, reversible after it runs, and verifiable when it finishes.
- A non-technical user can follow the output without reading Bash.

## Non-goals

- Replacing a configuration management system for fleets of machines.
- Supporting every distribution in Phase 1.
- Managing user accounts, company policy, VPN credentials, or cloud storage.
- Automatic firmware flashing or repartitioning.

## Layers

```
bin/formato
  argument parsing, profile selection, confirmation, step runner

lib/
  core.sh       logging, dry-run, backups, soft failures, prompts
  state.sh      run directories, logs, verification reports
  system.sh     OS, hardware, session, network, security-state detection
  apt.sh        apt, signed repositories, snaps, Flatpak, deb downloads
  apps.sh       vendor application installers
  desktop.sh    XFCE, GTK, Plank, MIME defaults
  verify.sh     PASS/WARN/FAIL helpers

profiles/xubuntu-26.04-desktop/
  profile.sh    metadata, OS gate, resource minimums
  packages/     one package list per concern
  steps/        numbered plan/apply units
  verify.sh     acceptance checks

assets/         wallpapers and visual assets
docs/           architecture, decisions, operations, troubleshooting
site/           generated HTML documentation
```

The shared layer knows mechanics, not vendor decisions. The profile knows the distribution, package names, repositories, and acceptable fallbacks. A future `ubuntu-server-26.04` profile can reuse `lib/system.sh` and `lib/apt.sh` without carrying XFCE code.

## Execution flow

```
formato apply
  resolve profile (explicit or OS match)
  assert target OS, version, architecture
  refuse root, require normal user
  create run directory and log
  show summary, ask once
  sudo -v, keep sudo alive
  for each selected step:
    source step in a subshell
    run step_apply under set -e
    abort on failure
  print failures, manual actions, reboot state
  run verification
```

`plan` runs the same step list through `step_plan` with dry-run enabled and no sudo. It is safe on macOS and is the primary review artifact.

## Step contract

Every `steps/NN-name.sh` defines:

| Function | Responsibility |
| --- | --- |
| `step_title` | One short title for the runner |
| `step_plan` | Human-readable actions, no changes |
| `step_apply` | Idempotent changes through helpers |

Rules:

- Steps run in a subshell. They inherit functions, variables, and the log. They do not leak variables.
- Steps use helpers for every mutation. Raw `sudo` belongs in `lib/`, not in a step.
- A step can call `soft` for an optional component. `soft` records the failure and returns success so the rest of the profile continues.
- A step that fails hard aborts the run. That is reserved for the operating system, package manager, and session foundations.
- Step filenames are ordered by prefix. `--only 31` and `--skip 20` match prefixes.

## Idempotency and dry-run

Every helper checks `FORMATO_DRY_RUN` before writing, installing, or restarting:

- `write_file_if_changed` compares content, backs up the old file, writes only when different.
- `apt_install` skips packages that are already installed.
- `ensure_deb822` and `ensure_keyring` compare before writing.
- `snap_install` and `flatpak_install` check installed state.
- `systemctl_enable_now` is naturally idempotent.

Re-running `apply` converges. It does not duplicate repositories, launchers, or configuration blocks.

## State and logs

Each run gets `~/.local/state/formato/runs/<YYYYMMDD-HHMMSS>/` containing:

- `backups/files/...` with the original absolute path preserved
- `failures.tsv` for soft failures
- `actions.tsv` for manual follow-up

Logs live in `~/.local/state/formato/logs/` with a `latest.log` symlink. Verification reports live in `~/.local/state/formato/reports/`.

## Package lists as single source

`profiles/.../packages/*.txt` feed both installation and verification. A package cannot be installed in one place and checked in another with a different name. Optional lists are filtered against the archive so a renamed package does not abort the run.

## Verification

`verify.sh` defines `verify_all` and uses `check_pass`, `check_warn`, and `check_fail`.

- A missing required package or command fails.
- A missing optional package is not checked.
- A setting that cannot be inspected without a session is a warning, not a failure.
- `--strict` treats warnings as failures for release gates.

Verification is the acceptance test. A profile is not done because the script exited zero; it is done when verification passes on the target.

## Security model

- The profile gate prevents accidental changes on the wrong OS.
- The script refuses to run as root and keeps sudo scoped to package and system operations.
- Third-party repositories use dedicated keyrings and `Signed-By`, never `apt-key`.
- Downloads go to a temporary file first. The Claude Code installer is downloaded, sanity-checked, then executed.
- UFW denies inbound traffic. An active SSH server gets an explicit allow before the firewall is enabled.
- No SSH server, remote agent, or credential is installed by default.
- No automatic firmware flash, reboot, repartition, or encryption change.

## Extending

To add a distribution:

1. Create `profiles/<id>/profile.sh` with the OS ID, version, architecture, and minimums.
2. Copy only the steps that make sense. Server profiles skip desktop and theme steps.
3. Replace package lists and verification checks with real names from that distribution.
4. Run `plan`, then apply in a disposable VM before a physical machine.
5. Add an ADR that records the repository and driver decisions.

Do not make the shared layer distribution-aware. If a helper needs a branch for a new package manager, add a new helper instead.
