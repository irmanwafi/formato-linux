#!/usr/bin/env bash
# Verification helpers. Counters live in the caller's shell.

V_PASS=0
V_WARN=0
V_FAIL=0

check_pass() {
  V_PASS=$((V_PASS + 1))
  printf '%sPASS%s %s\n' "$_color_green" "$_color_reset" "$*"
  log_line "PASS $*"
}

check_warn() {
  V_WARN=$((V_WARN + 1))
  printf '%sWARN%s %s\n' "$_color_yellow" "$_color_reset" "$*"
  log_line "WARN $*"
}

check_fail() {
  V_FAIL=$((V_FAIL + 1))
  printf '%sFAIL%s %s\n' "$_color_red" "$_color_reset" "$*"
  log_line "FAIL $*"
}

check_pkg() {
  if apt_installed "$1"; then
    check_pass "package: $1"
  else
    check_fail "package missing: $1"
  fi
}

check_cmd() {
  if have "$1"; then
    check_pass "command: $1"
  else
    check_fail "command missing: $1"
  fi
}

check_snap() {
  if snap_installed "$1"; then
    check_pass "snap: $1"
  else
    check_fail "snap missing: $1"
  fi
}

check_flatpak() {
  if flatpak_installed "$1"; then
    check_pass "flatpak: $1"
  else
    check_fail "flatpak missing: $1"
  fi
}

check_file() {
  if [ -f "$1" ]; then
    check_pass "file: $1"
  else
    check_fail "file missing: $1"
  fi
}

check_equals() {
  local label="$1"
  local actual="$2"
  local expected="$3"
  if [ "$actual" = "$expected" ]; then
    check_pass "$label = $expected"
  else
    check_fail "$label expected '$expected', got '$actual'"
  fi
}

check_contains() {
  local label="$1"
  local haystack="$2"
  local needle="$3"
  case "$haystack" in
    *"$needle"*) check_pass "$label contains '$needle'" ;;
    *) check_fail "$label missing '$needle' (got '$haystack')" ;;
  esac
}

check_service_enabled() {
  if systemctl is-enabled "$1" >/dev/null 2>&1; then
    check_pass "service enabled: $1"
  else
    check_fail "service not enabled: $1"
  fi
}
