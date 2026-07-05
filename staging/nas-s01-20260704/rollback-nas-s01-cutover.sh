#!/usr/bin/env bash
set -euo pipefail

TARGET="/etc/nginx/sites-available/majeur.zawarudo.org"
BACKUP="${1:-}"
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
  echo "ERROR: run as root, for example: sudo bash $0 /path/to/backup" >&2
  exit 1
fi

if [ -z "${BACKUP}" ]; then
  BACKUP="$(ls -1t /etc/nginx/sites-available/majeur.zawarudo.org.bak-nas-s01-* 2>/dev/null | head -n 1 || true)"
fi

if [ -z "${BACKUP}" ] || [ ! -f "${BACKUP}" ]; then
  echo "ERROR: backup not found. Pass the backup path printed by install-nas-s01-cutover.sh." >&2
  exit 1
fi

cp -p "${BACKUP}" "${TARGET}"

if ! /usr/sbin/nginx -t; then
  echo "ERROR: nginx -t failed after rollback copy. Manual intervention required." >&2
  exit 1
fi

reload_nginx

if ! health_check; then
  echo "ERROR: HTTP health check failed after rollback reload. Manual intervention required." >&2
  exit 1
fi

echo "NAS-S01 rollback installed, nginx reloaded, and health check passed from backup:"
echo "${BACKUP}"
