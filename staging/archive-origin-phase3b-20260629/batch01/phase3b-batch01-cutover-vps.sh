#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase3b-batch01-cutover-vps.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: yes, moves 100 local archive image files to quarantine
# Requires rollback: yes, run phase3b-batch01-rollback-vps.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="${SCRIPT_DIR}/batch01-manifest.tsv"
QUARANTINE_ROOT="/mnt/debian3/virtuelles/archive/.phase3b-quarantine/src/20260629-batch01"
ROLLBACK_MANIFEST="${QUARANTINE_ROOT}/rollback-manifest.tsv"

echo "[phase3b-batch01-cutover] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase3b-batch01-cutover] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase3b-batch01-cutover] checking manifest"
test -f "${MANIFEST}"

echo "[phase3b-batch01-cutover] checking quarantine path"
if [ -e "${QUARANTINE_ROOT}" ]; then
  echo "[phase3b-batch01-cutover] ERROR: quarantine already exists: ${QUARANTINE_ROOT}" >&2
  exit 1
fi

echo "[phase3b-batch01-cutover] preflight candidate files"
tail -n +2 "${MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename extension size sha256 url_path vps_path nas_path selected_reason; do
  test -f "${vps_path}"
  if [ "$(stat -c '%s' "${vps_path}")" != "${size}" ]; then
    echo "[phase3b-batch01-cutover] ERROR: size mismatch before cutover: ${vps_path}" >&2
    exit 1
  fi
done

echo "[phase3b-batch01-cutover] creating quarantine"
mkdir -p "${QUARANTINE_ROOT}"
printf 'batch_id\tordinal\tfilename\toriginal_path\tquarantine_path\tsize_bytes\tsha256\n' > "${ROLLBACK_MANIFEST}"

echo "[phase3b-batch01-cutover] moving files to quarantine"
tail -n +2 "${MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename extension size sha256 url_path vps_path nas_path selected_reason; do
  quarantine_path="${QUARANTINE_ROOT}/${filename}"
  if [ -e "${quarantine_path}" ]; then
    echo "[phase3b-batch01-cutover] ERROR: quarantine target exists: ${quarantine_path}" >&2
    exit 1
  fi
  mv "${vps_path}" "${quarantine_path}"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${batch_id}" "${ordinal}" "${filename}" "${vps_path}" "${quarantine_path}" "${size}" "${sha256}" >> "${ROLLBACK_MANIFEST}"
done

echo "[phase3b-batch01-cutover] verifying cutover state"
tail -n +2 "${ROLLBACK_MANIFEST}" | while IFS=$'\t' read -r batch_id ordinal filename original_path quarantine_path size sha256; do
  test ! -e "${original_path}"
  test -f "${quarantine_path}"
  if [ "$(stat -c '%s' "${quarantine_path}")" != "${size}" ]; then
    echo "[phase3b-batch01-cutover] ERROR: quarantine size mismatch: ${quarantine_path}" >&2
    exit 1
  fi
done

echo "[phase3b-batch01-cutover] PASS: batch01 local VPS files hidden"
echo "[phase3b-batch01-cutover] quarantine: ${QUARANTINE_ROOT}"
echo "[phase3b-batch01-cutover] rollback manifest: ${ROLLBACK_MANIFEST}"
