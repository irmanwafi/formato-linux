#!/usr/bin/env bash
# Build one self-contained documentation page.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
THEME="$ROOT/docs/theme"
SITE="$ROOT/site"
TMP="$ROOT/site.tmp"
CHECK=0

if [ "${1:-}" = "--check" ]; then
  CHECK=1
elif [ "$#" -gt 0 ]; then
  printf 'Usage: %s [--check]\n' "$0" >&2
  exit 2
fi

if ! command -v pandoc >/dev/null 2>&1; then
  printf 'pandoc is required. Install it and re-run.\n' >&2
  exit 1
fi

for file in "$THEME/style.css" "$THEME/template.html" \
    "$THEME/fonts/geist-sans-variable.woff2" \
    "$THEME/fonts/geist-mono-variable.woff2" \
    "$ROOT/assets/wallpaper/formato-dark.svg"; do
  if [ ! -s "$file" ]; then
    printf 'Missing required build input: %s\n' "$file" >&2
    exit 1
  fi
done

if ! command -v python3 >/dev/null 2>&1; then
  printf 'python3 is required to inline fonts and CSS.\n' >&2
  exit 1
fi

rm -rf "$TMP"
mkdir -p "$TMP"

python3 -I "$ROOT/tools/inline-assets.py" "$THEME" "$TMP/head.html" "$ROOT"

first=1
: >"$TMP/combined.md"
for file in \
  "$ROOT/docs/index.md" \
  "$ROOT/docs/xubuntu-26.04.md" \
  "$ROOT/docs/architecture.md" \
  "$ROOT/docs/operations.md" \
  "$ROOT/docs/after-install.md" \
  "$ROOT/docs/troubleshooting.md" \
  "$ROOT/docs/decisions-overview.md"; do
  {
    if [ "$first" -eq 0 ]; then
      printf '\n\n<div class="section-rule"></div>\n\n'
    fi
    cat "$file"
    printf '\n\n'
  } >>"$TMP/combined.md"
  first=0
done

for file in "$ROOT"/docs/decisions/*.md; do
  [ -e "$file" ] || continue
  {
    printf '\n\n<div class="adr-separator"></div>\n\n'
    cat "$file"
    printf '\n\n'
  } >>"$TMP/combined.md"
done

pandoc "$TMP/combined.md" \
  --from markdown+smart \
  --to html5 \
  --standalone \
  --template "$THEME/template.html" \
  --include-in-header "$TMP/head.html" \
  --toc \
  --toc-depth=1 \
  --metadata title="formato-linux" \
  --metadata pagetitle="formato-linux | Linux workstation blueprint" \
  --output "$TMP/index.html"

python3 -I "$ROOT/tools/strip-external-links.py" "$TMP/index.html"

if grep -Fq '@import' "$TMP/index.html"; then
  printf 'Build failed: external @import found.\n' >&2
  exit 1
fi
if grep -Eq 'src="https?://' "$TMP/index.html"; then
  printf 'Build failed: external script or image source found.\n' >&2
  exit 1
fi
if grep -Eq 'url\("?https?://' "$TMP/index.html"; then
  printf 'Build failed: external CSS resource found.\n' >&2
  exit 1
fi
if ! grep -Fq 'data:font/woff2;base64,' "$TMP/index.html"; then
  printf 'Build failed: fonts are not embedded.\n' >&2
  exit 1
fi

if [ "$CHECK" -eq 1 ]; then
  if [ -f "$SITE/index.html" ] && cmp -s "$TMP/index.html" "$SITE/index.html"; then
    printf 'site/index.html is up to date.\n'
    rm -rf "$TMP"
    exit 0
  fi
  printf 'site/index.html is stale. Run: make site\n' >&2
  rm -rf "$TMP"
  exit 1
fi

rm -rf "$SITE"
mkdir -p "$SITE"
mv "$TMP/index.html" "$SITE/index.html"
rm -rf "$TMP"

printf 'Built site/index.html (%s).\n' "$(du -h "$SITE/index.html" | awk '{print $1}')"
