#!/usr/bin/env bash
# Apply: Thread Ordering Rework Phase 2 — 4chan-style autosage.
#   - remove user sage (replies bump by default)
#   - MAX_RES kept positive = autosage threshold (NOT zeroed)
#   - MAX_AGE_TIME -> 0 on boards 02/64 so MAX_RES is the sole bump gate
#   - removePosts(): rank-based autosage recompute of thread root on deletion
#
# Patches exactly the files staged under patched/ (pixmicat.php + pio.sqlite3.php on
# 00/02/64; config.php on 02/64 only). No sudo required (files writable by the user).
# Production directories are not writable, so current production is snapshotted into a
# timestamped backup dir under this staging folder before overwriting.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BK="${SCRIPT_DIR}/apply-backup-${TS}"

mapfile -t RELFILES < <(cd "${SCRIPT_DIR}/patched" && find . -type f | sed 's#^\./##' | sort)

# rel paths look like: 00/pixmicat.php , 02/config.php , 00/lib/pio/pio.sqlite3.php
# Pre-flight: production must still match staged original.
for rel in "${RELFILES[@]}"; do
  orig="${SCRIPT_DIR}/original/${rel}"
  dst="/var/www/konomi/${rel}"
  [[ -f "$orig" ]] || { echo "missing staged original: $orig" >&2; exit 1; }
  [[ -f "$dst"  ]] || { echo "missing production file: $dst" >&2; exit 1; }
  if ! cmp -s "$orig" "$dst"; then
    echo "ABORT: production differs from staged original: $dst (re-stage first)" >&2
    exit 1
  fi
done
echo "pre-flight OK: ${#RELFILES[@]} files match staged originals"

for rel in "${RELFILES[@]}"; do
  src="${SCRIPT_DIR}/patched/${rel}"
  dst="/var/www/konomi/${rel}"
  mkdir -p "${BK}/$(dirname "$rel")"
  cp -p "$dst" "${BK}/${rel}"
  cp -p "$src" "$dst"
  echo "applied ${rel}"
done

echo
echo "done. Pre-apply backup: ${BK}"
echo "NEXT: regenerate static pages per board (as www-data via the web):"
echo "  https://2cha.org/00/pixmicat.php?mode=remake"
echo "  https://2cha.org/02/pixmicat.php?mode=remake"
echo "  https://2cha.org/64/pixmicat.php?mode=remake"
