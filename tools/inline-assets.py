#!/usr/bin/env python3
"""Inline the site CSS, fonts, and wallpaper into one HTML header block."""

from __future__ import annotations

import base64
import sys
from pathlib import Path


def data_uri(path: Path, mime: str) -> str:
    encoded = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"data:{mime};base64,{encoded}"


def main() -> int:
    if len(sys.argv) != 4:
        print("usage: inline-assets.py THEME_DIR OUTPUT ROOT_DIR", file=sys.stderr)
        return 2

    theme = Path(sys.argv[1])
    output = Path(sys.argv[2])
    root = Path(sys.argv[3])

    css = (theme / "style.css").read_text(encoding="utf-8")
    replacements = {
        'url("fonts/geist-sans-variable.woff2")': (
            'url("'
            + data_uri(theme / "fonts" / "geist-sans-variable.woff2", "font/woff2")
            + '")'
        ),
        'url("fonts/geist-mono-variable.woff2")': (
            'url("'
            + data_uri(theme / "fonts" / "geist-mono-variable.woff2", "font/woff2")
            + '")'
        ),
        'url("wallpaper/formato-dark.svg")': (
            'url("'
            + data_uri(root / "assets" / "wallpaper" / "formato-dark.svg", "image/svg+xml")
            + '")'
        ),
    }

    for old, new in replacements.items():
        if old not in css:
            print(f"missing CSS asset reference: {old}", file=sys.stderr)
            return 1
        css = css.replace(old, new)

    output.write_text(f"<style>\n{css}\n</style>\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
