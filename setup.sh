#!/usr/bin/env bash
# Friendly entry point for the target user.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cat <<'EOF'
formato-linux

This will turn this Xubuntu 26.04 installation into a complete desktop:
applications, drivers, appearance, security, and recovery.

It asks for your password once and takes roughly 20 to 40 minutes.
It backs up every configuration file it replaces.

Nothing is installed until you confirm.

EOF

exec "$ROOT/bin/formato" apply "$@"
