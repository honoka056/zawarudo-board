#!/usr/bin/env bash
# Rollback: restore the pristine pixmicat.php captured in original/ back to production.
# No sudo required (production files are owned by and writable by linne056).
# This does NOT apply the patch; it only restores the originals.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BACKUP_SUFFIX="bak-before-reply-after-summary-rollback-${TS}"

BOARDS=(00 02 64)

for board in "${BOARDS[@]}"; do
  src="${SCRIPT_DIR}/original/pixmicat.php.${board}"
  dst="/var/www/konomi/${board}/pixmicat.php"

  if [[ ! -f "$src" ]]; then
    echo "missing original copy: $src" >&2
    exit 1
  fi
  if [[ ! -f "$dst" ]]; then
    echo "missing production file: $dst" >&2
    exit 1
  fi

  cp -p "$dst" "${dst}.${BACKUP_SUFFIX}"
  cp -p "$src" "$dst"
  echo "restored ${board}: $dst"
  echo "pre-rollback backup ${board}: ${dst}.${BACKUP_SUFFIX}"
done

echo "done. Remember to regenerate static pages (mode=remake) after rollback."
