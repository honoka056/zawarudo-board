#!/usr/bin/env bash
# Rollback: restore the pristine pre-patch files (staging original/) to production for the
# exact files Phase 2 patched. No sudo required. Does NOT undo any thread `root` values
# already recomputed by past deletions (that data change is benign — it only corrected
# sort order). After rollback, run mode=remake to restore previous ordering.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TS="$(date -u +%Y%m%d-%H%M%S)"
BK="${SCRIPT_DIR}/rollback-backup-${TS}"

mapfile -t RELFILES < <(cd "${SCRIPT_DIR}/original" && find . -type f | sed 's#^\./##' | sort)

for rel in "${RELFILES[@]}"; do
  orig="${SCRIPT_DIR}/original/${rel}"
  dst="/var/www/konomi/${rel}"
  [[ -f "$dst" ]] || { echo "missing production file: $dst" >&2; exit 1; }
  mkdir -p "${BK}/$(dirname "$rel")"
  cp -p "$dst" "${BK}/${rel}"
  cp -p "$orig" "$dst"
  echo "restored ${rel}"
done

echo
echo "done. Pre-rollback snapshot: ${BK}"
echo "NEXT: regenerate static pages per board (mode=remake)."
