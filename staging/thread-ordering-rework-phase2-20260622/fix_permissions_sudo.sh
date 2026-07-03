#!/usr/bin/env bash
# Normalize ownership/permissions of the Phase 2 target files so they are writable by
# linne056 (for applying patches) AND by www-data (php-fpm runtime). Run with sudo.
#
#   sudo ./fix_permissions_sudo.sh
#
# Sets each file to owner=linne056, group=www-data, mode 664 (rw-rw-r--), matching the
# other already-writable board files. Idempotent and safe to re-run. Only touches the 9
# named files — does NOT change directory permissions or anything else.
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "This script must be run with sudo/root." >&2
  exit 1
fi

OWNER="linne056"
GROUP="www-data"
MODE="664"

FILES=(
  /var/www/konomi/00/config.php
  /var/www/konomi/00/pixmicat.php
  /var/www/konomi/00/lib/pio/pio.sqlite3.php
  /var/www/konomi/02/config.php
  /var/www/konomi/02/pixmicat.php
  /var/www/konomi/02/lib/pio/pio.sqlite3.php
  /var/www/konomi/64/config.php
  /var/www/konomi/64/pixmicat.php
  /var/www/konomi/64/lib/pio/pio.sqlite3.php
)

echo "=== before ==="
for f in "${FILES[@]}"; do [[ -e "$f" ]] && ls -l "$f" || echo "MISSING: $f"; done

for f in "${FILES[@]}"; do
  if [[ ! -e "$f" ]]; then
    echo "skip (missing): $f" >&2
    continue
  fi
  chown "${OWNER}:${GROUP}" "$f"
  chmod "${MODE}" "$f"
  echo "fixed: $f"
done

echo "=== after ==="
for f in "${FILES[@]}"; do [[ -e "$f" ]] && ls -l "$f"; done
echo "done. linne056 can now write all 9 files; apply can run without sudo."
