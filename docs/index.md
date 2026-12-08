# Overview {#overview}

<p class="lede">formato-linux is a reusable blueprint for turning a fresh Linux installation into a finished workstation. Phase 1 is a complete Xubuntu 26.04 LTS desktop for a non-technical user.</p>

> **Status.** The automation is built, planned, and statically checked. A live run on a Xubuntu 26.04 host is the remaining acceptance test. The profile does not claim hardware validation it has not performed.

## What one command changes

| Layer | Result |
| --- | --- |
| Operating system | Updated packages, base tools, CPU microcode, firmware metadata |
| Applications | Chrome, VS Code, Discord, TradingView, Bitwarden, ArtCraft, Claude Code, office, media, fonts |
| Desktop | WhiteSur, Inter, Plank dock, left window controls, custom wallpaper |
| Security | UFW deny incoming, automatic security updates, journal cap |
| Recovery | Config backups per run, Timeshift installed, verification report |

## The check is part of the product

```bash
./bin/formato plan
./bin/formato apply
./bin/formato verify
```

`plan` changes nothing. `apply` is idempotent and backs up what it replaces. `verify` is the acceptance test: packages, commands, services, desktop settings, and manual actions.

## Who this is for

The target user does not read logs or manage packages. The machine must be complete on handoff: a browser, a password manager, communication, office files, media, printers, Bluetooth, updates, and a recovery path. The engineer keeps the repository as the source of truth.

## What Phase 1 deliberately avoids

- Wayland on XFCE 4.20, which is still experimental.
- Automatic firmware flashing, repartitioning, or reboots.
- An SSH server or remote-access agent installed by default.
- A login-manager or boot-theme rewrite that could lock the user out.
- PPAs, download aggregators, and unverified AppImages.

## Where to go next

- [The Xubuntu profile](#profile) lists every application and desktop decision.
- [Architecture](#architecture) explains the layers, step contract, and safety model.
- [Operations](#operations) is the runbook for install, update, and recovery.
- [Troubleshooting](#troubleshooting) is symptom-first support.
