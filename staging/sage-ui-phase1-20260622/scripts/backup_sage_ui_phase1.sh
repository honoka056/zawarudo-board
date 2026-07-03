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

mkdir -p "$backup_root"

for board in "${boards[@]}"; do
  mkdir -p "$backup_root/$board/lib/lang" "$backup_root/$board/js"
  for file in "${files[@]}"; do
    cp -p "/var/www/konomi/$board/$file" "$backup_root/$board/$file"
  done
done

cp -p /var/www/konomi/00/js/script_optimized_with_zh_comments.js "$backup_root/00/js/script_optimized_with_zh_comments.js"
cp -p /var/www/konomi/02/js/script.js "$backup_root/02/js/script.js"
cp -p /var/www/konomi/64/js/script_optimized_with_zh_comments.js "$backup_root/64/js/script_optimized_with_zh_comments.js"

for board in "${boards[@]}"; do
  mkdir -p "$backup_root/$board/generated"
  for page in index.htm 1.htm 2.htm 3.htm 4.htm 5.htm 6.htm 7.htm 8.htm 9.htm 10.htm; do
    if [ -f "/var/www/konomi/$board/$page" ]; then
      cp -p "/var/www/konomi/$board/$page" "$backup_root/$board/generated/$page"
    fi
  done
done

sha256sum \
  "$backup_root"/00/lib/lib_common.php \
  "$backup_root"/02/lib/lib_common.php \
  "$backup_root"/64/lib/lib_common.php \
  "$backup_root"/00/inc_pixmicat.tpl \
  "$backup_root"/02/inc_pixmicat.tpl \
  "$backup_root"/64/inc_pixmicat.tpl \
  "$backup_root"/00/js/script_optimized_with_zh_comments.js \
  "$backup_root"/02/js/script.js \
  "$backup_root"/64/js/script_optimized_with_zh_comments.js \
  "$backup_root"/00/lib/lang/zh_CN.php \
  "$backup_root"/02/lib/lang/zh_CN.php \
  "$backup_root"/64/lib/lang/zh_CN.php \
  "$backup_root"/00/lib/lang/en_US.php \
  "$backup_root"/02/lib/lang/en_US.php \
  "$backup_root"/64/lib/lang/en_US.php \
  "$backup_root"/00/lib/lang/ja_JP.php \
  "$backup_root"/02/lib/lang/ja_JP.php \
  "$backup_root"/64/lib/lang/ja_JP.php \
  > "$backup_root/SHA256SUMS"

echo "Backup written to $backup_root"
