#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase3b-batch01-rollback-vps.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: yes, restores 100 local archive image files from quarantine
# Requires rollback: no, this is the rollback operation

set -euo pipefail

QUARANTINE_ROOT="/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01"
ROLLBACK_MANIFEST="${QUARANTINE_ROOT}/rollback-manifest.tsv"

echo "[phase3b-batch01-rollback] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase3b-batch01-rollback] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase3b-batch01-rollback] checking rollback manifest"
test -f "${ROLLBACK_MANIFEST}"

echo "[phase3b-batch01-rollback] preflight restore paths"
tail -n +2 "${ROLLBACK_MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename original_path quarantine_path size sha256; do
  test -f "${quarantine_path}"
  if [ -e "${original_path}" ]; then
    echo "[phase3b-batch01-rollback] ERROR: original path already exists: ${original_path}" >&2
    exit 1
  fi
done

echo "[phase3b-batch01-rollback] restoring files"
tail -n +2 "${ROLLBACK_MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename original_path quarantine_path size sha256; do
  mv "${quarantine_path}" "${original_path}"
done

echo "[phase3b-batch01-rollback] verifying restored files"
tail -n +2 "${ROLLBACK_MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename original_path quarantine_path size sha256; do
  test -f "${original_path}"
  test ! -e "${quarantine_path}"
  if [ "$(stat -c '%s' "${original_path}")" != "${size}" ]; then
    echo "[phase3b-batch01-rollback] ERROR: restored size mismatch: ${original_path}" >&2
    exit 1
  fi
done

echo "[phase3b-batch01-rollback] PASS: batch01 local VPS files restored"
echo "[phase3b-batch01-rollback] quarantine directory intentionally retained for manifest audit"
