#!/usr/bin/env bash
# Phase 3B read-only VPS error log monitor.
# Does not use sudo and does not modify files.

set -euo pipefail

LOG_FILE="${1:-/var/log/nginx/zawarudo_error.log}"
PATTERN="${2:-archive/src|upstream|connect\\(\\) failed|timed out|no live upstreams|502|503|504}"

echo "[phase3b-monitor-vps-error] starting"

if [ ! -r "${LOG_FILE}" ]; then
  echo "[phase3b-monitor-vps-error] MANUAL_REQUIRED: log is not readable without elevated privileges: ${LOG_FILE}"
  exit 0
fi

echo "[phase3b-monitor-vps-error] log=${LOG_FILE}"
matches="$(grep -E "${PATTERN}" "${LOG_FILE}" | tail -n 20 || true)"

if [ -n "${matches}" ]; then
  echo "[phase3b-monitor-vps-error] FAIL: matching error lines found"
  printf '%s\n' "${matches}"
  exit 1
fi

echo "[phase3b-monitor-vps-error] PASS: no matching error lines found"
