# ADR 0004: Desktop experience

- Date: 2026-12-08
- Status: accepted

## Context

The target user expects a modern, polished computer comparable to a professionally configured Windows or macOS machine. Xubuntu's default XFCE layout is functional but visually dated. A macOS-inspired look improves familiarity without changing the underlying applications.

The desktop must remain recoverable. Login manager changes, GRUB themes, and panel layout rewrites carry a high risk of leaving a non-technical user with a broken session.

## Decision

Apply a reversible visual layer:

- WhiteSur GTK theme, icons, and cursors, pinned to upstream commits, installed for the user.
- Inter for the interface and JetBrains Mono for monospace, both from the Ubuntu archive.
- Window controls on the left, centered titles, compositing enabled.
- A Plank dock at the bottom with pinned everyday applications.
- A custom purple wallpaper derived from Lit's design system.
- Keep Xubuntu's panel layout. Change panel size and background style, do not delete panels.
- Do not change LightDM, GRUB, Plymouth, or the session type.
- Fall back to Greybird and Papirus if WhiteSur cannot be built.

MIME defaults make Chrome the browser, Atril the PDF viewer, VLC the media player, Engrampa the archive manager, and LibreOffice the office suite.

## Consequences

- The desktop looks substantially different without touching the login path.
- WhiteSur is third-party and can lag GTK releases. The fallback is automatic and visible in verification.
- Plank adds a second surface next to XFCE's panel. The profile does not remove the panel, so the dock is additive and easy to disable.
- Existing open applications pick up the theme after logout or restart.
- GNOME/libadwaita applications follow the dark preference but may not match WhiteSur exactly.

## References

- WhiteSur GTK theme: https://github.com/vinceliuice/WhiteSur-gtk-theme
- WhiteSur icon theme: https://github.com/vinceliuice/WhiteSur-icon-theme
- XFCE settings documentation: https://docs.xfce.org/xfce/xfconf/xfconf-query
- Plank: https://launchpad.net/plank
