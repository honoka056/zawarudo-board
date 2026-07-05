#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase2c-2-production-vps.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: yes, writes /etc/nginx/sites-available/majeur.zawarudo.org
# Requires rollback: yes, backup is created before writing

set -euo pipefail

TARGET="/etc/nginx/sites-available/majeur.zawarudo.org"
BACKUP="/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629"
PATCHED="/home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/majeur.zawarudo.org.after"
DIFF_OUT="/home/linne056/codex-test/projects/zawarudo-board/staging/archive-origin-phase2c-20260629/apply-2c-2/production-final.diff"

echo "[phase2c-2] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase2c-2] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase2c-2] checking source files"
test -f "${TARGET}"
test -f "${PATCHED}"

echo "[phase2c-2] checking patch has not already been applied"
if grep -q 'location \^~ /virtuelles/archive/src/' "${TARGET}"; then
  echo "[phase2c-2] ERROR: archive location already exists in target" >&2
  exit 1
fi

echo "[phase2c-2] checking backup path"
if [ -e "${BACKUP}" ]; then
  echo "[phase2c-2] ERROR: backup already exists: ${BACKUP}" >&2
  exit 1
fi

echo "[phase2c-2] creating production backup"
cp -p "${TARGET}" "${BACKUP}"

echo "[phase2c-2] writing reviewed patched nginx config"
cp "${PATCHED}" "${TARGET}"
chown --reference="${BACKUP}" "${TARGET}"
chmod --reference="${BACKUP}" "${TARGET}"

echo "[phase2c-2] writing final diff"
diff -u --label "${TARGET}.before" --label "${TARGET}.after" "${BACKUP}" "${TARGET}" > "${DIFF_OUT}" || diff_status=$?
diff_status="${diff_status:-0}"
if [ "${diff_status}" -ne 1 ]; then
  echo "[phase2c-2] ERROR: unexpected diff status ${diff_status}" >&2
  exit 1
fi

echo "[phase2c-2] verifying expected inserted blocks are present"
grep -q 'location \^~ /virtuelles/archive/src/' "${TARGET}"
grep -q 'location @archive_nas' "${TARGET}"
grep -q 'proxy_pass http://100.64.141.13:8080;' "${TARGET}"

echo "[phase2c-2] complete"
echo "[phase2c-2] backup: ${BACKUP}"
echo "[phase2c-2] final diff: ${DIFF_OUT}"
echo "[phase2c-2] nginx -t was not run by this script"
echo "[phase2c-2] nginx reload was not run by this script"
