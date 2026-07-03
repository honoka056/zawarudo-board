#!/usr/bin/env bash
# Phase 3B read-only NAS archive-origin error log monitor.
# Run on NAS, or pass a readable NAS error log path.
# Does not use sudo and does not modify files.

set -euo pipefail

LOG_FILE="${1:-/srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log}"
PATTERN="${2:-error|crit|alert|emerg|upstream|permission denied|not found|timed out|connect\\(\\) failed}"

echo "[phase3b-monitor-nas-error] starting"

if [ ! -r "${LOG_FILE}" ]; then
  echo "[phase3b-monitor-nas-error] MANUAL_REQUIRED: log is not readable on this host/path: ${LOG_FILE}"
  exit 0
fi

echo "[phase3b-monitor-nas-error] log=${LOG_FILE}"
matches="$(grep -E -i "${PATTERN}" "${LOG_FILE}" | tail -n 20 || true)"

if [ -n "${matches}" ]; then
  echo "[phase3b-monitor-nas-error] FAIL: matching error lines found"
  printf '%s\n' "${matches}"
  exit 1
fi

echo "[phase3b-monitor-nas-error] PASS: no matching error lines found"
