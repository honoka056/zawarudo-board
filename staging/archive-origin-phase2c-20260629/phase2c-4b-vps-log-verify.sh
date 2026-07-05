#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase2c-4b-vps-log-verify.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: no, read-only log verification
# Requires rollback: no

set -euo pipefail

LOG="/var/log/nginx/zawarudo.log"
LOCAL_PATTERN="/virtuelles/archive/src/1580575318418.jpg"
RANGE_PATTERN="/virtuelles/archive/src/1581751908869.mp4"
MISSING_PATTERN="/virtuelles/archive/src/__phase2c4b_missing_"

echo "[phase2c-4b-log] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase2c-4b-log] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase2c-4b-log] checking log file"
test -f "${LOG}"

echo "[phase2c-4b-log] latest archive/src log lines"
if ! grep '/virtuelles/archive/src/' "${LOG}" | tail -n 20; then
  echo "[phase2c-4b-log] WARN: no archive/src lines found while printing latest lines"
fi

echo "[phase2c-4b-log] verifying expected Phase 2C-4B requests"

status=0

echo "[phase2c-4b-log] local-first expected pattern: ${LOCAL_PATTERN}"
if grep "${LOCAL_PATTERN}" "${LOG}" | tail -n 3; then
  echo "[phase2c-4b-log] local-first log check: PASS"
else
  echo "[phase2c-4b-log] local-first log check: FAIL"
  status=1
fi

echo "[phase2c-4b-log] range expected pattern: ${RANGE_PATTERN}"
if grep "${RANGE_PATTERN}" "${LOG}" | tail -n 3; then
  echo "[phase2c-4b-log] range log check: PASS"
else
  echo "[phase2c-4b-log] range log check: FAIL"
  status=1
fi

echo "[phase2c-4b-log] fallback expected pattern: ${MISSING_PATTERN}"
if grep "${MISSING_PATTERN}" "${LOG}" | tail -n 3; then
  echo "[phase2c-4b-log] fallback log check: PASS"
else
  echo "[phase2c-4b-log] fallback log check: FAIL"
  status=1
fi

if [ "${status}" -eq 0 ]; then
  echo "[phase2c-4b-log] PASS: expected archive/src requests found in VPS access log"
else
  echo "[phase2c-4b-log] FAIL: one or more expected archive/src requests were not found" >&2
  exit 1
fi
