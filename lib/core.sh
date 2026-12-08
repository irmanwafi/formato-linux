#!/usr/bin/env bash
# Core primitives shared by the CLI and every profile step.
# Compatible with bash 3.2 so plans and tests run on Lit's Mac.

if [ -z "${FORMATO_ROOT:-}" ]; then
  _formato_lib_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  FORMATO_ROOT="$(cd "$_formato_lib_dir/.." && pwd)"
  unset _formato_lib_dir
fi
export FORMATO_ROOT

FORMATO_VERSION="0.1.0"

_color_reset=''
_color_red=''
_color_green=''
_color_yellow=''
_color_bold=''
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != "dumb" ]; then
  _color_reset=$'\033[0m'
  _color_red=$'\033[31m'
  _color_green=$'\033[32m'
  _color_yellow=$'\033[33m'
  _color_bold=$'\033[1m'
fi

formato_timestamp() {
  date '+%Y-%m-%d %H:%M:%S'
}

log_line() {
  if [ -n "${FORMATO_LOG:-}" ]; then
    printf '%s %s\n' "$(formato_timestamp)" "$*" >>"$FORMATO_LOG" 2>/dev/null || true
  fi
}

say() {
  printf '%s\n' "$*"
  log_line "$*"
}

detail() {
  if [ "${FORMATO_VERBOSE:-0}" = 1 ]; then
    printf '  %s\n' "$*"
  fi
  log_line "  $*"
}

ok() {
  printf '%s%s%s %s\n' "$_color_green" "OK" "$_color_reset" "$*"
  log_line "OK $*"
}

warn() {
  printf '%s%s%s %s\n' "$_color_yellow" "WARN" "$_color_reset" "$*" >&2
  log_line "WARN $*"
}

error() {
  printf '%s%s%s %s\n' "$_color_red" "FAIL" "$_color_reset" "$*" >&2
  log_line "FAIL $*"
}

die() {
  error "$*"
  exit 1
}

section() {
  printf '\n%s== %s ==%s\n' "$_color_bold" "$*" "$_color_reset"
  printf '%s\n' "------------------------------------------------------------"
  log_line "== $* =="
}

have() {
  command -v "$1" >/dev/null 2>&1
}

require_cmd() {
  have "$1" || die "Required command not found: $1"
}

is_root() {
  [ "$(id -u)" -eq 0 ]
}

is_dry_run() {
  [ "${FORMATO_DRY_RUN:-0}" = 1 ]
}

is_yes() {
  [ "${FORMATO_YES:-0}" = 1 ]
}

run() {
  if is_dry_run; then
    detail "[dry-run] $*"
    return 0
  fi
  "$@"
}

run_logged() {
  local description="$1"
  shift
  if is_dry_run; then
    detail "[dry-run] $description"
    return 0
  fi
  detail "$description"
  if ! "$@" >>"$FORMATO_LOG" 2>&1; then
    error "$description failed"
    if [ -n "${FORMATO_LOG:-}" ] && [ -f "$FORMATO_LOG" ]; then
      printf '%s\n' "--- last 30 log lines ---" >&2
      tail -n 30 "$FORMATO_LOG" >&2 || true
      printf '%s\n' "-------------------------" >&2
    fi
    return 1
  fi
}

confirm() {
  local prompt="${1:-Continue?}"
  local answer
  if is_yes; then
    return 0
  fi
  if [ ! -t 0 ]; then
    die "No terminal available for confirmation. Re-run with --yes."
  fi
  printf '%s [y/N] ' "$prompt"
  IFS= read -r answer || answer=""
  case "$answer" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

trim() {
  printf '%s' "$*" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

to_lower() {
  printf '%s' "$*" | tr '[:upper:]' '[:lower:]'
}

read_list() {
  local file="$1"
  [ -r "$file" ] || return 0
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$file" |
    grep -v '^$' || true
}

ensure_dir() {
  local dir="$1"
  if [ -d "$dir" ]; then
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] mkdir -p $dir"
    return 0
  fi
  mkdir -p "$dir"
}

# Write a file only when its content differs. Backs up the previous version.
# Usage: write_file_if_changed PATH MODE CONTENT
write_file_if_changed() {
  local path="$1"
  local mode="$2"
  local content="$3"
  local tmp
  tmp="$(mktemp "${TMPDIR:-/tmp}/formato.XXXXXX")" || return 1
  printf '%s\n' "$content" >"$tmp"

  if [ -f "$path" ] && cmp -s "$tmp" "$path" 2>/dev/null; then
    rm -f "$tmp"
    detail "unchanged: $path"
    return 0
  fi

  if is_dry_run; then
    detail "[dry-run] write $path"
    rm -f "$tmp"
    return 0
  fi

  if ! backup_path "$path"; then
    error "Refusing to overwrite $path without a backup."
    rm -f "$tmp"
    return 1
  fi

  case "$path" in
    "$HOME"/*)
      if ! mkdir -p "$(dirname "$path")"; then
        rm -f "$tmp"
        return 1
      fi
      if ! cp "$tmp" "$path"; then
        rm -f "$tmp"
        return 1
      fi
      if ! chmod "$mode" "$path"; then
        rm -f "$tmp"
        return 1
      fi
      ;;
    *)
      if ! sudo mkdir -p "$(dirname "$path")"; then
        rm -f "$tmp"
        return 1
      fi
      if ! sudo cp "$tmp" "$path"; then
        rm -f "$tmp"
        return 1
      fi
      if ! sudo chmod "$mode" "$path" || ! sudo chown root:root "$path"; then
        rm -f "$tmp"
        return 1
      fi
      ;;
  esac

  rm -f "$tmp"
  detail "wrote: $path"
}

# Append a block to a user file once. The marker must appear in the block.
# Usage: ensure_block FILE MARKER CONTENT
ensure_block() {
  local file="$1"
  local marker="$2"
  local content="$3"
  if [ -f "$file" ] && grep -Fq "$marker" "$file"; then
    detail "block present: $file"
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] append block to $file"
    return 0
  fi
  if ! backup_path "$file"; then
    error "Refusing to append to $file without a backup."
    return 1
  fi
  if ! mkdir -p "$(dirname "$file")"; then
    error "Cannot create parent directory for $file"
    return 1
  fi
  if ! printf '\n%s\n' "$content" >>"$file"; then
    error "Cannot append to $file"
    return 1
  fi
  detail "appended block to $file"
}

# Run an optional command. Failures are recorded and do not abort the profile.
soft() {
  local label="$1"
  shift
  if "$@"; then
    return 0
  fi
  warn "$label failed; continuing"
  record_failure "$label" "command failed"
  return 0
}

record_failure() {
  local label="$1"
  local reason="${2:-failed}"
  if [ -n "${FORMATO_FAILURE_FILE:-}" ]; then
    mkdir -p "$(dirname "$FORMATO_FAILURE_FILE")" 2>/dev/null || true
    printf '%s\t%s\n' "$label" "$reason" >>"$FORMATO_FAILURE_FILE" 2>/dev/null || true
  fi
}

record_action() {
  local label="$1"
  local text="$2"
  if [ -n "${FORMATO_ACTION_FILE:-}" ]; then
    mkdir -p "$(dirname "$FORMATO_ACTION_FILE")" 2>/dev/null || true
    printf '%s\t%s\n' "$label" "$text" >>"$FORMATO_ACTION_FILE" 2>/dev/null || true
  fi
}

count_lines() {
  local file="$1"
  if [ -f "$file" ]; then
    wc -l <"$file" | tr -d '[:space:]'
  else
    printf '0'
  fi
}
