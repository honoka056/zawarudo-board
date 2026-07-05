#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase3a-vps-log-verify.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: no, read-only log verification
# Requires rollback: no

set -euo pipefail

LOG="/var/log/nginx/zawarudo.log"
PATTERN="/virtuelles/archive/src/1723784211493.jpg"

echo "[phase3a-log] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase3a-log] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase3a-log] checking log file"
test -f "${LOG}"

echo "[phase3a-log] expected pattern: ${PATTERN}"
if grep "${PATTERN}" "${LOG}" | tail -n 5; then
  echo "[phase3a-log] PASS: canonical test asset request found in VPS access log"
else
  echo "[phase3a-log] FAIL: canonical test asset request not found in VPS access log" >&2
  exit 1
fi
