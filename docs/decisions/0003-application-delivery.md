# ADR 0003: Application delivery

- Date: 2026-12-08
- Status: accepted

## Context

The requested applications use four different delivery models. Mixing download aggregators, random PPAs, and unverified AppImages would create an unmaintainable and unsafe machine. Ubuntu 26.04 uses APT 3.1, where `apt-key` is removed and repository keys must be scoped to a keyring.

## Decision

Use the vendor's official channel for each application:

| Application | Channel | Update path |
| --- | --- | --- |
| Google Chrome | Google signed apt repository | APT |
| Visual Studio Code | Microsoft signed apt repository | APT |
| Discord | Official vendor `.deb` | Discord self-updater |
| TradingView | Official Snap Store snap | Snap |
| Bitwarden | Official Snap Store snap | Snap |
| ArtCraft | Official OCI Flatpak remote | Flatpak timer |
| Claude Code | Official native installer | Claude Code updater |
| VLC, Atril, Engrampa, LibreOffice, fonts | Ubuntu archive | APT and unattended upgrades |

Repository rules:

- Keys go to `/etc/apt/keyrings/<name>.asc`.
- Sources use deb822 `.sources` files with `Signed-By`.
- `apt-key` is never used.
- Downloads go to a temporary directory and are validated with `gpg` or `dpkg-deb` before use.
- The Claude Code install script is downloaded to a file, checked for a shebang, then executed. It is never piped from `curl` into a shell.

## Consequences

- Chrome and VS Code receive security updates through APT.
- Discord updates itself and is not visible to APT.
- TradingView and Bitwarden update through snapd.
- ArtCraft updates weekly through a user systemd timer.
- Bitwarden browser integration may be limited by snap confinement. The password manager itself remains fully functional.
- Vendor repositories can change paths. Each third-party install is a soft failure, so one broken vendor does not abort the operating system setup. Verification reports it.

## References

- Chrome Linux install: https://support.google.com/chrome/a/answer/9025903
- VS Code Linux install: https://code.visualstudio.com/docs/setup/linux
- Ubuntu APT secure repository guidance: https://manpages.ubuntu.com/manpages/resolute/man5/apt-secure.5.html
- Bitwarden on Snapcraft: https://snapcraft.io/bitwarden
- TradingView on Snapcraft: https://snapcraft.io/tradingview
- ArtCraft Linux packages: https://getartcraft.com/linux
