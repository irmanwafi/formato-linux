#!/usr/bin/env bash
# Repository checks. These run on macOS and Linux and never change the host.
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

FORMATO_STATE_HOME="$ROOT/tests/.state"
export FORMATO_STATE_HOME

PASS=0
FAIL=0
OUT=""
STATUS=0

ok() {
  PASS=$((PASS + 1))
  printf 'ok - %s\n' "$*"
}

not_ok() {
  FAIL=$((FAIL + 1))
  printf 'FAIL - %s\n' "$*"
}

assert_eq() {
  local label="$1"
  local expected="$2"
  local actual="$3"
  if [ "$expected" = "$actual" ]; then
    ok "$label"
  else
    not_ok "$label (expected '$expected', got '$actual')"
  fi
}

assert_contains() {
  local label="$1"
  local haystack="$2"
  local needle="$3"
  case "$haystack" in
    *"$needle"*) ok "$label" ;;
    *) not_ok "$label (missing '$needle')" ;;
  esac
}

assert_not_contains() {
  local label="$1"
  local haystack="$2"
  local needle="$3"
  case "$haystack" in
    *"$needle"*) not_ok "$label (found '$needle')" ;;
    *) ok "$label" ;;
  esac
}

assert_contains_any() {
  local label="$1"
  local haystack="$2"
  shift 2
  local needle
  for needle in "$@"; do
    case "$haystack" in
      *"$needle"*) ok "$label"; return 0 ;;
    esac
  done
  not_ok "$label (none of: $*)"
}

run_cli() {
  OUT="$("$@" 2>&1)"
  STATUS=$?
}

echo "== Syntax =="
syntax_fail=0
while IFS= read -r file; do
  [ -n "$file" ] || continue
  if ! bash -n "$file" >/dev/null 2>&1; then
    not_ok "bash syntax: $file"
    syntax_fail=1
  fi
done <<EOF
$(find bin lib profiles tools tests -type f \( -name '*.sh' -o -name 'formato' \) | sort)
EOF
if [ "$syntax_fail" -eq 0 ]; then
  ok "all shell files parse"
fi

if command -v python3 >/dev/null 2>&1; then
  if python3 -m py_compile tools/inline-assets.py >/dev/null 2>&1; then
    ok "inline-assets.py compiles"
  else
    not_ok "inline-assets.py does not compile"
  fi
fi

echo ""
echo "== Repository policy =="
if grep -RIn 'apt-key' bin lib profiles tools >/dev/null 2>&1; then
  not_ok "apt-key usage found"
else
  ok "no apt-key usage"
fi

if grep -RInE 'curl[^|]*\|[[:space:]]*(bash|sh)' bin lib profiles tools tests >/dev/null 2>&1; then
  not_ok "curl piped into a shell found"
else
  ok "no curl piped into a shell"
fi

if grep -RInE '(^|[;&|])[[:space:]]*sudo[[:space:]]' profiles/xubuntu-26.04-desktop/steps >/dev/null 2>&1; then
  not_ok "raw sudo found in a step"
else
  ok "steps use helper functions, not raw sudo"
fi

if grep -RInE 'BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9]{20,}' bin lib profiles docs tests >/dev/null 2>&1; then
  not_ok "possible secret found"
else
  ok "no obvious secrets"
fi

if grep -RIn '—' README.md CLAUDE.md docs >/dev/null 2>&1; then
  not_ok "em dash found in prose"
else
  ok "no em dashes in prose"
fi

echo ""
echo "== Profile shape =="
profile="profiles/xubuntu-26.04-desktop/profile.sh"
if [ -f "$profile" ]; then
  profile_id="$(. "$profile"; printf '%s' "${PROFILE_ID:-}")"
  assert_eq "profile id" "xubuntu-26.04-desktop" "$profile_id"
else
  not_ok "profile.sh exists"
fi

