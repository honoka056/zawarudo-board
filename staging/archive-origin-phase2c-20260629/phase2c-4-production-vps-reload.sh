#!/usr/bin/env bash
# ====================================
# Execution Host
# VPS (Production)
# ====================================
# Execute on: VPS production host
# Execute as: root via `sudo bash phase2c-4-production-vps-reload.sh`
# Requires sudo: yes
# Requires prior sudo -v: recommended
# Modifies production: yes, reloads production nginx to activate existing config
# Requires rollback: yes, restore the Phase 2C-2 backup and reload if needed

set -euo pipefail

TARGET="/etc/nginx/sites-available/majeur.zawarudo.org"
BACKUP="/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629"
NGINX="/usr/sbin/nginx"

echo "[phase2c-4] checking execution privileges"
if [ "${EUID}" -ne 0 ]; then
  echo "[phase2c-4] ERROR: run as root via sudo bash" >&2
  exit 1
fi

echo "[phase2c-4] checking required files"
test -f "${TARGET}"
test -f "${BACKUP}"
test -x "${NGINX}"

echo "[phase2c-4] verifying Phase 2C config is present"
grep -q 'location \^~ /virtuelles/archive/src/' "${TARGET}"
grep -q 'location @archive_nas' "${TARGET}"
grep -q 'proxy_pass http://100.64.141.13:8080;' "${TARGET}"

echo "[phase2c-4] running nginx syntax test"
"${NGINX}" -t

echo "[phase2c-4] reloading nginx with graceful signal"
"${NGINX}" -s reload

echo "[phase2c-4] complete"
echo "[phase2c-4] nginx -t passed"
echo "[phase2c-4] nginx reload command completed"
echo "[phase2c-4] no curl verification was run by this script"
