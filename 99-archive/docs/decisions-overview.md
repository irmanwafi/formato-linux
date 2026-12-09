# Decisions {#decisions}

Architecture decisions are recorded here with context, the decision, and the consequences. They are written for the engineer who inherits this repository, not for the target user.

The most consequential choices:

- Shell profiles instead of a configuration management framework.
- X11 and XFCE 4.20, not experimental Wayland.
- Vendor repositories, snaps, and Flatpak instead of download aggregators.
- A reversible visual layer that does not touch the login path.
- Verification as a separate acceptance test.

Each record states what would make the decision wrong.
