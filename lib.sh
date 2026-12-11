#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="${LOG_DIR:-/var/log/setup}"
mkdir -p "$LOG_DIR"
ALL_LOG="$LOG_DIR/all.log"
CURRENT_LOG=""
CRED_FILE="/etc/setup-credentials.env"

if [[ $EUID -eq 0 ]]; then SUDO=""; else SUDO="sudo"; fi

set_module_log() {
  CURRENT_LOG="$LOG_DIR/$1.log"
  : > "$CURRENT_LOG"
  log "---- 模块日志: $CURRENT_LOG ----"
}

log() {
  local line="[$(date '+%F %T')] $*"
  echo "$line" | tee -a "$ALL_LOG" >> "${CURRENT_LOG:-$ALL_LOG}"
}

step() {
  local line="===== $* ====="
  echo -e "$line"
  echo "$line" >> "$ALL_LOG"
  if [[ -n "$CURRENT_LOG" ]]; then
    echo "$line" >> "$CURRENT_LOG"
  fi
}

die() {
  log "ERROR: $*"
  log "失败模块日志: ${CURRENT_LOG:-$ALL_LOG}"
  exit 1
}

run() {
  local cmd="$*"
  log "\$ $cmd"
  if "$@" >> "${CURRENT_LOG:-$ALL_LOG}" 2>&1; then
    echo "  [OK] $cmd"
    echo "  [OK] $cmd" >> "$ALL_LOG"
  else
    local rc=$?
    echo "  [FAIL] $cmd (exit $rc)" | tee -a "$ALL_LOG" >> "${CURRENT_LOG:-$ALL_LOG}"
    die "命令失败: $cmd"
  fi
}

pack_logs() {
  local out="$LOG_DIR/logs-$(date '+%Y%m%d-%H%M%S').tar.gz"
  tar -czf "$out" -C "$LOG_DIR" . 2>/dev/null || true
  log "日志已打包: $out"
}
