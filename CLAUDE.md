# formato-linux project instructions

## Mission

`xubuntu-setup.html` at the repo root is the product: a self-contained, offline, copy-paste setup guide for a fresh Xubuntu 26.04 LTS desktop. Lit pastes each block into the target machine by hand. There is no installer to run. The old CLI installer and tooling were removed (recoverable from git history, commits before `538344d`); do not rebuild them unless Lit asks.

## Repository shape

- `xubuntu-setup.html`: the guide. The only artifact that matters day to day.
- The guide must not change the desktop wallpaper: the stock Xubuntu wallpaper stays as shipped.
- Pendrive delivery: the page is opened from a pendrive on a machine with nothing on it. `xubuntu-setup.html` must never depend on this repo being on the target machine (no block reads from `~/formato-linux`).
- `99-archive/research-notes.md`: the verified facts (package names, vendor URLs, xfconf and gsettings properties, WhiteSur pins). Read it before editing any command block.
- `99-archive/docs/theme/fonts/`: the Geist woff2 files the font base64 comes from. Keep them.
- `README.md`: one page. Explains how to open and follow the guide.

## Rules for xubuntu-setup.html

- Self-contained: inline CSS and JS, fonts embedded as base64 from `99-archive/docs/theme/fonts/`. Never add `href="http`, `src="http`, `@import`, or `url(http`. The font base64 blocks live in the `<style>` tag; the regeneration one-liner is in an HTML comment at the top of the file.
- Geist Sans and Geist Mono only. Light and dark via `prefers-color-scheme`. Print styles hide the Copy buttons. No em dashes. No emojis.
- Every command lives in a `.cmd` block with a Copy button. Blocks are independent and safe to re-run.
- Escape `&`, `<`, and `>` inside `<code>` as HTML entities. A wrong entity silently breaks a pasted command.
- One block per logical action. Long blocks are acceptable; never merge blocks that a user may want to run at different times.
- Order matters: preflight before installs, theme after apps, security last.

## Rules for commands

- Official channels only: vendor apt repos with deb822 `.sources` plus `/etc/apt/keyrings`, vendor `.deb`, Snap Store, Flatpak. No PPAs, no download aggregators, no `curl | bash`.
- Download to a file, then run or install it.
- Never use `apt-key`. Use `Signed-By`.
- Use `7zip`, not `p7zip-full` (removed in 26.04).
- Theme installs pin exact upstream commits (see research notes). Fallback is Greybird and Papirus.
- Never flash firmware, repartition, change encryption, force a reboot, or install an SSH server. Proprietary GPU drivers are reported (ubuntu-drivers devices), not installed.
- Anything optional and skippable gets `|| true` so a failure does not punish the next line.

## Verification before committing changes to the guide

1. `grep -nE 'href="http|src="http|@import|url\(http' xubuntu-setup.html` must return nothing.
2. No em dashes in any tracked file.
3. Open the page in a browser (Playwright on `file://`), click at least one Copy button, screenshot light, dark, and 360px wide. No horizontal overflow.
4. Spot-check a few `<code>` blocks' rendered text against the intended commands (heredocs and `&format=deb` are the usual escape failures).

## Workflow

- Commit and push after each verified change. Lit copies `xubuntu-setup.html` to a pendrive; remind about re-copying it when the guide changes.
- When adding an app: add a section with the official channel, verify the URL with curl first, and record the facts in `99-archive/research-notes.md`.
- Do not grow the root. Anything not needed to follow the guide does not belong in this repo; delete it (git history keeps it) or park it in `99-archive/`.
