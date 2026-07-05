#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BACKUP_SUFFIX="bak-before-thread-card-reply-bottom-${TS}"

BOARDS=(00 02 64)

for board in "${BOARDS[@]}"; do
  src="${SCRIPT_DIR}/patched/${board}/inc_pixmicat.tpl"
  dst="/var/www/konomi/${board}/inc_pixmicat.tpl"

  if [[ ! -f "$src" ]]; then
    echo "missing patched template: $src" >&2
    exit 1
  fi
  if [[ ! -f "$dst" ]]; then
    echo "missing production template: $dst" >&2
    exit 1
  fi

  cp -p "$dst" "${dst}.${BACKUP_SUFFIX}"
  cp -p "$src" "$dst"
  echo "applied ${board}: $dst"
  echo "backup ${board}: ${dst}.${BACKUP_SUFFIX}"
done

echo "done"
