#!/usr/bin/env python3
"""Turn external hyperlinks into plain references in the generated HTML.

The documentation site is self-contained. External citations stay readable and
copyable, but the page makes no outbound request and contains no external href.
"""

from __future__ import annotations

import html
import re
import sys
from pathlib import Path

LINK = re.compile(r'<a href="(https?://[^"]+)"[^>]*>(.*?)</a>', re.DOTALL)


def replace(match: re.Match[str]) -> str:
    url = html.escape(html.unescape(match.group(1)))
    text = match.group(2).strip()
    plain = re.sub(r"<[^>]+>", "", text).strip()
    if plain == html.unescape(match.group(1)):
        return f'<span class="external-ref">{url}</span>'
    return f'{text} <span class="external-ref">{url}</span>'


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: strip-external-links.py FILE", file=sys.stderr)
        return 2
    path = Path(sys.argv[1])
    source = path.read_text(encoding="utf-8")
    path.write_text(LINK.sub(replace, source), encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
