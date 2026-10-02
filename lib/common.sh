#!/usr/bin/env bash
#
# lib/common.sh - Pustaka fungsi bersama (logging terstruktur) untuk
# skrip-skrip praktikum-devops.

: "${LOG_FILE:=/tmp/sentra-deploy.log}"

_log() {
  local level="$1"
  local stream="$2"
  shift 2
  local line
  line="$(printf '[%s] [%s] %s' "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$*")"

  if [[ "$stream" == "err" ]]; then
    echo "$line" | tee -a "$LOG_FILE" >&2
  else
    echo "$line" | tee -a "$LOG_FILE"
  fi
}

log_info()  { _log "INFO"  "out" "$*"; }
log_warn()  { _log "WARN"  "out" "$*"; }
log_error() { _log "ERROR" "err" "$*"; }

die() {
  local message="$1"
  local code="${2:-1}"
  log_error "$message"
  exit "$code"
}