step_count=0
for step in profiles/xubuntu-26.04-desktop/steps/*.sh; do
  [ -e "$step" ] || continue
  step_count=$((step_count + 1))
  for fn in step_title step_plan step_apply; do
    if ! grep -qE "^${fn}\(\)" "$step"; then
      not_ok "$(basename "$step") has $fn"
    fi
  done
done
assert_eq "step count" "9" "$step_count"
ok "step contract checked"

if grep -qE '^verify_all\(\)' profiles/xubuntu-26.04-desktop/verify.sh; then
  ok "verify_all defined"
else
  not_ok "verify_all missing"
fi

for list in profiles/xubuntu-26.04-desktop/packages/*.txt; do
  if [ -s "$list" ] && grep -qvE '^[[:space:]]*(#|$)' "$list"; then
    ok "package list: $(basename "$list")"
  else
    not_ok "package list empty: $(basename "$list")"
  fi
done

echo ""
echo "== CLI =="
run_cli ./bin/formato list
assert_eq "list exits 0" "0" "$STATUS"
assert_contains "list shows profile" "$OUT" "xubuntu-26.04-desktop"

run_cli ./bin/formato plan --profile xubuntu-26.04-desktop
assert_eq "plan exits 0" "0" "$STATUS"
assert_contains "plan shows steps" "$OUT" "Steps: 9"
assert_contains "plan shows Chrome" "$OUT" "Google Chrome"
assert_contains "plan shows Plank" "$OUT" "Plank"
assert_contains "plan is read-only" "$OUT" "No system changes were made."

run_cli ./bin/formato plan --profile xubuntu-26.04-desktop --only 00
assert_eq "filtered plan exits 0" "0" "$STATUS"
assert_contains "filtered plan includes preflight" "$OUT" "Preflight checks"
assert_not_contains "filtered plan excludes AI step" "$OUT" "Claude Code CLI"

# Never let a test host that matches the profile run a real apply.
OUT="$(FORMATO_OS_RELEASE="$ROOT/tests/fixtures/os-release-not-target" \
  ./bin/formato apply --profile xubuntu-26.04-desktop --yes 2>&1)"
STATUS=$?
assert_eq "apply refuses a non-target host" "1" "$STATUS"
assert_contains_any "refusal is explicit" "$OUT" \
  "Cannot read /etc/os-release" "Refusing to change" "Profile supports"

run_cli ./bin/formato plan --profile "$ROOT/tests/fixtures/failing-profile"
assert_eq "failing step aborts the run" "1" "$STATUS"
assert_contains "failing step is reported" "$OUT" "Plan failed"
assert_not_contains "failed step did not continue" "$OUT" "continued after a failed command"

run_cli ./bin/formato help
assert_eq "help exits 0" "0" "$STATUS"
assert_contains "help lists apply" "$OUT" "apply"
assert_contains "help lists verify" "$OUT" "verify"

echo ""
echo "== Helpers =="
tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/formato-test.XXXXXX")"
(
  # shellcheck source=../lib/core.sh
  . "$ROOT/lib/core.sh"
  # shellcheck source=../lib/state.sh
  . "$ROOT/lib/state.sh"
  FORMATO_DRY_RUN=1
  write_file_if_changed "$tmpdir/dry-run-file" 0644 "should not exist"
)
if [ ! -e "$tmpdir/dry-run-file" ]; then
  ok "dry-run write is a no-op"
else
  not_ok "dry-run write created a file"
fi

user_home="$tmpdir/home"
mkdir -p "$user_home"
(
  HOME="$user_home"
  export HOME
  # shellcheck source=../lib/core.sh
  . "$ROOT/lib/core.sh"
  # shellcheck source=../lib/state.sh
  . "$ROOT/lib/state.sh"
  write_file_if_changed "$HOME/.config/nested/file.conf" 0644 "user content"
)
if [ -f "$user_home/.config/nested/file.conf" ]; then
  ok "user config creates missing parent directories without sudo"
else
  not_ok "user config did not create its parent directories"
fi

if (
  HOME="$user_home"
  export HOME
  # shellcheck source=../lib/core.sh
  . "$ROOT/lib/core.sh"
  # shellcheck source=../lib/state.sh
  . "$ROOT/lib/state.sh"
  FORMATO_BACKUP_DIR="/proc/formato-backup-should-fail"
  printf 'original\n' >"$HOME/protected.conf"
  if write_file_if_changed "$HOME/protected.conf" 0644 "replacement"; then
    exit 1
  fi
  [ "$(cat "$HOME/protected.conf")" = "original" ] || exit 2
  exit 0
); then
  ok "failed backup refuses to overwrite the original"
else
  not_ok "failed backup did not protect the original"
fi

printf '# comment\n\nvlc\n  atril  \n' >"$tmpdir/list.txt"
listed="$(
  . "$ROOT/lib/core.sh"
  read_list "$tmpdir/list.txt"
)"
assert_eq "read_list output" "vlc
atril" "$listed"

fixture="$ROOT/tests/fixtures/os-release-xubuntu"
if [ -f "$fixture" ]; then
  os_id_value="$(FORMATO_OS_RELEASE="$fixture"; . "$ROOT/lib/system.sh"; os_id)"
  os_version_value="$(FORMATO_OS_RELEASE="$fixture"; . "$ROOT/lib/system.sh"; os_version)"
  assert_eq "fixture OS id" "xubuntu" "$os_id_value"
  assert_eq "fixture OS version" "26.04" "$os_version_value"
else
  not_ok "OS fixture exists"
fi
rm -rf "$tmpdir"

echo ""
echo "== ShellCheck =="
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck_files="$(find bin lib profiles tools tests -type f \( -name '*.sh' -o -name 'formato' \) | sort)"
  # shellcheck disable=SC2086
  if shellcheck -x $shellcheck_files; then
    ok "shellcheck passed"
  else
    not_ok "shellcheck reported findings"
  fi
else
  printf 'skip - shellcheck not installed\n'
fi

echo ""
echo "== Documentation site =="
if command -v pandoc >/dev/null 2>&1; then
  if bash tools/build-site.sh --check >/dev/null 2>&1; then
    ok "generated site is current"
  else
    not_ok "generated site is stale; run make site"
  fi
  if grep -Fq 'data:font/woff2;base64,' site/index.html 2>/dev/null; then
    ok "site embeds fonts"
  else
    not_ok "site does not embed fonts"
  fi
  if grep -Eq 'src="https?://|href="https?://|@import|url\("?https?://' site/index.html 2>/dev/null; then
    not_ok "site loads or links an external resource"
  else
    ok "site has no external resources or links"
  fi
else
  printf 'skip - pandoc not installed\n'
fi

echo ""
printf 'Tests: %s passed, %s failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
exit 0
