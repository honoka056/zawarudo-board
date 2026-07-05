#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 /var/www/konomi/02/config.php.bak-konomi-ftp-... /var/www/konomi/64/config.php.bak-konomi-ftp-..." >&2
  exit 2
fi

backup02="$1"
backup64="$2"

for f in "$backup02" "$backup64"; do
  if [[ ! -f "$f" ]]; then
    echo "missing backup: $f" >&2
    exit 1
  fi
done

cp -p "$backup02" /var/www/konomi/02/config.php
cp -p "$backup64" /var/www/konomi/64/config.php

php -l /var/www/konomi/02/config.php
php -l /var/www/konomi/64/config.php

echo "rollback restored /02 and /64 config.php"

