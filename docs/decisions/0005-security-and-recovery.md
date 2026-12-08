# ADR 0005: Security and recovery

- Date: 2026-12-08
- Status: accepted

## Context

A non-technical user will not maintain firewall rules, package updates, or backups. The machine still needs a defensible baseline without breaking remote support or locking the user out.

## Decision

Security baseline:

- UFW enabled with default deny incoming and allow outgoing.
- Automatic security updates through unattended-upgrades.
- Journal capped at 500 MB.
- SSD TRIM enabled when an SSD is present.
- No SSH server, remote desktop, or remote agent installed by default.
- If an SSH server is already active, allow OpenSSH before enabling the firewall and record the exposure.
- No automatic firmware flashing or proprietary GPU driver installation. Report both and leave the decision to the owner.
- No automatic reboot.

Recovery baseline:

- Every replaced configuration file is backed up per run.
- Timeshift is installed. The backup destination and schedule are a user decision because a wrong destination can fill the disk.
- The documentation includes panel, dock, theme, package, and boot recovery procedures.
- Verification reports the effective state, not the intended state.

## Consequences

- Inbound network services are blocked by default.
- Security updates require the machine to be powered on. A desktop that is off cannot update.
- The user must complete the Timeshift setup. The final report lists it as a manual action.
- A root filesystem without encryption is reported but not changed. Encryption is a fresh-install decision.
- Remote support requires an explicit, separate decision to install and expose SSH.

## References

- Ubuntu UFW documentation: https://help.ubuntu.com/community/UFW
- Ubuntu automatic updates: https://documentation.ubuntu.com/server/how-to/software/automatic-updates/
- Timeshift: https://github.com/linuxmint/timeshift
- Ubuntu 26.04 release notes: https://documentation.ubuntu.com/release-notes/26.04/
