#!/usr/bin/env bash
# Run state, logs, backups, and operator-facing action items.

FORMATO_STATE_HOME="${FORMATO_STATE_HOME:-${XDG_STATE_HOME:-$HOME/.local/state}/formato}"
FORMATO_RUN_ID="${FORMATO_RUN_ID:-$(date +%Y%m%d-%H%M%S)-$$}"
FORMATO_LOG_DIR="$FORMATO_STATE_HOME/logs"
FORMATO_LOG="${FORMATO_LOG:-$FORMATO_LOG_DIR/formato-$FORMATO_RUN_ID.log}"
FORMATO_RUN_DIR="$FORMATO_STATE_HOME/runs/$FORMATO_RUN_ID"
FORMATO_BACKUP_DIR="$FORMATO_RUN_DIR/backups"
FORMATO_FAILURE_FILE="$FORMATO_RUN_DIR/failures.tsv"
FORMATO_ACTION_FILE="$FORMATO_RUN_DIR/actions.tsv"

init_state() {
  ensure_dir "$FORMATO_LOG_DIR"
  ensure_dir "$FORMATO_RUN_DIR"
  ensure_dir "$FORMATO_BACKUP_DIR"
  if ! is_dry_run; then
    touch "$FORMATO_LOG" "$FORMATO_FAILURE_FILE" "$FORMATO_ACTION_FILE"
    ln -sfn "$FORMATO_LOG" "$FORMATO_LOG_DIR/latest.log" 2>/dev/null || true
  fi
}

resolve_link() {
  local path="$1"
  local target
  while [ -L "$path" ]; do
    target="$(readlink "$path")" || return 1
    case "$target" in
      /*) path="$target" ;;
      *) path="$(dirname "$path")/$target" ;;
    esac
  done
  printf '%s' "$path"
}

backup_path() {
  local path="$1"
  local source="$1"
  if [ ! -e "$path" ]; then
    return 0
  fi
  if is_dry_run; then
    detail "[dry-run] backup $path"
    return 0
  fi
  if [ -L "$path" ]; then
    source="$(resolve_link "$path")" || {
      error "Cannot resolve symlink for backup: $path"
      return 1
    }
  fi
  local dest="$FORMATO_BACKUP_DIR/files${path}"
  if ! mkdir -p "$(dirname "$dest")"; then
    error "Cannot create backup directory for: $path"
    return 1
  fi
  case "$path" in
    "$HOME"/*)
      if ! cp -a "$source" "$dest"; then
        error "Backup failed: $path"
        return 1
      fi
      ;;
    *)
      if ! sudo cp -a "$source" "$dest"; then
        error "Backup failed: $path"
        return 1
      fi
      ;;
  esac
  if [ ! -e "$dest" ]; then
    error "Backup did not produce a file: $path"
    return 1
  fi
  detail "backed up: $path"
}

latest_log() {
  printf '%s\n' "$FORMATO_LOG_DIR/latest.log"
}

save_verify_report() {
  local content="$1"
  local dir="$FORMATO_STATE_HOME/reports"
  ensure_dir "$dir"
  if is_dry_run; then
    return 0
  fi
  printf '%s\n' "$content" >"$dir/verify-$FORMATO_RUN_ID.txt"
  printf '%s\n' "$dir/verify-$FORMATO_RUN_ID.txt"
}
