#!/usr/bin/env bash
# Rollback: restore the pristine pre-patch files (staging original/) to production for
# boards 00/02/64. No sudo required. Does NOT undo the DB-side root recomputation that
# already ran on past deletions (that data change is benign — it only corrected sort order).
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BK="${SCRIPT_DIR}/rollback-backup-${TS}"

BOARDS=(00 02 64)
FILES=(config.php pixmicat.php lib/pio/pio.sqlite3.php)

for b in "${BOARDS[@]}"; do
  for f in "${FILES[@]}"; do
    orig="${SCRIPT_DIR}/original/${b}/${f}"
    dst="/var/www/konomi/${b}/${f}"
    [[ -f "$orig" ]] || { echo "missing staged original: $orig" >&2; exit 1; }
    [[ -f "$dst"  ]] || { echo "missing production file: $dst" >&2; exit 1; }
    mkdir -p "${BK}/${b}/$(dirname "$f")"
    cp -p "$dst" "${BK}/${b}/${f}"
    cp -p "$orig" "$dst"
    echo "restored ${b}/${f}"
  done
done

echo
echo "done. Pre-rollback snapshot: ${BK}"
echo "NEXT: regenerate static pages per board (mode=remake) to restore previous ordering."
