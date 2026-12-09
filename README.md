# formato-linux

Copy-paste setup for **Xubuntu 26.04 LTS**. One HTML page. Every command block has a Copy button. No installer, no scripts to run.

## Start

On the Xubuntu laptop:

```bash
git clone https://github.com/irmanwafi/formato-linux.git ~/formato-linux
cd ~/formato-linux
xdg-open setup.html
```

(Or open `setup.html` by double-clicking it in Thunar.)

Then follow the page top to bottom: copy a block, paste it into the terminal with Ctrl+Shift+V, wait, take the next block. That is the whole method. The page works offline and can be kept on the machine.

## What the page installs

System update, base tools, firmware and driver reporting, codecs, VLC, LibreOffice (fallback), Atril, Engrampa, fonts, Chrome and Brave (Chrome stays the default browser), VS Code, Discord, TradingView, Bitwarden, the ArtCraft office apps PdfCraft, WordCraft, DeckCraft, and GridCraft, set as the default apps for PDF, Word, PowerPoint, Excel, and CSV files, Claude Code, JetBrainsMono Nerd Font for the terminal, the WhiteSur macOS-style theme, the Plank dock, wallpaper, UFW firewall, automatic security updates, SSD TRIM, and Timeshift.

Nothing runs by itself. Nothing auto-opens apps. You choose when to paste each block.

## Repository map

| Path | What it is |
| --- | --- |
| `setup.html` | The guide. This is the product. |
| `assets/wallpaper/formato-dark.svg` | The wallpaper, copied into place by one block. |
| `99-archive/` | The old CLI installer, tests, deep docs, and the site builder. Read-only reference. |
| `99-archive/research-notes.md` | The distilled, verified facts behind every command in the guide. |
| `README.md`, `CLAUDE.md` | This page and the maintenance rules. |

## Requirements

- Xubuntu 26.04 LTS (26.04 or 26.04.1), amd64, standard XFCE desktop.
- A normal user with sudo. Terminal runs inside the desktop session.
- Internet to Ubuntu, Google, Microsoft, Brave, Snap Store, Flathub, GitHub, and getartcraft.com.
- At least 15 GB free on / and 4 GB RAM. 8 GB recommended.
- About 30 to 45 minutes.

## If a block fails

Read the last error lines, fix the cause, and paste that block again. Every block is safe to re-run. The verified facts and vendor URLs are in `99-archive/research-notes.md` if something needs checking.

## Status

The guide was checked against the Xubuntu 26.04 release notes, the Ubuntu 26.04 package archive, and each vendor's official documentation. It has not yet been run end to end on the laptop; section 16 (final check) is the acceptance test.

## Deleted or broken something?

The stock Xubuntu look is recoverable: set themes back with Settings, Appearance, and remove the dock by deleting `~/.config/autostart/plank.desktop` and right-clicking the dock to quit it. System-wide rollback is Timeshift.
