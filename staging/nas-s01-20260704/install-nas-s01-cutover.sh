#!/usr/bin/env bash
set -euo pipefail

TARGET="/etc/nginx/sites-available/majeur.zawarudo.org"
STAGED="/home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/majeur.zawarudo.org.after"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
BACKUP="/etc/nginx/sites-available/majeur.zawarudo.org.bak-nas-s01-${STAMP}"
HEALTH_URL="https://majeur.zawarudo.org/"

reload_nginx() {
  if command -v systemctl >/dev/null 2>&1; then
    systemctl reload nginx
  else
    /usr/sbin/nginx -s reload
  fi
}

health_check() {
  curl -fsS --max-time 20 "${HEALTH_URL}" >/dev/null
}

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: run as root, for example: sudo bash $0" >&2
  exit 1
fi

if [ ! -f "${TARGET}" ]; then
  echo "ERROR: target nginx site not found: ${TARGET}" >&2
  exit 1
fi

if [ ! -f "${STAGED}" ]; then
  echo "ERROR: staged nginx site not found: ${STAGED}" >&2
  exit 1
fi

if ! grep -q 'try_files \$uri @archive_nas;' "${TARGET}"; then
  echo "ERROR: expected pre-cutover line not found in ${TARGET}" >&2
  echo "Refusing to install because the live config differs from the reviewed baseline." >&2
  exit 1
fi

if ! grep -q 'try_files /__nas_s01_force_archive_nas_origin_20260704__ @archive_nas;' "${STAGED}"; then
  echo "ERROR: staged cutover line not found in ${STAGED}" >&2
  exit 1
fi

cp -p "${TARGET}" "${BACKUP}"
echo "backup=${BACKUP}"

install -m 0644 -o root -g root "${STAGED}" "${TARGET}"

if ! /usr/sbin/nginx -t; then
  echo "ERROR: nginx -t failed after install; restoring backup." >&2
  cp -p "${BACKUP}" "${TARGET}"
  /usr/sbin/nginx -t || true
  exit 1
fi

reload_nginx

if ! health_check; then
  echo "ERROR: HTTP health check failed after install; restoring backup." >&2
  cp -p "${BACKUP}" "${TARGET}"
  if /usr/sbin/nginx -t; then
    reload_nginx
  else
    echo "ERROR: nginx -t failed after restoring backup. Manual intervention required." >&2
  fi
  exit 1
fi

echo "NAS-S01 cutover installed, nginx reloaded, and health check passed."
echo "Run verification:"
echo "  bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/verify-nas-s01-cutover.sh"
