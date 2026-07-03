#!/usr/bin/env bash
# Apply: Thread Ordering Rework Phase 1 (remove sage / always bump / MAX_RES=0 /
# MAX_AGE_TIME=0 / recompute thread root on deletion) to boards 00/02/64.
#
# No sudo required: config.php, pixmicat.php, lib/pio/pio.sqlite3.php are writable by the
# invoking user. Production directories are NOT writable, so this script snapshots the
# current production files into a timestamped backup dir under this staging folder
# (a co-located *.bak next to production cannot be created).
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BK="${SCRIPT_DIR}/apply-backup-${TS}"

BOARDS=(00 02 64)
FILES=(config.php pixmicat.php lib/pio/pio.sqlite3.php)

# Pre-flight: every production file must still match the staged original.
for b in "${BOARDS[@]}"; do
  for f in "${FILES[@]}"; do
    orig="${SCRIPT_DIR}/original/${b}/${f}"
    dst="/var/www/konomi/${b}/${f}"
    [[ -f "$orig" ]] || { echo "missing staged original: $orig" >&2; exit 1; }
    [[ -f "$dst"  ]] || { echo "missing production file: $dst" >&2; exit 1; }
    if ! cmp -s "$orig" "$dst"; then
      echo "ABORT: production differs from staged original: $dst" >&2
      echo "       (re-stage before applying)" >&2
      exit 1
    fi
  done
done
echo "pre-flight OK: all production files match staged originals"

# Backup current production, then apply patched copies.
for b in "${BOARDS[@]}"; do
  for f in "${FILES[@]}"; do
    src="${SCRIPT_DIR}/patched/${b}/${f}"
    dst="/var/www/konomi/${b}/${f}"
    mkdir -p "${BK}/${b}/$(dirname "$f")"
    cp -p "$dst" "${BK}/${b}/${f}"
    cp -p "$src" "$dst"
    echo "applied ${b}/${f}"
  done
done

echo
echo "done. Backup of pre-apply production: ${BK}"
echo "NEXT: regenerate static pages per board as www-data via the web:"
echo "  https://2cha.org/00/pixmicat.php?mode=remake"
echo "  https://2cha.org/02/pixmicat.php?mode=remake"
echo "  https://2cha.org/64/pixmicat.php?mode=remake"
