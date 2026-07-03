#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase3a-single-file-cutover-vps.sh cutover`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: yes, renames one archive media file
# Requires rollback: yes, run with `rollback` to restore original filename

set -euo pipefail

SRC_DIR="/srv/majeur/virtuelles/archive/src"
NAME="1723784211493.jpg"
ORIGINAL="${SRC_DIR}/${NAME}"
BACKUP="${SRC_DIR}/${NAME}.phase3a.bak"
ACTION="${1:-}"

echo "[phase3a] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase3a] ERROR: run as root via sudo bash" >&2
  exit 1
fi

case "${ACTION}" in
  cutover)
    echo "[phase3a] action=cutover"
    echo "[phase3a] checking original exists"
    test -f "${ORIGINAL}"
    echo "[phase3a] checking backup does not already exist"
    if [ -e "${BACKUP}" ]; then
      echo "[phase3a] ERROR: backup already exists: ${BACKUP}" >&2
      exit 1
    fi
    echo "[phase3a] renaming original to backup"
    mv "${ORIGINAL}" "${BACKUP}"
    echo "[phase3a] verifying cutover state"
    test ! -e "${ORIGINAL}"
    test -f "${BACKUP}"
    echo "[phase3a] PASS: local VPS file hidden for fallback test"
    echo "[phase3a] backup: ${BACKUP}"
    ;;
  rollback)
    echo "[phase3a] action=rollback"
    echo "[phase3a] checking backup exists"
    test -f "${BACKUP}"
    echo "[phase3a] checking original does not already exist"
    if [ -e "${ORIGINAL}" ]; then
      echo "[phase3a] ERROR: original already exists: ${ORIGINAL}" >&2
      exit 1
    fi
    echo "[phase3a] restoring backup to original"
    mv "${BACKUP}" "${ORIGINAL}"
    echo "[phase3a] verifying rollback state"
    test -f "${ORIGINAL}"
    test ! -e "${BACKUP}"
    echo "[phase3a] PASS: local VPS file restored"
    ;;
  *)
    echo "Usage: sudo bash $0 cutover|rollback" >&2
    exit 2
    ;;
esac
