# formato-linux

Copy-paste setup for Xubuntu 26.04 LTS. One HTML file, every command block has a Copy button, no installer.

## Start

1. Copy `xubuntu-setup.html` to a pendrive.
2. Plug it into the fresh Xubuntu machine and double-click the file.
3. Top to bottom: Copy a block, paste into the terminal with Ctrl+Shift+V, wait, take the next block.

That is the whole method. The page works offline and does not touch your wallpaper.

## What it installs

Updates, codecs, and everyday apps (VLC, LibreOffice, Atril, Engrampa). Chrome and Brave, VS Code, Discord, TradingView, Bitwarden. The ArtCraft office apps (PdfCraft, WordCraft, DeckCraft, GridCraft) as the defaults for PDF, Word, PowerPoint, Excel, and CSV files. Claude Code. A macOS-style dark theme with a bottom dock. JetBrainsMono Nerd Font in the terminal. Firewall, automatic security updates, SSD TRIM, Timeshift.

Section 18 is one block that updates everything, any day later.

## If something fails

Read the last error lines, fix the cause, paste the block again. Every block is safe to re-run. The stock look comes back under Settings, Appearance; the system rolls back with Timeshift.

The verified facts behind every command live in `99-archive/research-notes.md`.

## Status

Checked against vendor docs and the Ubuntu 26.04 archive. Not yet run end to end on the machine: section 16 (final check) is the acceptance test. The old CLI tooling was removed and survives only in git history.
