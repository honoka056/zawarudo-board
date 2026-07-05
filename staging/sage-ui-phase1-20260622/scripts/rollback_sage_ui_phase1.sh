#!/usr/bin/env bash
set -euo pipefail

backup_root="${1:-/home/linne056/codex-test/projects/zawarudo-board/backups/sage-ui-phase1-20260622}"
boards=(00 02 64)
files=(
  "lib/lib_common.php"
  "inc_pixmicat.tpl"
  "lib/lang/zh_CN.php"
  "lib/lang/en_US.php"
  "lib/lang/ja_JP.php"
)

if [ ! -d "$backup_root" ]; then
  echo "Backup directory not found: $backup_root" >&2
  exit 1
fi

for board in "${boards[@]}"; do
  for file in "${files[@]}"; do
    cp -p "$backup_root/$board/$file" "/var/www/konomi/$board/$file"
  done
done

cp -p "$backup_root/00/js/script_optimized_with_zh_comments.js" /var/www/konomi/00/js/script_optimized_with_zh_comments.js
cp -p "$backup_root/02/js/script.js" /var/www/konomi/02/js/script.js
cp -p "$backup_root/64/js/script_optimized_with_zh_comments.js" /var/www/konomi/64/js/script_optimized_with_zh_comments.js

for board in "${boards[@]}"; do
  for page in index.htm 1.htm 2.htm 3.htm 4.htm 5.htm 6.htm 7.htm 8.htm 9.htm 10.htm; do
    if [ -f "$backup_root/$board/generated/$page" ]; then
      cp -p "$backup_root/$board/generated/$page" "/var/www/konomi/$board/$page"
    fi
  done
done

echo "Rollback restored files from $backup_root"
