#!/usr/bin/env bash
set -euo pipefail

ROOT=/var/www/konomi
EXPECTED_FTP_SHA="6cfe9ef82a5e02d48305e945891875d0dacfb2979dcd32a6dbb418b6ba8348fa"

echo "== fileio.ftp.php presence and hash =="
for board in 00 02 64; do
  file="$ROOT/$board/lib/fileio/fileio.ftp.php"
  if [[ ! -f "$file" ]]; then
    echo "missing: $file"
    exit 1
  fi
  sha="$(sha256sum "$file" | awk '{print $1}')"
  echo "$board fileio.ftp.php sha256=$sha"
  if [[ "$sha" != "$EXPECTED_FTP_SHA" ]]; then
    echo "unexpected sha for $file"
    exit 1
  fi
done

echo
echo "== current backend config =="
for board in 02 64; do
  php -r 'chdir("/var/www/konomi/'"$board"'"); require "config.php"; echo "'"$board"' backend=".FILEIO_BACKEND." img=".IMG_DIR." thumb=".THUMB_DIR."\n";'
done

echo
echo "== local media size =="
du -sh "$ROOT/02/src" "$ROOT/02/thumb" "$ROOT/64/src" "$ROOT/64/thumb"

echo
echo "== local src file count =="
for board in 02 64; do
  count="$(find "$ROOT/$board/src" -maxdepth 1 -type f | wc -l)"
  echo "$board src_files=$count"
done

echo
echo "preflight PASS"
